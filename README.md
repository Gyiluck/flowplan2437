# FlowPlan 需求全生命周期智能管理平台

## 项目概述

FlowPlan 是面向需求从收集到交付的全生命周期智能管理平台，以「Excel 需求承载 + 待办任务驱动 + 多维度关联 + AI 智能辅助」为核心，解决需求信息分散、流程节点不透明、协作低效、知识难复用、异常定位慢五大痛点。

## 技术架构

### 客户端
- **Flutter 3.22.x** - 跨平台移动应用框架
- **Riverpod** - 状态管理
- **Dio** - 网络请求框架
- **Drift + Hive** - 本地数据存储

### 服务端
- **Spring Boot 3.2.x** - 后端服务框架
- **Spring Security + JWT** - 认证授权
- **Spring Data JPA** - 数据持久化
- **PostgreSQL** - 主数据库
- **Redis** - 缓存

### 核心功能
1. Excel需求文件上传与管理
2. 待办任务创建与跟踪
3. 多维度关联分析
4. AI智能辅助决策
5. 实时协作与通知

## 目录结构

```
flowplan/
├── flutter_app/          # Flutter客户端应用
├── spring_backend/       # Spring Boot后端服务
├── database/             # 数据库脚本
├── docs/                 # 项目文档
└── docker/               # Docker配置
```

## 快速开始

### 环境要求
- Flutter SDK >= 3.22.0
- Java 17+
- PostgreSQL 13+
- Redis 6+

### 安装与运行

1. 克隆项目
```bash
git clone <repository-url>
cd flowplan
```

2. 启动后端服务
```bash
cd spring_backend
./gradlew bootRun
```

3. 启动前端应用
```bash
cd flutter_app
flutter pub get
flutter run
```

## 开发指南

详细的开发指南请参考 [docs/development.md](docs/development.md)

## 许可证

本项目采用 MIT 许可证