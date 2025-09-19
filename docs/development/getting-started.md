# FlowPlan 快速开始指南

## 概述

本指南将帮助你快速搭建FlowPlan的开发环境，从零开始启动项目。无论你是新加入的团队成员还是想要体验FlowPlan功能的开发者，都能通过本指南快速上手。

## 目标读者

- 新加入项目的开发人员
- 想要本地部署FlowPlan的用户
- 对项目感兴趣的开发者

## 环境要求

### 系统要求
- **操作系统**: Windows 10+, macOS 10.15+, Ubuntu 18.04+
- **内存**: 至少 8GB RAM（推荐 16GB）
- **存储**: 至少 10GB 可用空间
- **网络**: 稳定的网络连接（用于下载依赖）

### 软件依赖

| 软件 | 版本要求 | 下载地址 | 说明 |
|------|----------|----------|------|
| **Java JDK** | 17+ | [Oracle](https://www.oracle.com/java/technologies/downloads/) | 后端开发环境 |
| **Flutter SDK** | 3.22.0+ | [Flutter官网](https://flutter.dev/docs/get-started/install) | 前端开发框架 |
| **PostgreSQL** | 13+ | [PostgreSQL官网](https://www.postgresql.org/download/) | 主数据库 |
| **Redis** | 6+ | [Redis官网](https://redis.io/download) | 缓存数据库 |
| **Git** | 2.30+ | [Git官网](https://git-scm.com/downloads) | 版本控制工具 |
| **Docker** | 20.10+ | [Docker官网](https://www.docker.com/get-started) | 可选，容器化部署 |

### 开发工具推荐

| 工具 | 类型 | 推荐原因 |
|------|------|----------|
| **IntelliJ IDEA** | Java IDE | 强大的Java开发支持，内置Spring Boot插件 |
| **Android Studio** | Flutter IDE | Google官方推荐，完整的Flutter开发环境 |
| **VS Code** | 通用编辑器 | 轻量级，丰富的插件生态 |
| **DBeaver** | 数据库工具 | 免费的数据库管理工具 |
| **Postman** | API测试 | API接口测试和文档工具 |

## 快速安装指南

### 1. 安装Java JDK

#### Windows
```bash
# 使用Chocolatey安装
choco install openjdk21

# 验证安装
java -version
javac -version
```

#### macOS
```bash
# 使用Homebrew安装
brew install openjdk@21

# 验证安装
java -version
javac -version
```

#### Linux (Ubuntu)
```bash
# 安装OpenJDK 21
sudo apt update
sudo apt install openjdk-21-jdk

# 验证安装
java -version
javac -version
```

### 2. 安装Flutter SDK

#### Windows
1. 下载Flutter SDK压缩包
2. 解压到 `C:\flutter`
3. 添加到系统PATH: `C:\flutter\bin`
4. 验证安装:
```bash
flutter --version
flutter doctor
```

#### macOS/Linux
```bash
# 下载并解压Flutter
cd ~/development
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_3.22.0-stable.zip
unzip flutter_macos_3.22.0-stable.zip

# 添加到PATH
export PATH="$PATH:`pwd`/flutter/bin"

# 验证安装
flutter --version
flutter doctor
```

### 3. 安装PostgreSQL

#### 使用Docker (推荐)
```bash
# 创建PostgreSQL容器
docker run --name flowplan-postgres \
  -e POSTGRES_DB=flowplan \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=password \
  -p 5432:5432 \
  -d postgres:17

# 验证安装
docker exec -it flowplan-postgres psql -U postgres -d flowplan -c "SELECT version();"
```

#### 直接安装
按照PostgreSQL官网指导安装17版本，并创建名为 `flowplan` 的数据库。

### 4. 安装Redis

#### 使用Docker (推荐)
```bash
# 创建Redis容器
docker run --name flowplan-redis \
  -p 6379:6379 \
  -d redis:6-alpine

# 验证安装
docker exec -it flowplan-redis redis-cli ping
```

#### 直接安装
按照Redis官网指导安装并启动服务。

## 项目环境搭建

### 1. 克隆项目代码

```bash
# 克隆项目
git clone https://github.com/your-org/flowplan.git
cd flowplan

# 查看项目结构
ls -la
```

### 2. 配置环境变量

#### 创建环境配置文件
```bash
# 复制环境变量模板
cp .env.example .env

# 编辑配置文件
vim .env
```

#### 环境变量配置示例
```bash
# 数据库配置
DB_HOST=localhost
DB_PORT=5432
DB_NAME=flowplan
DB_USERNAME=postgres
DB_PASSWORD=password

# Redis配置
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=

# JWT配置
JWT_SECRET=your-secret-key-here
JWT_EXPIRATION=86400

# AI服务配置
AI_API_KEY=your-ai-api-key
AI_BASE_URL=https://dashscope.aliyuncs.com/api/v1

# 文件存储配置
UPLOAD_PATH=./uploads
MAX_FILE_SIZE=100MB
```

### 3. 初始化数据库

```bash
# 连接数据库
psql -h localhost -U postgres -d flowplan

# 执行数据库脚本
\i database/schema.sql
\i database/init.sql

# 验证表创建
\dt
```

或者使用脚本：
```bash
# 自动执行数据库初始化
./scripts/init-database.sh
```

### 4. 启动后端服务

```bash
cd spring_backend

# 安装依赖并启动
./gradlew bootRun

# 或者在开发模式下启动
./gradlew bootRun --args='--spring.profiles.active=dev'
```

**验证后端启动**:
访问 http://localhost:8080/actuator/health 应该返回:
```json
{"status":"UP"}
```

### 5. 启动前端应用

```bash
cd flutter_app

# 安装依赖
flutter pub get

# 检查Flutter环境
flutter doctor

# 启动应用(选择设备)
flutter run

# 或者指定设备启动
flutter run -d chrome  # Web版本
flutter run -d emulator-5554  # Android模拟器
```

## 开发工具配置

### 1. IntelliJ IDEA配置

#### 必需插件
- Spring Boot
- Lombok
- Flutter
- Database Navigator

#### 项目导入
1. File → Open → 选择 `spring_backend` 目录
2. 等待Gradle同步完成
3. 配置JDK 17
4. 运行 `FlowPlanApplication.main()`

#### 数据库连接配置
1. 打开Database工具窗口
2. 添加PostgreSQL数据源
3. 配置连接信息：
   - Host: localhost
   - Port: 5432
   - Database: flowplan
   - User: postgres
   - Password: password

### 2. Android Studio配置

#### Flutter项目设置
1. Open an existing project → 选择 `flutter_app` 目录
2. 等待Flutter pub get完成
3. 配置Flutter SDK路径
4. 创建虚拟设备或连接真机

#### 调试配置
1. 编辑配置：Run/Debug Configurations
2. 添加Flutter应用配置
3. 设置入口文件：`lib/main.dart`

### 3. VS Code配置

#### 推荐插件
```json
{
  "recommendations": [
    "dart-code.flutter",
    "dart-code.dart-code",
    "redhat.java",
    "vscjava.vscode-spring-boot-dashboard",
    "ms-vscode.vscode-json",
    "bradlc.vscode-tailwindcss"
  ]
}
```

#### 工作区配置
```json
{
  "folders": [
    {"path": "./spring_backend"},
    {"path": "./flutter_app"},
    {"path": "./docs"}
  ],
  "settings": {
    "java.home": "/path/to/java17",
    "dart.flutterSdkPath": "/path/to/flutter"
  }
}
```

## 常见问题解决

### 1. Flutter相关问题

#### Flutter Doctor检查失败
```bash
# 常见解决方案
flutter doctor --android-licenses  # 接受Android许可
flutter doctor -v  # 查看详细错误信息
```

#### 依赖冲突
```bash
# 清理并重新获取依赖
flutter clean
flutter pub get
```

#### 模拟器启动失败
```bash
# 查看可用设备
flutter devices

# 创建新的Android模拟器
flutter emulators --create

# 启动iOS模拟器（仅macOS）
open -a Simulator
```

### 2. 后端相关问题

#### 端口占用
```bash
# Windows
netstat -ano | findstr :8080
taskkill /PID <PID> /F

# macOS/Linux
lsof -ti:8080 | xargs kill -9
```

#### 数据库连接失败
```bash
# 检查PostgreSQL服务状态
# Windows
sc query postgresql-x64-13

# macOS
brew services list | grep postgresql

# Linux
systemctl status postgresql
```

#### Gradle构建失败
```bash
# 清理Gradle缓存
./gradlew clean

# 重新下载依赖
./gradlew build --refresh-dependencies
```

### 3. 数据库相关问题

#### 权限不足
```sql
-- 授予用户权限
GRANT ALL PRIVILEGES ON DATABASE flowplan TO postgres;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
```

#### 字符编码问题
```sql
-- 检查数据库编码
SELECT datname, datcollate, datctype FROM pg_database WHERE datname='flowplan';

-- 重新创建数据库（如果需要）
DROP DATABASE flowplan;
CREATE DATABASE flowplan WITH ENCODING 'UTF8' LC_COLLATE='zh_CN.UTF-8' LC_CTYPE='zh_CN.UTF-8';
```

## 开发调试技巧

### 1. 后端调试

#### 开启Debug模式
```yaml
# application-dev.yml
logging:
  level:
    com.flowplan: DEBUG
    org.springframework.web: DEBUG
```

#### 远程调试
```bash
# 启动时添加JVM参数
./gradlew bootRun --debug-jvm
```

### 2. 前端调试

#### Flutter Inspector
- 在Android Studio中使用Flutter Inspector
- 实时查看Widget树和属性

#### 网络请求调试
```dart
// 启用Dio日志拦截器
dio.interceptors.add(LogInterceptor(
  requestBody: true,
  responseBody: true,
));
```

#### 性能分析
```bash
# 性能分析模式启动
flutter run --profile
```

## 团队协作配置

### 1. Git配置

#### 提交规范
```bash
# 安装commitizen
npm install -g commitizen cz-conventional-changelog

# 配置
echo '{ "path": "cz-conventional-changelog" }' > ~/.czrc
```

#### 分支策略
- `main`: 主分支，生产环境代码
- `develop`: 开发分支，集成测试
- `feature/*`: 功能分支
- `hotfix/*`: 热修复分支

### 2. 代码质量

#### Java代码格式化
使用IntelliJ IDEA的默认代码格式化配置。

#### Dart代码格式化
```bash
# 格式化Flutter代码
dart format lib/
```

#### 代码检查
```bash
# Flutter代码检查
flutter analyze

# Java代码检查（使用SpotBugs等工具）
./gradlew check
```

## 性能优化建议

### 1. 数据库优化
- 启用连接池
- 合理配置缓存大小
- 定期分析查询计划

### 2. 应用优化
- 启用Redis缓存
- 配置合适的JVM参数
- 使用异步处理长时间任务

### 3. 前端优化
- 启用代码分割
- 使用图片压缩
- 实施懒加载策略

## 下一步

恭喜！你已经成功搭建了FlowPlan开发环境。接下来建议：

1. **熟悉项目结构** - 阅读 [项目架构文档](../architecture/system-architecture.md)
2. **了解API接口** - 查看 [API设计文档](../architecture/api-design.md)
3. **学习编码规范** - 参考 [编码规范文档](coding-standards.md)
4. **参与开发** - 查看 [Git工作流文档](git-workflow.md)

## 获取帮助

如果在环境搭建过程中遇到问题：

1. **查看FAQ** - [常见问题文档](../user-guide/faq.md)
2. **提交Issue** - [GitHub Issues](https://github.com/your-org/flowplan/issues)
3. **技术交流** - 加入项目技术群
4. **邮件联系** - flowplan-dev@example.com

---

**最后更新：** 2024年3月20日  
**文档版本：** v1.0.0