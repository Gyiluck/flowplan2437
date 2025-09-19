# FlowPlan 开发指南

## 项目实施计划总结

### 已完成的任务

#### 1. 项目初始化 ✅
- [x] 创建项目基础目录结构
- [x] 配置Docker环境 (`docker-compose.yml`)
- [x] 创建环境配置文件 (`.env.example`)
- [x] 设置Git忽略规则 (`.gitignore`)

#### 2. Flutter客户端初始化 ✅
- [x] 创建Flutter项目配置 (`pubspec.yaml`)
- [x] 搭建Clean Architecture目录结构
- [x] 配置依赖包 (Riverpod, Dio, Drift等)
- [x] 创建应用入口文件 (`main.dart`, `app.dart`)

#### 3. Spring Boot后端初始化 ✅
- [x] 创建Gradle构建配置 (`build.gradle`)
- [x] 配置Spring Boot应用 (`application.yml`)
- [x] 创建应用启动类 (`FlowPlanApplication.java`)

#### 4. 数据库设计 ✅
- [x] 设计PostgreSQL数据库初始化脚本 (`init.sql`)
- [x] 创建完整的表结构脚本 (`schema.sql`)
- [x] 实现核心实体类和枚举：
  - `BaseEntity` - 基础实体类
  - `SysOrg` - 组织实体
  - `SysUser` - 用户实体  
  - `Project` - 项目实体
  - `UserRole` - 用户角色枚举
  - `ProjectStatus` - 项目状态枚举
  - `Priority` - 优先级枚举

#### 5. 离线/在线模式切换功能 ✅
- [x] 实现网络连接状态监听
- [x] 创建本地数据存储方案 (Drift + Hive)
- [x] 实现数据同步机制
- [x] 提供手动模式切换功能
- [x] 创建UI状态显示组件

### 后续待完成任务

#### 6. 完成其他核心实体类
- [ ] `ExcelPlan` - Excel计划实体
- [ ] `Todo` - 待办任务实体
- [ ] `Note` - 笔记实体
- [ ] `AuditLog` - 审计日志实体
- [ ] 相关枚举类 (`TodoStatus`, `TodoType`, `NoteType`等)

#### 7. 后端服务实现
- [ ] 认证授权模块
  - JWT Token管理
  - Spring Security配置
  - 用户认证API
- [ ] 项目管理API
  - 项目CRUD操作
  - 项目查询和过滤
- [ ] 待办任务API
  - 任务CRUD操作
  - 任务状态流转
- [ ] Excel处理API
  - 文件上传和解析
  - Excel数据提取

#### 8. Flutter客户端实现
- [ ] 完善Clean Architecture结构
  - 数据层 (Repository, DataSource)
  - 领域层 (UseCase, Entity)
  - 表现层 (Provider, Widget)
- [ ] 状态管理实现 (Riverpod)
- [ ] 核心页面UI
  - 登录页面
  - 项目列表页面
  - 项目详情页面
  - 待办任务页面

#### 9. 集成测试与验证
- [ ] 单元测试
- [ ] 集成测试
- [ ] API测试
- [ ] UI自动化测试

## 技术架构详情

### 前端技术栈
- **Flutter 3.22.x** - 跨平台移动应用框架
- **Riverpod** - 状态管理
- **Dio** - HTTP客户端
- **Drift + Hive** - 本地数据存储和缓存方案
- **Go Router** - 路由管理
- **Excel** - Excel文件处理

### 后端技术栈
- **Spring Boot 3.2.x** - 后端服务框架
- **Spring Security + JWT** - 认证授权
- **Spring Data JPA** - 数据持久化
- **PostgreSQL** - 主数据库
- **Redis** - 缓存
- **Apache POI** - Excel处理

### 数据库设计
- 8个核心表：组织、用户、项目、Excel计划、待办、关联、笔记、审计日志
- 支持多组织架构
- 完整的审计追踪
- 高性能索引设计

## 开发环境搭建

### 前置要求
- Flutter SDK >= 3.22.0
- Java 17+
- PostgreSQL 13+
- Redis 6+
- Docker & Docker Compose

### 快速启动

1. **启动数据库服务**
```bash
docker-compose up -d postgres redis
```

2. **初始化数据库**
```bash
psql -h localhost -U flowplan_user -d flowplan -f database/schema.sql
```

3. **启动后端服务**
```bash
cd spring_backend
./gradlew bootRun
```

4. **启动前端应用**
```bash
cd flutter_app
flutter pub get
flutter run
```

## 核心功能模块

### 1. 需求管理
- Excel文件上传与解析
- 需求信息结构化存储
- 需求版本控制和历史追踪

### 2. 待办任务
- 从Excel需求自动生成待办任务
- 任务状态流转管理
- 多维度任务关联

### 3. 协作功能
- 实时协作和通知
- 笔记和文档管理
- 团队沟通记录

### 4. AI智能辅助
- 需求分析和建议
- 任务优先级推荐
- 风险识别和预警

### 5. 数据分析
- 项目进度统计
- 团队效率分析
- 需求完成率报表

### 6. 离线/在线模式切换
- 本地数据存储：使用Drift + Hive混合存储方案，关系型数据用Drift，配置缓存用Hive
- 网络状态监听：自动检测网络连接状态并切换模式
- 数据同步机制：在网络恢复时自动同步本地更改到服务器
- 手动同步：支持手动触发数据同步操作
- 强制模式切换：允许用户强制切换到离线或在线模式

## 代码规范

### Java代码规范
- 使用Lombok减少样板代码
- 遵循Spring Boot最佳实践
- 使用MapStruct进行对象映射
- 完善的异常处理和日志记录

### Flutter代码规范
- 遵循Clean Architecture原则
- 使用Riverpod进行状态管理
- 统一的UI组件设计
- 完善的错误处理机制

### 数据库规范
- 统一的命名约定
- 完整的外键约束
- 合理的索引设计
- 数据库迁移版本控制

## 部署指南

### Docker部署
使用提供的`docker-compose.yml`文件可以快速部署整个应用栈：

```bash
# 构建并启动所有服务
docker-compose up -d

# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f backend
```

### 生产环境配置
- 配置SSL证书
- 设置防火墙规则
- 配置监控和日志收集
- 数据库备份策略

这个实施计划为FlowPlan项目的开发提供了清晰的路线图和技术指导，开发团队可以按照这个计划逐步实现各个功能模块。