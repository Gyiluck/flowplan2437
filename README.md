# FlowPlan 需求全生命周期智能管理平台

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter Version](https://img.shields.io/badge/Flutter-3.22%2B-blue)](https://flutter.dev)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.2-green)](https://spring.io/projects/spring-boot)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17%2B-blue)](https://www.postgresql.org)

## 📋 项目概述

FlowPlan 是面向需求从收集到交付的全生命周期智能管理平台，以「**Excel 需求承载 + 待办任务驱动 + 多维度关联 + AI 智能辅助**」为核心，解决需求信息分散、流程节点不透明、协作低效、知识难复用、异常定位慢五大痛点。

### 🎯 核心价值
- **📊 Excel需求承载**：以Excel为载体，保持需求收集的传统习惯
- **✅ 待办任务驱动**：将需求转化为可执行的待办任务，确保落地执行
- **🔗 多维度关联**：建立需求、任务、项目、人员之间的关联关系
- **🤖 AI智能辅助**：利用AI技术提供智能分析和决策支持
- **👥 实时协作**：支持团队成员间的实时沟通与状态同步
- **🖥️ 多平台自适应**：支持移动端、桌面端和Web端的自适应UI

### 🛠️ 技术架构

### 📱 客户端
- **Flutter 3.22.x** - 跨平台移动应用框架
- **Riverpod** - 现代化状态管理解决方案
- **Dio** - 高性能网络请求框架
- **Drift + Hive** - 本地数据存储和缓存方案

### 🔧 服务端
- **Spring Boot 3.2.x** - 企业级后端服务框架
- **Spring Security + JWT** - 安全认证授权体系
- **Spring Data JPA** - 数据持久化解决方案
- **PostgreSQL 17+** - 高性能关系型数据库
- **Redis 6+** - 内存缓存和会话管理

### 🔄 系统架构图

```mermaid
graph TB
    A[📱 Flutter客户端] --> B[🌐 API Gateway]
    B --> C[🔧 Spring Boot后端]
    C --> D[📄 PostgreSQL数据库]
    C --> E[⚡ Redis缓存]
    C --> F[🤖 AI服务API]
    
    subgraph "🛠️ 后端服务"
        C1[🔐 认证服务]
        C2[📁 项目服务]
        C3[✅ 待办服务]
        C4[📈 Excel服务]
        C5[🤖 AI服务]
    end
    
    C --> C1
    C --> C2
    C --> C3
    C --> C4
    C --> C5
```

## ✨ 核心功能

### 📈 Excel需求管理
- **文件上传**：支持Excel需求文件上传和解析
- **结构化存储**：将Excel内容结构化存储到数据库
- **版本管理**：跟踪需求文件的变更历史

### ✅ 待办任务管理
- **任务创建**：从需求自动生成或手动创建任务
- **状态跟踪**：8步任务流程管理（沟通→排期→文档→数据源→开发→测试→UAT→发布）
- **负载均衡**：根据团队成员工作量智能分配任务

### 🔗 多维度关联分析
- **需求追溯**：从需求到任务的完整追溯链路
- **影响分析**：分析需求变更的影响范围
- **依赖关系**：管理任务间的依赖关系

### 🤖 AI智能辅助
- **智能分类**：自动对需求进行分类和标签
- **优先级建议**：基于业务价值和技术复杂度的优先级推荐
- **风险预警**：识别潜在的项目风险和瓶颈
- **文档生成**：自动生成项目文档和报告

### 👥 实时协作通知
- **实时通信**：支持团队成员间的实时消息交流
- **状态同步**：任务状态变更实时通知相关人员
- **提醒机制**：智能提醒任务截止日期和重要事件

### 📶 离线/在线模式切换
- **本地数据存储**：使用Drift + Hive混合存储方案，关系型数据用Drift，配置缓存用Hive
- **网络状态监听**：自动检测网络连接状态并切换模式
- **数据同步机制**：在网络恢复时自动同步本地更改到服务器
- **手动同步**：支持手动触发数据同步操作
- **强制模式切换**：允许用户强制切换到离线或在线模式

## 📁 项目结构

```
flowplan/
├── 📱 flutter_app/              # Flutter移动端应用
│   ├── lib/
│   │   ├── core/                  # 核心模块（配置、路由等）
│   │   ├── data/                  # 数据层（API、模型、仓库）
│   │   ├── domain/                # 业务领域层（实体、用例）
│   │   └── presentation/         # 表示层（页面、组件、状态）
│   ├── test/                    # 单元测试和集成测试
│   └── pubspec.yaml             # Flutter依赖配置
├── 🔧 spring_backend/           # Spring Boot后端服务
│   ├── src/main/java/com/flowplan/
│   │   ├── auth/                  # 认证授权模块
│   │   ├── project/               # 项目管理模块
│   │   ├── todo/                  # 待办任务模块
│   │   ├── excel/                 # Excel处理模块
│   │   ├── ai/                    # AI服务模块
│   │   └── entity/                # 数据实体定义
│   └── src/test/                # 后端单元测试
├── 📄 database/                # 数据库脚本和配置
│   ├── schema.sql               # 数据库表结构
│   └── init.sql                 # 初始化数据
├── 📚 docs/                   # 项目文档
│   ├── architecture/            # 架构设计文档
│   ├── development/             # 开发指南
│   ├── deployment/              # 部署运维文档
│   └── user-guide/              # 用户指南
├── 🐳 docker/                 # Docker配置文件
└── 📃 scripts/                # 构建和部署脚本
```

## 🚀 快速开始

### 💻 环境要求

| 组件 | 版本要求 | 说明 |
|------|----------|------|
| **Flutter SDK** | >= 3.22.0 | 移动端开发框架 |
| **Java JDK** | 21 | 后端开发环境 |
| **PostgreSQL** | 17 | 主数据库 |
| **Redis** | 6+ | 缓存数据库 |
| **Docker** | 20.10+ | 可选，用于容器化部署 |

### 🛠️ 安装与运行

#### 1️⃣ 克隆项目
```
git clone https://github.com/your-org/flowplan.git
cd flowplan
```

#### 2️⃣ 初始化数据库
```
# 创建数据库
psql -U postgres -c "CREATE DATABASE flowplan;"

# 执行数据库脚本
psql -U postgres -d flowplan -f database/schema.sql
psql -U postgres -d flowplan -f database/init.sql
```

#### 3️⃣ 启动后端服务
```
cd spring_backend

# 使用Gradle启动
./gradlew bootRun

# 或者使用Docker
docker-compose up -d
```
服务将在 **http://localhost:8080** 启动

#### 4️⃣ 启动前端应用
```
cd flutter_app

# 安装依赖
flutter pub get

# 启用 Windows、web 桌面支持
# flutter config --enable-windows-desktop
# flutter create --platforms=windows
# flutter create --platforms=web

# 启动应用（选择模拟器或连接设备）
Windows 桌面平台 - 通过 flutter run -d windows 命令运行
Web 平台 - 通过 flutter run -d edge 命令运行
```

### 📋 默认账户
系统初始化后，可使用以下账户登录：

| 角色 | 用户名 | 密码 | 说明 |
|------|--------|------|------|
| 管理员 | admin | admin123 | 系统管理员账户 |
| 产品经理 | product_manager | flowplan123 | 需求管理账户 |
| 开发人员 | zhang_san | flowplan123 | 开发人员账户 |
| 测试人员 | test_engineer | flowplan123 | 测试人员账户 |

## 📚 文档与资源

### 🗺️ 文档导航
- **📚 [完整文档](docs/README.md)** - 详细的项目文档库
- **🏠 [快速开始](docs/development/getting-started.md)** - 环境搭建和项目启动
- **🏦 [系统架构](docs/architecture/system-architecture.md)** - 技术架构设计
- **📄 [数据库设计](docs/architecture/database-design.md)** - 数据模型和关系
- **🔗 [API文档](docs/architecture/api-design.md)** - 接口规范和使用说明
- **📜 [编码规范](docs/development/coding-standards.md)** - 代码规范和最佳实践

### 🔗 相关链接
- **🌐 [在线演示](https://flowplan-demo.example.com)** - 体验在线版本
- **📊 [项目看板](https://github.com/orgs/your-org/projects/1)** - 开发进度跟踪
- **💬 [问题反馈](https://github.com/your-org/flowplan/issues)** - 提交Bug和功能建议
- **📧 [邮件联系](mailto:flowplan-team@example.com)** - 商务合作咨询

## 🤝 贡献指南

我们欢迎任何形式的贡献！请遵循以下步骤：

1. **Fork** 项目到你的GitHub账户
2. **创建特性分支** (`git checkout -b feature/amazing-feature`)
3. **提交更改** (`git commit -m 'Add some amazing feature'`)
4. **推送分支** (`git push origin feature/amazing-feature`)
5. **创建 Pull Request**

详细的贡献指南请参考 [CONTRIBUTING.md](CONTRIBUTING.md)

## 📅 开发路线图

### 🏆 v1.0.0 (当前版本)
- ✅ 基础需求管理功能
- ✅ Excel文件上传和解析
- ✅ 待办任务管理系统
- ✅ 基础的AI辅助功能
- ✅ 离线/在线模式切换功能

### 🛣️ v1.1.0 (计划中)
- 🔄 增强的多维度关联分析
- 📈 更丰富的数据可视化
- 🔔 实时通知和提醒系统
- 📊 项目统计和报表功能

### 🌌 v2.0.0 (远期规划)
- 🌐 Web端支持
- 👥 多租户架构
- 🔗 第三方系统集成
- 🤖 高级AI功能

## 🏆 项目状态

![Build Status](https://img.shields.io/badge/build-passing-brightgreen)
![Test Coverage](https://img.shields.io/badge/coverage-85%25-green)
![Code Quality](https://img.shields.io/badge/quality-A-brightgreen)
![Last Commit](https://img.shields.io/github/last-commit/your-org/flowplan)

## 📜 许可证

本项目采用 [MIT 许可证](LICENSE) - 查看文件了解详情。

---

<div align="center">
  <p>🎆 <strong>由 FlowPlan 团队精心打造</strong> 🎆</p>
  <p>如果这个项目对你有帮助，请给我们一个 ⭐ 支持！</p>
</div>