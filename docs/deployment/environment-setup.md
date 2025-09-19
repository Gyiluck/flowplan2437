# FlowPlan 部署运维指南

## 概述

本文档详细说明了FlowPlan系统的部署流程、环境配置、监控告警和日常运维操作。适用于系统管理员、运维工程师和DevOps工程师。

## 目标读者

- 系统管理员
- 运维工程师
- DevOps工程师
- 技术负责人

## 部署架构

### 生产环境架构图

```mermaid
graph TB
    subgraph "负载均衡层"
        A[负载均衡器<br/>Nginx/HAProxy]
    end
    
    subgraph "应用服务层"
        B1[应用服务器1<br/>Spring Boot]
        B2[应用服务器2<br/>Spring Boot]
        B3[应用服务器N<br/>Spring Boot]
    end
    
    subgraph "数据存储层"
        C1[主数据库<br/>PostgreSQL]
        C2[从数据库<br/>PostgreSQL]
        D[缓存服务<br/>Redis Cluster]
        E[文件存储<br/>MinIO/S3]
    end
    
    subgraph "监控告警层"
        F[监控系统<br/>Prometheus+Grafana]
        G[日志系统<br/>ELK]
        H[告警系统<br/>AlertManager]
    end
    
    A --> B1
    A --> B2
    A --> B3
    
    B1 --> C1
    B2 --> C1
    B3 --> C1
    C1 --> C2
    
    B1 --> D
    B2 --> D
    B3 --> D
    
    B1 --> E
    B2 --> E
    B3 --> E
    
    C1 --> F
    D --> F
    B1 --> G
    B2 --> G
    B3 --> G
    
    F --> H
```

## 环境配置

### 系统要求

#### 应用服务器
- **操作系统**: CentOS 7.9+ / Ubuntu 20.04+
- **CPU**: 4核+
- **内存**: 8GB+
- **存储**: 50GB+ 可用空间
- **网络**: 稳定的内外网连接

#### 数据库服务器
- **操作系统**: CentOS 7.9+ / Ubuntu 20.04+
- **CPU**: 4核+
- **内存**: 16GB+
- **存储**: 100GB+ SSD存储
- **网络**: 高速内网连接

#### 缓存服务器
- **操作系统**: CentOS 7.9+ / Ubuntu 20.04+
- **CPU**: 2核+
- **内存**: 8GB+
- **存储**: 20GB+ 可用空间
- **网络**: 高速内网连接

### 软件依赖

| 组件 | 版本 | 用途 |
|------|------|------|
| **Java JDK** | 17+ | 运行Spring Boot应用 |
| **PostgreSQL** | 13+ | 主数据库 |
| **Redis** | 6+ | 缓存服务 |
| **Nginx** | 1.20+ | 反向代理和负载均衡 |
| **Docker** | 20.10+ | 容器化部署 |
| **Docker Compose** | 1.29+ | 容器编排 |

## 部署方式

### 1. Docker Compose部署（推荐）

#### 环境准备
```bash
# 安装Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# 安装Docker Compose
curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose
```

#### 配置文件准备
```yaml
# docker-compose.yml
version: '3.8'

services:
  postgres:
    image: postgres:13
    container_name: flowplan-postgres
    restart: always
    environment:
      POSTGRES_DB: flowplan
      POSTGRES_USER: flowplan
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./database/migrations:/docker-entrypoint-initdb.d
    ports:
      - "5432:5432"
    networks:
      - flowplan-network

  redis:
    image: redis:6-alpine
    container_name: flowplan-redis
    restart: always
    ports:
      - "6379:6379"
    networks:
      - flowplan-network

  app:
    build: 
      context: .
      dockerfile: Dockerfile
    container_name: flowplan-app
    restart: always
    ports:
      - "8080:8080"
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - DB_HOST=postgres
      - DB_PORT=5432
      - DB_NAME=flowplan
      - DB_USERNAME=flowplan
      - DB_PASSWORD=${DB_PASSWORD}
      - REDIS_HOST=redis
      - REDIS_PORT=6379
    depends_on:
      - postgres
      - redis
    networks:
      - flowplan-network

  nginx:
    image: nginx:alpine
    container_name: flowplan-nginx
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx/conf:/etc/nginx/conf.d
      - ./nginx/certs:/etc/nginx/certs
      - ./nginx/logs:/var/log/nginx
    depends_on:
      - app
    networks:
      - flowplan-network

volumes:
  postgres_data:

networks:
  flowplan-network:
    driver: bridge
```

#### 部署步骤
```bash
# 1. 克隆项目
git clone https://github.com/your-org/flowplan.git
cd flowplan

# 2. 设置环境变量
echo "DB_PASSWORD=your_secure_password" > .env

# 3. 启动服务
docker-compose up -d

# 4. 查看服务状态
docker-compose ps

# 5. 查看日志
docker-compose logs -f
```

### 2. 传统部署方式

#### Java应用部署
```bash
# 1. 构建应用
cd spring_backend
./gradlew build

# 2. 复制JAR文件
cp build/libs/flowplan-*.jar /opt/flowplan/app.jar

# 3. 创建系统服务
cat > /etc/systemd/system/flowplan.service << EOF
[Unit]
Description=FlowPlan Application
After=network.target

[Service]
Type=simple
User=flowplan
WorkingDirectory=/opt/flowplan
ExecStart=/usr/bin/java -jar app.jar
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# 4. 启动服务
systemctl daemon-reload
systemctl enable flowplan
systemctl start flowplan
```

#### Nginx配置
```nginx
# /etc/nginx/conf.d/flowplan.conf
upstream flowplan_backend {
    server 127.0.0.1:8080;
    # 可以添加更多应用服务器
    # server 127.0.0.1:8081;
}

server {
    listen 80;
    server_name flowplan.yourdomain.com;
    
    # 重定向到HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name flowplan.yourdomain.com;
    
    ssl_certificate /etc/nginx/certs/flowplan.crt;
    ssl_certificate_key /etc/nginx/certs/flowplan.key;
    
    # SSL配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512;
    ssl_prefer_server_ciphers off;
    
    # 安全头
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header X-Content-Type-Options "nosniff" always;
    
    location / {
        proxy_pass http://flowplan_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    location /actuator/ {
        deny all;
        return 404;
    }
}
```

## 监控告警

### 应用监控

#### Prometheus配置
```yaml
# prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'flowplan'
    static_configs:
      - targets: ['localhost:8080']
    metrics_path: '/actuator/prometheus'
```

#### Grafana仪表板
推荐创建以下监控面板：
1. **应用健康状态**: JVM内存、线程、GC情况
2. **HTTP请求**: QPS、响应时间、错误率
3. **数据库连接**: 连接池使用率、查询性能
4. **缓存性能**: Redis命中率、内存使用
5. **业务指标**: 项目创建数、待办完成率

### 日志管理

#### ELK配置
```yaml
# logstash.conf
input {
  file {
    path => "/opt/flowplan/logs/*.log"
    start_position => "beginning"
    sincedb_path => "/dev/null"
  }
}

filter {
  grok {
    match => { "message" => "%{TIMESTAMP_ISO8601:timestamp} %{LOGLEVEL:level} %{DATA:logger} - %{GREEDYDATA:message}" }
  }
  
  date {
    match => [ "timestamp", "yyyy-MM-dd HH:mm:ss,SSS" ]
  }
}

output {
  elasticsearch {
    hosts => ["localhost:9200"]
    index => "flowplan-%{+YYYY.MM.dd}"
  }
}
```

#### 日志级别配置
```yaml
# application-prod.yml
logging:
  level:
    com.flowplan: INFO
    org.springframework.web: WARN
    org.hibernate: WARN
  file:
    name: /opt/flowplan/logs/flowplan.log
  logback:
    rollingpolicy:
      max-file-size: 100MB
      total-size-cap: 10GB
      max-history: 30
```

### 告警规则

#### Prometheus告警规则
```yaml
groups:
- name: flowplan-alerts
  rules:
  - alert: HighErrorRate
    expr: rate(http_server_requests_seconds_count{status=~"5.."}[5m]) > 0.05
    for: 2m
    labels:
      severity: warning
    annotations:
      summary: "High error rate (instance {{ $labels.instance }})"
      description: "HTTP error rate is above 5% for 5 minutes\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}"

  - alert: HighLatency
    expr: histogram_quantile(0.95, sum(rate(http_server_requests_seconds_bucket[5m])) by (le)) > 2
    for: 2m
    labels:
      severity: warning
    annotations:
      summary: "High latency (instance {{ $labels.instance }})"
      description: "HTTP request latency is above 2 seconds\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}"

  - alert: LowDiskSpace
    expr: node_filesystem_free_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"} < 0.1
    for: 5m
    labels:
      severity: critical
    annotations:
      summary: "Low disk space (instance {{ $labels.instance }})"
      description: "Disk space is below 10%\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}"
```

## 备份恢复

### 数据库备份

#### 自动备份脚本
```bash
#!/bin/bash
# backup.sh

BACKUP_DIR="/opt/flowplan/backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/flowplan_$DATE.sql"

# 创建备份目录
mkdir -p $BACKUP_DIR

# 执行数据库备份
pg_dump -h localhost -U flowplan -d flowplan > $BACKUP_FILE

# 压缩备份文件
gzip $BACKUP_FILE

# 删除7天前的备份
find $BACKUP_DIR -name "flowplan_*.sql.gz" -mtime +7 -delete

# 记录日志
echo "$(date): Database backup completed - $BACKUP_FILE.gz" >> /var/log/flowplan_backup.log
```

#### 定时任务配置
```bash
# 添加到crontab
0 2 * * * /opt/flowplan/scripts/backup.sh
```

### 应用备份

#### 配置文件备份
```bash
# 备份重要配置文件
tar -czf /opt/flowplan/backups/config_$(date +%Y%m%d).tar.gz \
    /opt/flowplan/application-prod.yml \
    /opt/flowplan/nginx/conf/ \
    /etc/systemd/system/flowplan.service
```

### 灾难恢复

#### 恢复流程
```bash
# 1. 停止应用服务
systemctl stop flowplan

# 2. 恢复数据库
gunzip < /opt/flowplan/backups/flowplan_20240320_020000.sql.gz | psql -h localhost -U flowplan -d flowplan

# 3. 恢复配置文件（如需要）
tar -xzf /opt/flowplan/backups/config_20240320.tar.gz -C /

# 4. 启动服务
systemctl start flowplan
```

## 性能调优

### JVM调优

#### 启动参数配置
```bash
# application-prod.yml 或 启动脚本
JAVA_OPTS="-Xms2g -Xmx4g \
           -XX:+UseG1GC \
           -XX:MaxGCPauseMillis=200 \
           -XX:+UnlockExperimentalVMOptions \
           -XX:+UseStringDeduplication \
           -XX:+HeapDumpOnOutOfMemoryError \
           -XX:HeapDumpPath=/opt/flowplan/dumps/ \
           -XX:+UseCompressedOops \
           -Dcom.sun.management.jmxremote \
           -Dcom.sun.management.jmxremote.port=9999 \
           -Dcom.sun.management.jmxremote.authenticate=false \
           -Dcom.sun.management.jmxremote.ssl=false"
```

### 数据库调优

#### PostgreSQL配置优化
```conf
# postgresql.conf
# 内存配置
shared_buffers = 256MB
effective_cache_size = 1GB
work_mem = 4MB
maintenance_work_mem = 64MB

# 检查点配置
checkpoint_completion_target = 0.9
wal_buffers = 16MB
min_wal_size = 100MB
max_wal_size = 2GB

# 查询优化
random_page_cost = 1.1
effective_io_concurrency = 200

# 连接配置
max_connections = 100
```

### Redis调优

#### Redis配置优化
```conf
# redis.conf
# 内存配置
maxmemory 2gb
maxmemory-policy allkeys-lru

# 持久化配置
save 900 1
save 300 10
save 60 10000

# 网络配置
tcp-keepalive 300
timeout 0
```

## 安全配置

### 网络安全

#### 防火墙配置
```bash
# iptables规则
# 允许SSH
iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# 允许HTTP/HTTPS
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -p tcp --dport 443 -j ACCEPT

# 允许应用端口（仅内网）
iptables -A INPUT -p tcp --dport 8080 -s 192.168.0.0/16 -j ACCEPT

# 允许数据库端口（仅应用服务器）
iptables -A INPUT -p tcp --dport 5432 -s 192.168.1.100 -j ACCEPT

# 允许Redis端口（仅应用服务器）
iptables -A INPUT -p tcp --dport 6379 -s 192.168.1.100 -j ACCEPT

# 默认拒绝
iptables -P INPUT DROP
```

### 应用安全

#### Spring Security配置
```yaml
# application-prod.yml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: https://your-auth-server.com

# JWT配置
flowplan:
  security:
    jwt:
      secret: ${JWT_SECRET}
      expiration: 86400
```

## 日常运维

### 健康检查

#### 应用健康检查脚本
```bash
#!/bin/bash
# health-check.sh

# 检查应用状态
APP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/actuator/health)
if [ $APP_STATUS -ne 200 ]; then
    echo "应用服务异常，HTTP状态码: $APP_STATUS"
    exit 1
fi

# 检查数据库连接
DB_STATUS=$(psql -h localhost -U flowplan -d flowplan -c "SELECT 1;" >/dev/null 2>&1 && echo "OK" || echo "ERROR")
if [ "$DB_STATUS" != "OK" ]; then
    echo "数据库连接异常"
    exit 1
fi

# 检查Redis连接
REDIS_STATUS=$(redis-cli ping)
if [ "$REDIS_STATUS" != "PONG" ]; then
    echo "Redis服务异常"
    exit 1
fi

echo "所有服务正常"
```

### 日志分析

#### 常用日志分析命令
```bash
# 查看错误日志
grep -i "error\|exception" /opt/flowplan/logs/flowplan.log

# 统计API调用次数
grep "GET\|POST\|PUT\|DELETE" /opt/flowplan/logs/flowplan.log | \
    awk '{print $6}' | sort | uniq -c | sort -nr

# 查看最慢的请求
grep "ms" /opt/flowplan/logs/flowplan.log | \
    awk '{print $8, $0}' | sort -nr | head -10
```

## 版本升级

### 升级流程

#### 1. 准备阶段
```bash
# 1. 备份当前版本
tar -czf flowplan_backup_$(date +%Y%m%d).tar.gz /opt/flowplan

# 2. 拉取新版本代码
cd /opt/flowplan
git fetch origin
git checkout tags/v1.2.0
```

#### 2. 数据库升级
```bash
# 1. 检查数据库迁移脚本
ls -la database/migrations/

# 2. 执行迁移脚本
psql -h localhost -U flowplan -d flowplan -f database/migrations/V004__new_features.sql
```

#### 3. 应用升级
```bash
# 1. 停止当前服务
systemctl stop flowplan

# 2. 构建新版本
cd spring_backend
./gradlew build

# 3. 替换JAR文件
cp build/libs/flowplan-*.jar /opt/flowplan/app.jar

# 4. 启动服务
systemctl start flowplan
```

#### 4. 验证升级
```bash
# 1. 检查应用状态
curl http://localhost:8080/actuator/health

# 2. 验证核心功能
curl http://localhost:8080/api/projects

# 3. 检查日志
tail -f /opt/flowplan/logs/flowplan.log
```

## 故障排除

### 常见问题

#### 1. 应用启动失败
```bash
# 检查端口占用
lsof -i :8080

# 查看应用日志
tail -f /opt/flowplan/logs/flowplan.log

# 检查系统资源
free -h
df -h
```

#### 2. 数据库连接失败
```bash
# 检查数据库服务状态
systemctl status postgresql

# 检查连接配置
psql -h localhost -U flowplan -d flowplan -c "SELECT version();"

# 查看数据库日志
tail -f /var/lib/pgsql/data/log/postgresql-*.log
```

#### 3. Redis连接失败
```bash
# 检查Redis服务状态
systemctl status redis

# 测试Redis连接
redis-cli ping

# 查看Redis配置
redis-cli config get bind
```

## 更新记录

| 版本 | 日期 | 修改内容 | 修改人 |
|------|------|----------|--------|
| v1.0.0 | 2024-03-20 | 初始版本，完整部署运维指南 | 运维团队 |

---

**最后更新：** 2024年3月20日  
**文档状态：** 已发布