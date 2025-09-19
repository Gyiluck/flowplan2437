# FlowPlan 全栈移动应用设计文档

## 1. 项目概述

### 1.1 项目定位
FlowPlan是一个全栈移动应用项目，旨在提供高效的项目管理和协作解决方案。项目采用Flutter作为前端框架，Spring Boot作为后端服务，PostgreSQL作为数据存储，构建跨平台的项目管理应用。

### 1.2 技术架构选型

```mermaid
graph TB
    A[Flutter 客户端] --> B[Spring Boot API服务]
    B --> C[PostgreSQL 数据库]
    A --> D[本地存储]
    B --> E[Redis 缓存]
    
    subgraph "客户端技术栈"
        F[Flutter 3.22+]
        G[Riverpod 状态管理]
        H[Dio HTTP客户端]
        I[Hive 本地存储]
    end
    
    subgraph "服务端技术栈"
        J[Spring Boot 3.x]
        K[Spring Security + JWT]
        L[Spring Data JPA]
        M[Maven 构建工具]
    end
```

### 1.3 目标用户与价值主张

| 用户角色 | 核心需求 | 价值主张 |
|---------|---------|---------|
| 项目管理者 | 项目进度跟踪、团队协作 | 可视化项目管理、实时协作 |
| 开发人员 | 任务管理、代码协作 | 高效任务管理、无缝协作体验 |
| 团队成员 | 待办事项、进度同步 | 便捷的移动端操作体验 |

## 2. 架构设计

### 2.1 整体架构

```mermaid
graph TB
    subgraph "移动客户端"
        A1[Android App]
        A2[iOS App]
        A3[Windows App]
        A4[macOS App]
    end
    
    subgraph "API网关层"
        B1[负载均衡]
        B2[API限流]
        B3[安全认证]
    end
    
    subgraph "业务服务层"
        C1[认证服务]
        C2[项目管理服务]
        C3[用户管理服务]
        C4[待办事项服务]
    end
    
    subgraph "数据存储层"
        D1[PostgreSQL主库]
        D2[Redis缓存]
    end
    
    A1 --> B1
    A2 --> B1
    A3 --> B1
    A4 --> B1
    
    B1 --> C1
    B1 --> C2
    B1 --> C3
    B1 --> C4
    
    C1 --> D1
    C2 --> D1
    C3 --> D1
    C4 --> D1
    
    C1 --> D2
    C2 --> D2
```

### 2.2 Flutter客户端架构 (Clean Architecture)

```
lib/
├── core/                    # 核心模块
│   ├── config/             # 配置管理
│   │   └── theme.dart      # 主题配置
│   ├── router/             # 路由管理
│   │   └── app_router.dart # 应用路由
│   └── app.dart            # 应用入口
├── data/                   # 数据层
│   ├── datasources/        # 数据源
│   │   ├── local/          # 本地数据源
│   │   └── remote/         # 远程数据源
│   ├── models/             # 数据模型
│   └── repositories/       # 仓储实现
├── domain/                 # 领域层
│   ├── entities/           # 实体类
│   ├── repositories/       # 仓储接口
│   └── usecases/           # 用例
└── presentation/           # 表现层
    ├── pages/              # 页面
    ├── providers/          # 状态管理
    └── widgets/            # 组件
```

### 2.3 Spring Boot服务端架构

```
src/main/java/com/flowplan/
├── auth/                   # 认证授权模块
│   ├── controller/         # 控制器层
│   ├── dto/               # 数据传输对象
│   ├── filter/            # 过滤器
│   ├── repository/        # 数据访问层
│   ├── service/           # 业务逻辑层
│   └── util/              # 工具类
├── common/                # 公共模块
│   ├── config/           # 配置类
│   └── dto/              # 通用DTO
├── entity/                # 实体类
│   ├── enums/            # 枚举类
│   └── *.java            # 实体定义
├── project/               # 项目管理模块
│   ├── controller/
│   ├── dto/
│   ├── repository/
│   └── service/
└── FlowPlanApplication.java # 应用启动类
```

## 3. 数据模型设计

### 3.1 核心实体关系

```mermaid
erDiagram
    SysUser ||--o{ Project : creates
    SysUser }o--|| SysOrg : belongs_to
    Project ||--o{ Todo : contains
    SysUser ||--o{ Todo : assigned_to
    
    SysUser {
        long id PK
        string username
        string email
        string password_hash
        string role
        long org_id FK
        datetime create_time
        datetime update_time
    }
    
    SysOrg {
        long id PK
        string org_name
        string org_code
        long parent_id
        datetime create_time
    }
    
    Project {
        long id PK
        string project_name
        string description
        string status
        long creator_id FK
        datetime deadline
        datetime create_time
        datetime update_time
    }
    
    Todo {
        long id PK
        long project_id FK
        string title
        string description
        string status
        string priority
        long assignee_id FK
        datetime due_date
        datetime create_time
        datetime update_time
    }
```

### 3.2 数据库表设计

#### 3.2.1 用户与组织表

| 字段名 | 类型 | 约束 | 描述 |
|--------|------|------|------|
| id | BIGSERIAL | PRIMARY KEY | 用户ID |
| username | VARCHAR(50) | UNIQUE NOT NULL | 用户名 |
| email | VARCHAR(100) | UNIQUE NOT NULL | 邮箱 |
| password_hash | VARCHAR(255) | NOT NULL | 密码哈希 |
| role | VARCHAR(20) | NOT NULL | 角色：ADMIN/USER |
| org_id | BIGINT | NOT NULL | 所属组织ID |
| is_active | BOOLEAN | DEFAULT TRUE | 是否激活 |
| create_time | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 更新时间 |

#### 3.2.2 项目表

| 字段名 | 类型 | 约束 | 描述 |
|--------|------|------|------|
| id | BIGSERIAL | PRIMARY KEY | 项目ID |
| project_name | VARCHAR(200) | NOT NULL | 项目名称 |
| description | TEXT | | 项目描述 |
| status | VARCHAR(20) | NOT NULL | 状态：PLANNING/ACTIVE/COMPLETED |
| priority | VARCHAR(10) | DEFAULT 'MEDIUM' | 优先级：HIGH/MEDIUM/LOW |
| creator_id | BIGINT | NOT NULL | 创建人ID |
| deadline | TIMESTAMP | | 截止时间 |
| create_time | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 更新时间 |

#### 3.2.3 待办事项表

| 字段名 | 类型 | 约束 | 描述 |
|--------|------|------|------|
| id | BIGSERIAL | PRIMARY KEY | 待办ID |
| project_id | BIGINT | NOT NULL | 关联项目ID |
| title | VARCHAR(200) | NOT NULL | 待办标题 |
| description | TEXT | | 待办描述 |
| status | VARCHAR(20) | NOT NULL | 状态：TODO/IN_PROGRESS/DONE |
| priority | VARCHAR(10) | DEFAULT 'MEDIUM' | 优先级 |
| assignee_id | BIGINT | | 负责人ID |
| due_date | TIMESTAMP | | 到期时间 |
| create_time | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | 更新时间 |

## 4. API接口设计

### 4.1 认证授权接口

#### 4.1.1 用户登录

```
POST /api/auth/login

Request Body:
{
  "username": "string",
  "password": "string"
}

Response:
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "username": "john_doe",
      "email": "john@example.com",
      "role": "USER"
    }
  }
}
```

#### 4.1.2 用户注册

```
POST /api/auth/register

Request Body:
{
  "username": "string",
  "email": "string",
  "password": "string"
}

Response:
{
  "code": 200,
  "message": "注册成功",
  "data": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com"
  }
}
```

### 4.2 项目管理接口

#### 4.2.1 项目列表查询

```
GET /api/projects?page=0&size=10&status=ACTIVE

Response:
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "content": [
      {
        "id": 1,
        "projectName": "FlowPlan开发",
        "description": "项目管理应用开发",
        "status": "ACTIVE",
        "priority": "HIGH",
        "creatorName": "张三",
        "deadline": "2024-03-15T18:00:00",
        "createTime": "2024-02-01T10:30:00"
      }
    ],
    "totalElements": 25,
    "totalPages": 3,
    "number": 0,
    "size": 10
  }
}
```

#### 4.2.2 创建项目

```
POST /api/projects

Request Body:
{
  "projectName": "新项目",
  "description": "项目描述",
  "priority": "HIGH",
  "deadline": "2024-03-15T18:00:00"
}

Response:
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "projectName": "新项目",
    "status": "PLANNING",
    "createTime": "2024-02-20T14:30:00"
  }
}
```

### 4.3 待办事项接口

#### 4.3.1 待办列表查询

```
GET /api/todos?projectId=1&status=TODO&page=0&size=20

Response:
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "content": [
      {
        "id": 1,
        "title": "设计数据库模型",
        "description": "设计用户、项目、待办事项表结构",
        "status": "TODO",
        "priority": "HIGH",
        "projectName": "FlowPlan开发",
        "assigneeName": "李四",
        "dueDate": "2024-02-25T18:00:00",
        "createTime": "2024-02-20T09:00:00"
      }
    ],
    "totalElements": 15,
    "totalPages": 1,
    "number": 0,
    "size": 20
  }
}
```

#### 4.3.2 创建待办事项

```
POST /api/todos

Request Body:
{
  "projectId": 1,
  "title": "实现用户认证",
  "description": "实现JWT认证功能",
  "priority": "HIGH",
  "assigneeId": 2,
  "dueDate": "2024-02-28T18:00:00"
}

Response:
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "title": "实现用户认证",
    "status": "TODO",
    "createTime": "2024-02-20T15:00:00"
  }
}
```

## 5. 业务流程设计

### 5.1 用户认证流程

```mermaid
sequenceDiagram
    participant U as 用户
    participant F as Flutter应用
    participant S as Spring Boot服务
    participant D as 数据库
    
    U->>F: 输入用户名密码
    F->>S: POST /api/auth/login
    S->>D: 验证用户凭证
    D-->>S: 返回用户信息
    S->>S: 生成JWT Token
    S-->>F: 返回Token和用户信息
    F->>F: 保存Token到本地存储
    F-->>U: 跳转到主页面
```

### 5.2 项目管理流程

```mermaid
flowchart TD
    A[创建项目] --> B[设置项目信息]
    B --> C[添加团队成员]
    C --> D[创建待办事项]
    D --> E[分配任务]
    E --> F[跟踪进度]
    F --> G[完成项目]
    
    subgraph "项目状态流转"
        H[PLANNING] --> I[ACTIVE]
        I --> J[COMPLETED]
        I --> K[CANCELLED]
    end
```

### 5.3 待办事项管理流程

```mermaid
stateDiagram-v2
    [*] --> TODO
    TODO --> IN_PROGRESS : 开始执行
    IN_PROGRESS --> DONE : 完成任务
    IN_PROGRESS --> TODO : 暂停任务
    DONE --> [*]
    
    note right of TODO : 新建待办事项
    note right of IN_PROGRESS : 正在执行中
    note right of DONE : 已完成
```

## 6. Flutter客户端设计

### 6.1 状态管理架构 (Riverpod)

```mermaid
graph TB
    A[Riverpod Provider] --> B[State Management]
    
    subgraph "认证状态"
        C[AuthProvider]
        D[UserProvider]
    end
    
    subgraph "业务状态"
        E[ProjectListProvider]
        F[TodoListProvider]
        G[ProjectDetailProvider]
    end
    
    subgraph "UI状态"
        H[LoadingProvider]
        I[ErrorProvider]
    end
    
    A --> C
    A --> D
    A --> E
    A --> F
    A --> G
    A --> H
    A --> I
```

### 6.2 页面导航结构

```mermaid
graph TB
    A[启动页] --> B{是否已登录}
    B -->|是| C[主页]
    B -->|否| D[登录页]
    D --> C
    
    C --> E[项目列表页]
    C --> F[我的待办页]
    C --> G[个人中心页]
    
    E --> H[项目详情页]
    H --> I[待办详情页]
    F --> I
    
    G --> J[设置页]
    G --> K[关于页]
```

### 6.3 核心页面设计

#### 6.3.1 项目列表页面组件

| 组件 | 功能 | 技术实现 |
|------|------|----------|
| 搜索栏 | 项目名称搜索 | TextField + 防抖搜索 |
| 筛选器 | 状态/优先级筛选 | FilterChip |
| 项目卡片 | 项目信息展示 | Card + Hero动画 |
| 下拉刷新 | 刷新项目列表 | RefreshIndicator |
| 分页加载 | 无限滚动加载 | ListView.builder |

#### 6.3.2 待办详情页面组件

| 组件 | 功能 | 技术实现 |
|------|------|----------|
| 待办信息 | 标题/描述/状态展示 | Column + Text |
| 状态切换 | 待办状态更新 | SegmentedButton |
| 优先级标签 | 优先级显示 | Chip |
| 截止时间 | 到期时间显示 | DatePicker |
| 操作按钮 | 编辑/删除操作 | FloatingActionButton |

### 6.4 本地存储策略

#### 6.4.1 Hive存储设计

```mermaid
graph TB
    A[Hive本地存储] --> B[用户信息存储]
    A --> C[应用配置存储]
    A --> D[缓存数据存储]
    
    B --> E[用户Token]
    B --> F[用户资料]
    
    C --> G[主题设置]
    C --> H[语言设置]
    
    D --> I[项目列表缓存]
    D --> J[待办列表缓存]
```

#### 6.4.2 数据同步机制

```mermaid
sequenceDiagram
    participant App as Flutter应用
    participant Local as 本地存储
    participant API as 后端API
    
    App->>Local: 查询本地数据
    Local-->>App: 返回缓存数据
    App->>API: 检查数据更新
    API-->>App: 返回最新数据
    App->>Local: 更新本地缓存
    App->>App: 刷新UI界面
```

## 7. 安全设计

### 7.1 认证授权机制

#### 7.1.1 JWT Token设计

```json
{
  "header": {
    "alg": "HS256",
    "typ": "JWT"
  },
  "payload": {
    "sub": "1",
    "username": "john_doe",
    "role": "USER",
    "iat": 1708512000,
    "exp": 1708598400
  }
}
```

#### 7.1.2 权限控制策略

| 角色 | 权限范围 | 操作权限 |
|------|---------|----------|
| ADMIN | 全局管理 | 用户管理、系统配置 |
| USER | 个人项目 | 项目CRUD、待办管理 |

### 7.2 数据安全措施

#### 7.2.1 数据传输安全
- HTTPS加密传输
- API请求签名验证
- 敏感数据脱敏处理

#### 7.2.2 数据存储安全
- 密码BCrypt加密存储
- Token本地加密存储
- 数据库连接加密

## 8. 测试策略

### 8.1 Flutter客户端测试

#### 8.1.1 单元测试
- Provider状态管理测试
- API服务调用测试
- 工具类功能测试

#### 8.1.2 集成测试
- 页面导航流程测试
- 数据同步功能测试
- 用户交互场景测试

### 8.2 Spring Boot服务端测试

#### 8.2.1 单元测试
- Service业务逻辑测试
- Repository数据访问测试
- Util工具类测试

#### 8.2.2 集成测试
- Controller接口测试
- 数据库操作测试
- 安全认证测试
