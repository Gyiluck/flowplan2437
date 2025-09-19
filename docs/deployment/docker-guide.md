# FlowPlan Docker部署指南

## 概述

本文档详细说明了如何使用Docker和Docker Compose部署FlowPlan系统，包括容器化配置、网络设置、数据持久化和高可用部署方案。

## 目标读者

- DevOps工程师
- 系统管理员
- 开发人员
- 技术负责人

## Docker化优势

1. **环境一致性**: 开发、测试、生产环境保持一致
2. **快速部署**: 一键启动完整服务栈
3. **资源隔离**: 容器间资源隔离，提高系统稳定性
4. **易于扩展**: 支持水平扩展和负载均衡
5. **版本管理**: 容器镜像版本控制

## 基础环境准备

### 系统要求

#### 操作系统
- **Linux**: CentOS 7.9+, Ubuntu 18.04+
- **Windows**: Windows 10 Pro/Enterprise (支持WSL2)
- **macOS**: 10.15+ (Intel/Apple Silicon)

#### 硬件要求
- **CPU**: 4核+
- **内存**: 8GB+
- **存储**: 50GB+ 可用空间

### Docker安装

#### Linux (Ubuntu/Debian)
```bash
# 更新包索引
sudo apt update

# 安装必要的包
sudo apt install apt-transport-https ca-certificates curl gnupg lsb-release

# 添加Docker官方GPG密钥
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# 添加Docker仓库
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 安装Docker Engine
sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io

# 启动并启用Docker
sudo systemctl start docker
sudo systemctl enable docker

# 验证安装
sudo docker --version
```

#### Linux (CentOS/RHEL)
```bash
# 安装必要的包
sudo yum install -y yum-utils

# 添加Docker仓库
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

# 安装Docker Engine
sudo yum install docker-ce docker-ce-cli containerd.io

# 启动并启用Docker
sudo systemctl start docker
sudo systemctl enable docker

# 验证安装
docker --version
```

#### Windows/macOS
1. 下载并安装 [Docker Desktop](https://www.docker.com/products/docker-desktop)
2. 启动Docker Desktop
3. 验证安装:
```bash
docker --version
docker-compose --version
```

### 用户权限配置

```bash
# 将当前用户添加到docker组
sudo usermod -aG docker $USER

# 重新登录或执行以下命令使组权限生效
newgrp docker

# 验证权限
docker run hello-world
```

## Docker Compose配置

### 项目结构
```
flowplan/
├── docker-compose.yml          # 主编排文件
├── docker-compose.prod.yml     # 生产环境配置
├── docker-compose.dev.yml      # 开发环境配置
├── .env                       # 环境变量文件
├── nginx/
│   ├── conf/                  # Nginx配置文件
│   ├── certs/                 # SSL证书
│   └── logs/                  # 日志目录
├── postgres/
│   ├── init/                  # 初始化脚本
│   └── data/                  # 数据持久化目录
└── redis/
    └── data/                  # 数据持久化目录
```

### 主编排文件 (docker-compose.yml)

```yaml
version: '3.8'

services:
  # PostgreSQL数据库
  postgres:
    image: postgres:13-alpine
    container_name: flowplan-postgres
    restart: unless-stopped
    environment:
      POSTGRES_DB: ${POSTGRES_DB:-flowplan}
      POSTGRES_USER: ${POSTGRES_USER:-flowplan}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      PGDATA: /var/lib/postgresql/data/pgdata
    volumes:
      - postgres_data:/var/lib/postgresql/data/pgdata
      - ./database/migrations:/docker-entrypoint-initdb.d/migrations:ro
      - ./database/data:/docker-entrypoint-initdb.d/data:ro
      - ./postgres/init:/docker-entrypoint-initdb.d/init:ro
    networks:
      - flowplan-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER:-flowplan} -d ${POSTGRES_DB:-flowplan}"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Redis缓存
  redis:
    image: redis:6-alpine
    container_name: flowplan-redis
    restart: unless-stopped
    command: redis-server --appendonly yes --requirepass ${REDIS_PASSWORD}
    volumes:
      - redis_data:/data
    networks:
      - flowplan-network
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 30s
      timeout: 10s
      retries: 3

  # FlowPlan应用
  app:
    build:
      context: ./spring_backend
      dockerfile: Dockerfile
    image: flowplan/app:${APP_VERSION:-latest}
    container_name: flowplan-app
    restart: unless-stopped
    ports:
      - "8080:8080"
    environment:
      - SPRING_PROFILES_ACTIVE=${SPRING_PROFILES_ACTIVE:-docker}
      - DB_HOST=postgres
      - DB_PORT=5432
      - DB_NAME=${POSTGRES_DB:-flowplan}
      - DB_USERNAME=${POSTGRES_USER:-flowplan}
      - DB_PASSWORD=${POSTGRES_PASSWORD}
      - REDIS_HOST=redis
      - REDIS_PORT=6379
      - REDIS_PASSWORD=${REDIS_PASSWORD}
      - JWT_SECRET=${JWT_SECRET}
      - AI_API_KEY=${AI_API_KEY}
    volumes:
      - ./uploads:/app/uploads
      - ./logs:/app/logs
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
    networks:
      - flowplan-network
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Nginx反向代理
  nginx:
    image: nginx:alpine
    container_name: flowplan-nginx
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx/conf:/etc/nginx/conf.d:ro
      - ./nginx/certs:/etc/nginx/certs:ro
      - ./nginx/logs:/var/log/nginx
    depends_on:
      app:
        condition: service_healthy
    networks:
      - flowplan-network

volumes:
  postgres_data:
    driver: local
  redis_data:
    driver: local

networks:
  flowplan-network:
    driver: bridge
```

### 生产环境配置 (docker-compose.prod.yml)

```yaml
version: '3.8'

services:
  postgres:
    environment:
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
    deploy:
      resources:
        limits:
          memory: 2G
          cpus: '1.0'
        reservations:
          memory: 1G
          cpus: '0.5'

  redis:
    environment:
      REDIS_PASSWORD: ${REDIS_PASSWORD}
    deploy:
      resources:
        limits:
          memory: 512M
          cpus: '0.5'
        reservations:
          memory: 256M
          cpus: '0.25'

  app:
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - DB_PASSWORD=${POSTGRES_PASSWORD}
      - REDIS_PASSWORD=${REDIS_PASSWORD}
      - JWT_SECRET=${JWT_SECRET}
      - AI_API_KEY=${AI_API_KEY}
    deploy:
      replicas: 3
      resources:
        limits:
          memory: 2G
          cpus: '1.5'
        reservations:
          memory: 1G
          cpus: '1.0'
      restart_policy:
        condition: on-failure
        delay: 5s
        max_attempts: 3

  nginx:
    deploy:
      replicas: 2
      resources:
        limits:
          memory: 128M
          cpus: '0.25'
        reservations:
          memory: 64M
          cpus: '0.1'

  # 监控服务
  prometheus:
    image: prom/prometheus:v2.40.0
    container_name: flowplan-prometheus
    restart: unless-stopped
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - prometheus_data:/prometheus
    networks:
      - flowplan-network

  grafana:
    image: grafana/grafana-enterprise:9.3.0
    container_name: flowplan-grafana
    restart: unless-stopped
    ports:
      - "3000:3000"
    volumes:
      - grafana_data:/var/lib/grafana
    networks:
      - flowplan-network
    depends_on:
      - prometheus

volumes:
  postgres_data:
  redis_data:
  prometheus_data:
  grafana_data:
```

### 环境变量文件 (.env)

```bash
# 数据库配置
POSTGRES_DB=flowplan
POSTGRES_USER=flowplan
POSTGRES_PASSWORD=your_secure_password_here

# Redis配置
REDIS_PASSWORD=your_redis_password_here

# 应用配置
SPRING_PROFILES_ACTIVE=docker
JWT_SECRET=your_jwt_secret_key_here
AI_API_KEY=your_ai_api_key_here

# 版本配置
APP_VERSION=1.0.0

# 网络配置
HOST_IP=127.0.0.1
```

## 应用容器化

### Spring Boot Dockerfile

```dockerfile
# spring_backend/Dockerfile
FROM openjdk:17-jdk-alpine

# 安装必要的工具
RUN apk add --no-cache curl

# 创建应用目录
WORKDIR /app

# 复制Gradle包装器和构建文件
COPY gradlew .
COPY gradle gradle
COPY build.gradle .
COPY settings.gradle .

# 复制源代码
COPY src src

# 构建应用
RUN ./gradlew build -x test

# 暴露端口
EXPOSE 8080

# 创建非root用户
RUN addgroup -g 1001 -S flowplan &&\
    adduser -u 1001 -S flowplan -G flowplan

# 更改文件所有者
RUN chown -R flowplan:flowplan /app
USER flowplan

# 启动应用
ENTRYPOINT ["java", "-jar", "build/libs/flowplan-*.jar"]
```

### 多阶段构建优化

```dockerfile
# spring_backend/Dockerfile.optimized
# 构建阶段
FROM openjdk:17-jdk-alpine AS builder

# 安装必要的工具
RUN apk add --no-cache curl

# 创建工作目录
WORKDIR /app

# 复制Gradle文件
COPY gradlew .
COPY gradle gradle
COPY build.gradle .
COPY settings.gradle .

# 下载依赖
RUN ./gradlew dependencies --no-daemon

# 复制源代码
COPY src src

# 构建应用
RUN ./gradlew build -x test --no-daemon

# 运行阶段
FROM openjdk:17-jre-alpine

# 安装必要的工具
RUN apk add --no-cache curl

# 创建应用目录
WORKDIR /app

# 创建非root用户
RUN addgroup -g 1001 -S flowplan &&\
    adduser -u 1001 -S flowplan -G flowplan

# 从构建阶段复制JAR文件
COPY --from=builder /app/build/libs/flowplan-*.jar app.jar

# 更改文件所有者
RUN chown flowplan:flowplan app.jar

# 切换到非root用户
USER flowplan

# 暴露端口
EXPOSE 8080

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/actuator/health || exit 1

# 启动应用
ENTRYPOINT ["java", "-jar", "app.jar"]
```

## Nginx配置

### 反向代理配置

```nginx
# nginx/conf/default.conf
upstream flowplan_backend {
    server app:8080;
}

server {
    listen 80;
    server_name _;
    
    # 重定向到HTTPS
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl http2;
    server_name flowplan.example.com;
    
    # SSL证书配置
    ssl_certificate /etc/nginx/certs/flowplan.crt;
    ssl_certificate_key /etc/nginx/certs/flowplan.key;
    
    # SSL安全配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512;
    ssl_prefer_server_ciphers off;
    
    # 安全头
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    
    # 日志配置
    access_log /var/log/nginx/flowplan.access.log;
    error_log /var/log/nginx/flowplan.error.log;
    
    # API路由
    location /api/ {
        proxy_pass http://flowplan_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # 超时配置
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }
    
    # Actuator端点保护
    location /actuator/ {
        deny all;
        return 404;
    }
    
    # 静态文件（如果需要）
    location /static/ {
        alias /app/static/;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

### 负载均衡配置

```nginx
# nginx/conf/load-balancer.conf
upstream flowplan_backend {
    # 负载均衡策略
    least_conn;
    
    # 应用服务器
    server app1:8080 weight=3 max_fails=3 fail_timeout=30s;
    server app2:8080 weight=3 max_fails=3 fail_timeout=30s;
    server app3:8080 weight=2 max_fails=3 fail_timeout=30s;
    
    # 备用服务器
    server app_backup:8080 backup;
}

server {
    listen 80;
    server_name flowplan.example.com;
    
    location / {
        proxy_pass http://flowplan_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # 健康检查
        proxy_next_upstream error timeout invalid_header http_500 http_502 http_503;
    }
}
```

## 数据持久化

### PostgreSQL持久化配置

```yaml
# docker-compose.yml (相关部分)
services:
  postgres:
    volumes:
      - postgres_data:/var/lib/postgresql/data/pgdata
      - ./postgres/init:/docker-entrypoint-initdb.d/init:ro
    environment:
      PGDATA: /var/lib/postgresql/data/pgdata

volumes:
  postgres_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /opt/flowplan/postgres/data
```

### Redis持久化配置

```yaml
# docker-compose.yml (相关部分)
services:
  redis:
    command: redis-server --appendonly yes --save 900 1 --save 300 10 --requirepass ${REDIS_PASSWORD}
    volumes:
      - redis_data:/data

volumes:
  redis_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /opt/flowplan/redis/data
```

## 监控集成

### Prometheus配置

```yaml
# prometheus/prometheus.yml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'flowplan'
    static_configs:
      - targets: ['app:8080']
    metrics_path: '/actuator/prometheus'
    scrape_interval: 10s

  - job_name: 'postgres'
    static_configs:
      - targets: ['postgres:9187']
    scrape_interval: 30s

  - job_name: 'redis'
    static_configs:
      - targets: ['redis:9121']
    scrape_interval: 30s
```

### Grafana仪表板配置

```json
{
  "dashboard": {
    "title": "FlowPlan监控面板",
    "panels": [
      {
        "title": "应用健康状态",
        "type": "stat",
        "targets": [
          {
            "expr": "up{job='flowplan'}",
            "legendFormat": "应用状态"
          }
        ]
      },
      {
        "title": "HTTP请求率",
        "type": "graph",
        "targets": [
          {
            "expr": "rate(http_server_requests_seconds_count[5m])",
            "legendFormat": "{{method}} {{uri}}"
          }
        ]
      },
      {
        "title": "数据库连接池",
        "type": "graph",
        "targets": [
          {
            "expr": "hikaricp_connections_active{pool='HikariPool-1'}",
            "legendFormat": "活跃连接"
          },
          {
            "expr": "hikaricp_connections_idle{pool='HikariPool-1'}",
            "legendFormat": "空闲连接"
          }
        ]
      }
    ]
  }
}
```

## 部署操作

### 启动服务

```bash
# 1. 克隆项目
git clone https://github.com/your-org/flowplan.git
cd flowplan

# 2. 设置环境变量
cp .env.example .env
# 编辑.env文件设置密码和其他配置

# 3. 启动开发环境
docker-compose up -d

# 4. 启动生产环境
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# 5. 查看服务状态
docker-compose ps

# 6. 查看日志
docker-compose logs -f
```

### 停止服务

```bash
# 停止服务但保留数据
docker-compose stop

# 停止并删除容器（保留数据卷）
docker-compose down

# 停止并删除所有内容（包括数据卷）
docker-compose down -v
```

### 扩容服务

```bash
# 扩展应用服务到3个实例
docker-compose up -d --scale app=3

# 扩展Nginx服务到2个实例
docker-compose up -d --scale nginx=2
```

## 备份与恢复

### 数据库备份

```bash
# 创建数据库备份
docker-compose exec postgres pg_dump -U flowplan -d flowplan > backup_$(date +%Y%m%d).sql

# 恢复数据库备份
docker-compose exec -T postgres psql -U flowplan -d flowplan < backup_20240320.sql
```

### 配置备份

```bash
# 备份重要配置
tar -czf config_backup_$(date +%Y%m%d).tar.gz \
    .env \
    nginx/conf/ \
    prometheus/prometheus.yml
```

## 故障排除

### 常见问题

#### 1. 容器启动失败
```bash
# 查看容器日志
docker-compose logs <service_name>

# 检查容器状态
docker-compose ps

# 进入容器调试
docker-compose exec <service_name> sh
```

#### 2. 数据库连接失败
```bash
# 检查数据库服务
docker-compose exec postgres pg_isready

# 查看数据库日志
docker-compose logs postgres

# 测试数据库连接
docker-compose exec app nc -zv postgres 5432
```

#### 3. 应用健康检查失败
```bash
# 检查应用端口
docker-compose exec app netstat -tlnp

# 测试应用健康端点
docker-compose exec app curl http://localhost:8080/actuator/health
```

## 性能优化

### 资源限制

```yaml
# docker-compose.prod.yml
services:
  app:
    deploy:
      resources:
        limits:
          memory: 2G
          cpus: '1.5'
        reservations:
          memory: 1G
          cpus: '1.0'
```

### 网络优化

```yaml
# 使用host网络模式（仅Linux）
services:
  app:
    network_mode: host
```

### 存储优化

```yaml
# 使用tmpfs存储临时文件
services:
  app:
    tmpfs:
      - /tmp
      - /app/logs
```

## 安全配置

### 网络安全

```yaml
# 限制容器间网络访问
networks:
  frontend:
    driver: bridge
  backend:
    driver: bridge
    internal: true  # 内部网络，无法访问外网

services:
  nginx:
    networks:
      - frontend
  
  app:
    networks:
      - frontend
      - backend
  
  postgres:
    networks:
      - backend
```

### 密钥管理

```bash
# 使用Docker secrets（Swarm模式）
echo "your_secret_password" | docker secret create postgres_password -

# 在服务中使用secrets
services:
  postgres:
    secrets:
      - postgres_password
    environment:
      POSTGRES_PASSWORD_FILE: /run/secrets/postgres_password

secrets:
  postgres_password:
    external: true
```

## 更新记录

| 版本 | 日期 | 修改内容 | 修改人 |
|------|------|----------|--------|
| v1.0.0 | 2024-03-20 | 初始版本，完整Docker部署指南 | DevOps团队 |

---

**最后更新：** 2024年3月20日  
**文档状态：** 已发布