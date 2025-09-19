# FlowPlan 需求全生命周期智能管理平台设计文档

## 1. 项目概述

### 1.1 项目定位
FlowPlan 是面向需求从收集到交付的全生命周期智能管理平台，以「Excel 需求承载 + 待办任务驱动 + 多维度关联 + AI 智能辅助」为核心，解决需求信息分散、流程节点不透明、协作低效、知识难复用、异常定位慢五大痛点，最终实现需求全流程可追踪、协作高效化、知识显性化、决策智能化。

### 1.2 目标用户与价值主张

| 用户角色 | 核心场景 | 价值主张 |
|---------|---------|---------|
| 需求方（产品/业务） | Excel需求提交、进度跟踪、UAT验收 | 需求透明化、流程可视化 |
| 开发人员 | 开发待办接收、文档关联、进度同步 | 任务聚焦、协作高效 |
| 测试人员 | 测试任务创建、结果记录、问题跟踪 | 测试流程标准化 |
| DBA | 底表设计审核、权限管理、数据同步 | 数据安全合规 |
| 团队管理者 | 项目监控、效率统计、资源均衡 | 决策数据化 |

### 1.3 技术架构选型

```mermaid
graph TB
    A[Flutter 客户端] --> B[Spring Boot 服务端]
    B --> C[PostgreSQL 数据库]
    B --> D[AI 服务集成]
    A --> E[SQLite 本地存储]
    B --> F[第三方集成]
    
    subgraph "客户端技术栈"
        A1[Flutter 3.22.x]
        A2[Riverpod 状态管理]
        A3[Dio 网络框架]
        A4[Hive/Drift 存储]
    end
    
    subgraph "服务端技术栈"
        B1[Spring Boot 3.2.x]
        B2[Spring Security + JWT]
        B3[Spring Data JPA]
        B4[OpenFeign AI集成]
    end
```

## 2. 架构设计

### 2.1 整体架构

```mermaid
graph TB
    subgraph "客户端层"
        A1[Android App]
        A2[iOS App] 
        A3[Windows App]
        A4[macOS App]
    end
    
    subgraph "网关层"
        B1[API Gateway]
        B2[负载均衡]
        B3[限流熔断]
    end
    
    subgraph "服务层"
        C1[认证服务]
        C2[需求管理服务]
        C3[协作服务]
        C4[AI辅助服务]
        C5[通知服务]
    end
    
    subgraph "数据层"
        D1[PostgreSQL]
        D2[Redis缓存]
        D3[文件存储]
    end
    
    subgraph "外部集成"
        E1[通义千问 API]
        E2[邮件服务]
        E3[数据中心平台]
    end
    
    A1 --> B1
    A2 --> B1
    A3 --> B1
    A4 --> B1
    
    B1 --> C1
    B1 --> C2
    B1 --> C3
    B1 --> C4
    B1 --> C5
    
    C1 --> D1
    C2 --> D1
    C3 --> D1
    C4 --> D1
    C5 --> D2
    
    C4 --> E1
    C5 --> E2
    C2 --> E3
```

### 2.2 模块架构

#### 2.2.1 客户端架构 (Clean Architecture)

```
lib/
├── core/                    # 核心模块
│   ├── config/             # 配置管理
│   ├── constants/          # 常量定义
│   ├── utils/              # 工具类
│   └── theme/              # 主题配置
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
    ├── widgets/            # 组件
    └── providers/          # 状态管理
```

#### 2.2.2 服务端架构 (分层架构)

```
src/main/java/com/flowplan/
├── common/                 # 公共模块
│   ├── config/            # 配置类
│   ├── exception/         # 异常处理
│   └── utils/             # 工具类
├── auth/                  # 认证授权模块
│   ├── controller/        # 控制器
│   ├── service/           # 服务层
│   └── entity/            # 实体类
├── project/               # 项目管理模块
│   ├── controller/
│   ├── service/
│   └── entity/
├── excel/                 # Excel处理模块
│   ├── controller/
│   ├── service/
│   └── entity/
├── collaboration/         # 协作模块
│   ├── controller/
│   ├── service/
│   └── entity/
└── ai/                    # AI辅助模块
    ├── controller/
    ├── service/
    └── client/            # 外部API客户端
```

## 3. 数据模型设计

### 3.1 核心实体关系

```mermaid
erDiagram
    SysUser ||--o{ Project : creates
    SysUser }o--|| SysOrg : belongs_to
    Project ||--o{ ExcelPlan : contains
    Project ||--o{ Todo : contains
    ExcelPlan ||--o{ ExcelTodoRel : relates
    Todo ||--o{ ExcelTodoRel : relates
    Project ||--o{ Note : contains
    SysUser ||--o{ AuditLog : operates
    Todo }o--|| SysUser : assigned_to
    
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
    
    ExcelPlan {
        long id PK
        long project_id FK
        string file_name
        string file_path
        jsonb sheet_names
        string demander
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
    
    ExcelTodoRel {
        long id PK
        long excel_id FK
        long todo_id FK
        string relation_type
        datetime create_time
    }
```

### 3.2 数据库表设计

#### 3.2.1 用户与组织表

```sql
-- 组织表
CREATE TABLE sys_org (
    id BIGSERIAL PRIMARY KEY,
    org_name VARCHAR(100) NOT NULL COMMENT '组织名称',
    org_code VARCHAR(50) UNIQUE NOT NULL COMMENT '组织编码',
    parent_id BIGINT COMMENT '父组织ID',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES sys_org(id)
);

-- 用户表
CREATE TABLE sys_user (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名',
    email VARCHAR(100) UNIQUE NOT NULL COMMENT '邮箱',
    password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
    role VARCHAR(20) NOT NULL DEFAULT 'DEVELOPER' COMMENT '角色：ADMIN/DEVELOPER/DEMANDER/TESTER/DBA',
    org_id BIGINT NOT NULL COMMENT '所属组织',
    avatar_url VARCHAR(255) COMMENT '头像URL',
    is_active BOOLEAN DEFAULT TRUE COMMENT '是否激活',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (org_id) REFERENCES sys_org(id)
);

-- 索引
CREATE INDEX idx_user_org_id ON sys_user(org_id);
CREATE INDEX idx_user_role ON sys_user(role);
```

#### 3.2.2 项目与需求表

```sql
-- 项目表
CREATE TABLE project (
    id BIGSERIAL PRIMARY KEY,
    project_name VARCHAR(200) NOT NULL COMMENT '项目名称',
    description TEXT COMMENT '项目描述',
    status VARCHAR(20) NOT NULL DEFAULT 'PLANNING' COMMENT '状态：PLANNING/IN_PROGRESS/TESTING/COMPLETED/CANCELLED',
    priority VARCHAR(10) DEFAULT 'MEDIUM' COMMENT '优先级：HIGH/MEDIUM/LOW',
    creator_id BIGINT NOT NULL COMMENT '创建人ID',
    deadline TIMESTAMP COMMENT '截止时间',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (creator_id) REFERENCES sys_user(id)
);

-- Excel计划表
CREATE TABLE excel_plan (
    id BIGSERIAL PRIMARY KEY,
    project_id BIGINT NOT NULL COMMENT '关联项目ID',
    file_name VARCHAR(255) NOT NULL COMMENT 'Excel文件名',
    file_path VARCHAR(500) NOT NULL COMMENT '文件路径',
    file_size BIGINT COMMENT '文件大小(字节)',
    sheet_names JSONB COMMENT 'Sheet页名称列表',
    demander VARCHAR(100) COMMENT '需求提供方',
    upload_user_id BIGINT NOT NULL COMMENT '上传用户ID',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id),
    FOREIGN KEY (upload_user_id) REFERENCES sys_user(id)
);

-- 索引
CREATE INDEX idx_project_creator_id ON project(creator_id);
CREATE INDEX idx_project_status ON project(status);
CREATE INDEX idx_excel_plan_project_id ON excel_plan(project_id);
```

#### 3.2.3 待办与协作表

```sql
-- 待办表
CREATE TABLE todo (
    id BIGSERIAL PRIMARY KEY,
    project_id BIGINT NOT NULL COMMENT '关联项目ID',
    title VARCHAR(200) NOT NULL COMMENT '待办标题',
    description TEXT COMMENT '待办描述',
    status VARCHAR(20) NOT NULL DEFAULT 'TODO' COMMENT '状态：TODO/IN_PROGRESS/DONE/BLOCKED',
    priority VARCHAR(10) DEFAULT 'MEDIUM' COMMENT '优先级：HIGH/MEDIUM/LOW',
    todo_type VARCHAR(30) NOT NULL COMMENT '类型：COMMUNICATION/SCHEDULE/DOCUMENT/DATA_SOURCE/DEVELOP/TEST/UAT/RELEASE',
    assignee_id BIGINT COMMENT '负责人ID',
    reporter_id BIGINT NOT NULL COMMENT '报告人ID',
    due_date TIMESTAMP COMMENT '到期时间',
    estimated_hours DECIMAL(5,2) COMMENT '预估工时',
    actual_hours DECIMAL(5,2) COMMENT '实际工时',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id),
    FOREIGN KEY (assignee_id) REFERENCES sys_user(id),
    FOREIGN KEY (reporter_id) REFERENCES sys_user(id)
);

-- Excel-待办关联表
CREATE TABLE excel_todo_rel (
    id BIGSERIAL PRIMARY KEY,
    excel_id BIGINT NOT NULL COMMENT 'Excel计划ID',
    todo_id BIGINT NOT NULL COMMENT '待办ID',
    relation_type VARCHAR(20) DEFAULT 'DERIVED' COMMENT '关联类型：DERIVED/REFERENCED',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (excel_id) REFERENCES excel_plan(id),
    FOREIGN KEY (todo_id) REFERENCES todo(id)
);

-- 笔记表
CREATE TABLE note (
    id BIGSERIAL PRIMARY KEY,
    project_id BIGINT NOT NULL COMMENT '关联项目ID',
    todo_id BIGINT COMMENT '关联待办ID',
    title VARCHAR(200) NOT NULL COMMENT '笔记标题',
    content TEXT NOT NULL COMMENT '笔记内容',
    note_type VARCHAR(20) DEFAULT 'GENERAL' COMMENT '类型：GENERAL/MEETING/SOLUTION/ISSUE',
    tags VARCHAR(500) COMMENT '标签，逗号分隔',
    author_id BIGINT NOT NULL COMMENT '作者ID',
    is_public BOOLEAN DEFAULT FALSE COMMENT '是否公开',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id),
    FOREIGN KEY (todo_id) REFERENCES todo(id),
    FOREIGN KEY (author_id) REFERENCES sys_user(id)
);

-- 索引
CREATE INDEX idx_todo_project_status ON todo(project_id, status);
CREATE INDEX idx_todo_assignee_id ON todo(assignee_id);
CREATE INDEX idx_todo_type ON todo(todo_type);
CREATE INDEX idx_note_project_id ON note(project_id);
CREATE INDEX idx_note_tags ON note USING gin((string_to_array(tags, ',')));
```

#### 3.2.4 审计与日志表

```sql
-- 审计日志表
CREATE TABLE audit_log (
    id BIGSERIAL PRIMARY KEY,
    operator_id BIGINT NOT NULL COMMENT '操作人ID',
    operation_type VARCHAR(30) NOT NULL COMMENT '操作类型：CREATE/UPDATE/DELETE/LOGIN/LOGOUT',
    resource_type VARCHAR(30) NOT NULL COMMENT '资源类型：PROJECT/TODO/USER/EXCEL_PLAN',
    resource_id BIGINT COMMENT '资源ID',
    old_value JSONB COMMENT '变更前值',
    new_value JSONB COMMENT '变更后值',
    ip_address INET COMMENT 'IP地址',
    user_agent TEXT COMMENT '用户代理',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (operator_id) REFERENCES sys_user(id)
);

-- 索引
CREATE INDEX idx_audit_log_operator_id ON audit_log(operator_id);
CREATE INDEX idx_audit_log_resource ON audit_log(resource_type, resource_id);
CREATE INDEX idx_audit_log_create_time ON audit_log(create_time);
```

## 4. API接口设计

### 4.1 认证授权接口

```mermaid
sequenceDiagram
    participant C as 客户端
    participant A as 认证服务
    participant D as 数据库
    
    C->>A: POST /api/auth/login
    A->>D: 验证用户名密码
    D-->>A: 返回用户信息
    A->>A: 生成JWT Token
    A-->>C: 返回Token和用户信息
    
    C->>A: POST /api/auth/refresh
    A->>A: 验证Token有效性
    A->>A: 生成新Token
    A-->>C: 返回新Token
```

#### 4.1.1 登录接口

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
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expiresIn": 86400,
    "user": {
      "id": 1,
      "username": "john_doe",
      "email": "john@example.com",
      "role": "DEVELOPER",
      "orgName": "技术部"
    }
  }
}
```

#### 4.1.2 Token刷新接口

```
POST /api/auth/refresh

Headers:
Authorization: Bearer {refreshToken}

Response:
{
  "code": 200,
  "message": "Token刷新成功",
  "data": {
    "token": "new_jwt_token",
    "expiresIn": 86400
  }
}
```

### 4.2 项目管理接口

#### 4.2.1 项目列表查询

```
GET /api/projects?page=1&size=10&status=IN_PROGRESS&keyword=流程优化

Response:
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "content": [
      {
        "id": 1,
        "projectName": "需求管理流程优化",
        "description": "优化现有需求管理流程，提升协作效率",
        "status": "IN_PROGRESS",
        "priority": "HIGH",
        "creatorName": "张三",
        "deadline": "2024-03-15T18:00:00",
        "createTime": "2024-02-01T10:30:00",
        "todoStats": {
          "total": 15,
          "completed": 8,
          "inProgress": 5,
          "todo": 2
        }
      }
    ],
    "totalElements": 25,
    "totalPages": 3,
    "currentPage": 1
  }
}
```

## 5. 业务流程设计

### 5.1 需求全生命周期流程

```mermaid
flowchart TD
    A[需求收集] --> B[Excel上传]
    B --> C[需求信息提取]
    C --> D[自动任务拆解]
    D --> E[流程节点分配]
    E --> F[协作推进]
    F --> G[进度跟踪]
    G --> H[质量验收]
    H --> I[知识沉淀]
    I --> J[复盘优化]
    
    subgraph "需求收集阶段"
        A1[需求方填写Excel模板]
        A2[上传到平台]
        A3[AI智能解析需求信息]
    end
    
    subgraph "任务拆解阶段"
        D1[标准8步流程]
        D2[沟通确认]
        D3[排期安排]
        D4[文档编写]
        D5[数据源核查]
        D6[开发实现]
        D7[测试验证]
        D8[UAT验收]
        D9[发布上线]
    end
    
    subgraph "协作推进阶段"
        F1[待办自动触发]
        F2[角色专属工作台]
        F3[进度实时同步]
        F4[异常及时预警]
    end
    
    A --> A1
    A1 --> A2
    A2 --> A3
    
    D --> D1
    D1 --> D2
    D2 --> D3
    D3 --> D4
    D4 --> D5
    D5 --> D6
    D6 --> D7
    D7 --> D8
    D8 --> D9
    
    F --> F1
    F1 --> F2
    F2 --> F3
    F3 --> F4
```

### 5.2 待办驱动的协作流程

```mermaid
sequenceDiagram
    participant D as 需求方
    participant PM as 项目经理
    participant DEV as 开发人员
    participant TEST as 测试人员
    participant AI as AI服务
    
    D->>PM: 上传Excel需求文档
    PM->>AI: 解析需求信息
    AI-->>PM: 返回结构化需求
    PM->>PM: 创建项目和标准流程
    
    loop 8步标准流程
        PM->>DEV: 分配开发待办
        DEV->>DEV: 更新待办状态
        DEV->>AI: 请求文档生成
        AI-->>DEV: 生成FS文档初稿
        DEV->>TEST: 提交测试待办
        TEST->>TEST: 执行测试用例
        alt 测试通过
            TEST->>PM: 完成测试待办
        else 测试失败
            TEST->>DEV: 创建Bug待办
            DEV->>TEST: 修复后重新提测
        end
    end
    
    PM->>D: 通知UAT验收
    D->>PM: 确认验收结果
```

## 6. 客户端设计

### 6.1 状态管理架构

```mermaid
graph TB
    A[Riverpod Provider] --> B[State Management]
    B --> C[UI Components]
    
    subgraph "全局状态"
        D[UserProvider]
        E[AuthProvider] 
        F[AppConfigProvider]
    end
    
    subgraph "业务状态"
        G[ProjectListProvider]
        H[TodoListProvider]
        I[ExcelPlanProvider]
    end
    
    subgraph "UI状态"
        J[LoadingProvider]
        K[ErrorProvider]
        L[NavigationProvider]
    end
    
    A --> D
    A --> E
    A --> F
    A --> G
    A --> H
    A --> I
    A --> J
    A --> K
    A --> L
```

### 6.2 页面导航结构

```mermaid
graph TB
    A[启动页] --> B{登录状态检查}
    B -->|已登录| C[主页]
    B -->|未登录| D[登录页]
    D --> C
    
    C --> E[项目列表]
    C --> F[我的待办]
    C --> G[协作工作台]
    C --> H[个人中心]
    
    E --> I[项目详情]
    I --> J[需求图谱]
    I --> K[Excel预览]
    I --> L[项目设置]
    
    F --> M[待办详情]
    M --> N[待办编辑]
    M --> O[相关文档]
    
    G --> P[团队协作]
    G --> Q[知识库]
    G --> R[AI助手]
```

### 6.3 核心页面设计

#### 6.3.1 项目列表页面

| 组件 | 功能描述 | 技术实现 |
|------|---------|----------|
| 搜索栏 | 项目名称/状态筛选 | TextField + FilterChip |
| 项目卡片 | 显示项目基本信息和进度 | Card + LinearProgressIndicator |
| 上拉刷新 | 获取最新项目数据 | RefreshIndicator |
| 无限滚动 | 分页加载项目列表 | ListView.builder + pagination |
| 浮动按钮 | 创建新项目 | FloatingActionButton |

#### 6.3.2 待办详情页面

| 组件 | 功能描述 | 技术实现 |
|------|---------|----------|
| 待办信息 | 标题/描述/状态/优先级显示 | Column + Text widgets |
| 状态操作 | 待办状态流转按钮 | Row + ElevatedButton |
| 附件预览 | Excel/文档快速预览 | WebView + 本地查看器 |
| 评论区域 | 协作讨论记录 | ListView + TextField |
| 关联图谱 | 待办依赖关系可视化 | flutter_echarts |

## 7. 安全设计

 认证授权机制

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
    "role": "DEVELOPER",
    "org_id": "10",
    "iat": 1708512000,
    "exp": 1708598400,
    "jti": "uuid-token-id"
  }
}
```

#### 7.1.2 权限控制矩阵

| 资源/操作 | ADMIN | DEVELOPER | DEMANDER | TESTER | DBA |
|-----------|-------|-----------|----------|---------|-----|
| 创建项目 | ✓ | ✓ | ✓ | ✗ | ✗ |
| 删除项目 | ✓ | 项目创建者 | 项目创建者 | ✗ | ✗ |
| 查看项目 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 分配待办 | ✓ | ✓ | ✗ | ✗ | ✗ |
| 更新待办状态 | ✓ | 待办负责人 | ✗ | 待办负责人 | 待办负责人 |
| 查看审计日志 | ✓ | ✗ | ✗ | ✗ | ✗ |
| 用户管理 | ✓ | ✗ | ✗ | ✗ | ✗ |
| 数据源审核 | ✓ | ✗ | ✗ | ✗ | ✓ |

### 7.2 数据安全保护

#### 7.2.1 敏感数据处理

```mermaid
flowchart TD
    A[敏感数据] --> B{数据类型}
    
    B -->|密码| C[BCrypt加密存储]
    B -->|Token| D[AES加密本地存储]
    B -->|数据源地址| E[脱敏显示]
    B -->|个人信息| F[权限控制访问]
    
    C --> G[数据库存储]
    D --> H[本地SecureStorage]
    E --> I[前端展示]
    F --> J[API接口返回]
```

#### 7.2.2 API安全策略

| 安全措施 | 实现方式 | 配置示例 |
|----------|----------|----------|
| 请求限流 | Redis + 令牌桶算法 | 100 req/min per user |
| 参数校验 | Bean Validation + 自定义校验器 | @Valid + @NotNull |
| SQL注入防护 | JPA参数化查询 | Parameterized queries |
| XSS防护 | 输入过滤 + CSP | Content-Security-Policy header |
| CSRF防护 | JWT + SameSite Cookie | stateless authentication |

## 8. 开发环境配置

### 8.1 本地数据库配置

#### 8.1.1 PostgreSQL配置

**本地安装信息**：
- 安装路径：`F:\Program Files\PostgreSQL`
- 数据库密码：`123456`
- 默认端口：`5432`

**开发环境配置**：

```yaml
# backend/src/main/resources/application-dev.yml
spring:
  datasource:
    driver-class-name: org.postgresql.Driver
    url: jdbc:postgresql://localhost:5432/flowplan_dev
    username: postgres
    password: 123456
    hikari:
      maximum-pool-size: 10
      minimum-idle: 2
      connection-timeout: 20000
      idle-timeout: 300000
      max-lifetime: 1200000
  
  jpa:
    hibernate:
      ddl-auto: update
    properties:
      hibernate:
        dialect: org.hibernate.dialect.PostgreSQLDialect
        format_sql: true
        show_sql: true
    show-sql: true

  liquibase:
    change-log: classpath:db/changelog/db.changelog-master.xml
    enabled: true
```

**数据库初始化脚本**：

```sql
-- 创建开发数据库
CREATE DATABASE flowplan_dev
    WITH 
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'Chinese (Simplified)_China.936'
    LC_CTYPE = 'Chinese (Simplified)_China.936'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1;

-- 创建测试数据库
CREATE DATABASE flowplan_test
    WITH 
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'Chinese (Simplified)_China.936'
    LC_CTYPE = 'Chinese (Simplified)_China.936'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE flowplan_dev IS 'FlowPlan开发环境数据库';
COMMENT ON DATABASE flowplan_test IS 'FlowPlan测试环境数据库';
```

#### 8.1.2 SQLite配置

**本地安装信息**：
- 安装路径：`F:\Program Files\sqlite`
- 用于Flutter客户端本地存储

**Flutter客户端配置**：

```yaml
# frontend/mobile/pubspec.yaml
dependencies:
  sqflite: ^2.3.0
  path: ^1.8.3
  drift: ^2.14.1
  drift_dev: ^2.14.1
  sqlite3_flutter_libs: ^0.5.15
  
dev_dependencies:
  drift_dev: ^2.14.1
  build_runner: ^2.4.7
```

**SQLite数据库路径配置**：

```dart
// lib/core/database/database_config.dart
class DatabaseConfig {
  static const String DATABASE_NAME = 'flowplan.db';
  static const int DATABASE_VERSION = 1;
  
  // 本地SQLite数据库路径配置
  static Future<String> getDatabasePath() async {
    if (Platform.isWindows) {
      // Windows环境使用本地安装的SQLite
      final String documentsPath = (await getApplicationDocumentsDirectory()).path;
      return join(documentsPath, 'FlowPlan', DATABASE_NAME);
    } else {
      // 其他平台使用默认路径
      final String databasesPath = await getDatabasesPath();
      return join(databasesPath, DATABASE_NAME);
    }
  }
  
  // SQLite工具路径配置（开发环境）
  static String getSqliteToolPath() {
    if (Platform.isWindows) {
      return 'F:\\Program Files\\sqlite\\sqlite3.exe';
    }
    return 'sqlite3'; // Unix系统
  }
}
```

### 8.2 开发环境启动脚本

#### 8.2.1 数据库启动脚本

```batch
@echo off
REM scripts/start-database.bat
echo 启动FlowPlan开发环境数据库...

REM 检查PostgreSQL服务状态
sc query postgresql-x64-15 | find "RUNNING" >nul
if %errorlevel%==0 (
    echo PostgreSQL服务已运行
) else (
    echo 启动PostgreSQL服务...
    net start postgresql-x64-15
    if %errorlevel%==0 (
        echo PostgreSQL服务启动成功
    ) else (
        echo PostgreSQL服务启动失败，请检查服务配置
        pause
        exit /b 1
    )
)

REM 等待服务完全启动
timeout /t 3 /nobreak >nul

REM 测试数据库连接
echo 测试数据库连接...
"F:\Program Files\PostgreSQL\bin\psql.exe" -h localhost -p 5432 -U postgres -d postgres -c "SELECT version();" -W

if %errorlevel%==0 (
    echo 数据库连接测试成功
) else (
    echo 数据库连接失败，请检查配置
)

echo 数据库环境准备完成
pause
```

#### 8.2.2 开发环境初始化脚本

```batch
@echo off
REM scripts/init-dev-env.bat
echo 初始化FlowPlan开发环境...

REM 1. 创建项目数据库
echo 创建开发数据库...
"F:\Program Files\PostgreSQL\bin\createdb.exe" -h localhost -p 5432 -U postgres flowplan_dev
"F:\Program Files\PostgreSQL\bin\createdb.exe" -h localhost -p 5432 -U postgres flowplan_test

REM 2. 运行数据库迁移
echo 执行数据库迁移...
cd backend
mvn liquibase:update -Dspring.profiles.active=dev
cd ..

REM 3. 创建Flutter本地数据库目录
echo 创建Flutter本地存储目录...
if not exist "%USERPROFILE%\Documents\FlowPlan" (
    mkdir "%USERPROFILE%\Documents\FlowPlan"
)

REM 4. 安装Flutter依赖
echo 安装Flutter依赖...
cd frontend\mobile
flutter pub get
flutter packages pub run build_runner build --delete-conflicting-outputs
cd ..\..\.

echo 开发环境初始化完成！
echo 数据库地址: localhost:5432
echo 数据库用户: postgres
echo 数据库密码: 123456
echo Flutter本地数据库: %USERPROFILE%\Documents\FlowPlan\flowplan.db
pause
```

### 8.3 数据库连接测试

#### 8.3.1 后端数据库连接测试

```java
// backend/src/test/java/com/flowplan/DatabaseConnectionTest.java
package com.flowplan;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("dev")
class DatabaseConnectionTest {
    
    @Autowired
    private DataSource dataSource;
    
    @Test
    void testPostgreSQLConnection() throws Exception {
        try (Connection connection = dataSource.getConnection()) {
            assertNotNull(connection);
            assertFalse(connection.isClosed());
            
            // 测试查询
            try (Statement statement = connection.createStatement()) {
                ResultSet resultSet = statement.executeQuery("SELECT version()");
                assertTrue(resultSet.next());
                String version = resultSet.getString(1);
                System.out.println("PostgreSQL版本: " + version);
                assertTrue(version.contains("PostgreSQL"));
            }
        }
    }
    
    @Test
    void testDatabaseSchema() throws Exception {
        try (Connection connection = dataSource.getConnection()) {
            try (Statement statement = connection.createStatement()) {
                // 检查表是否存在
                ResultSet resultSet = statement.executeQuery(
                    "SELECT table_name FROM information_schema.tables " +
                    "WHERE table_schema = 'public' AND table_name = 'sys_user'"
                );
                
                if (resultSet.next()) {
                    System.out.println("数据库表结构已创建");
                } else {
                    System.out.println("数据库表结构未创建，请运行数据库迁移");
                }
            }
        }
    }
}
```

#### 8.3.2 Flutter数据库连接测试

```dart
// frontend/mobile/test/database_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'dart:io';

void main() {
  group('SQLite数据库连接测试', () {
    late Database database;
    
    setUpAll(() async {
      if (Platform.isWindows) {
        // 初始化SQLite FFI
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }
    });
    
    setUp(() async {
      // 创建测试数据库
      String path = join(await getDatabasesPath(), 'test_flowplan.db');
      database = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE test_user (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              username TEXT NOT NULL,
              email TEXT NOT NULL,
              create_time TEXT DEFAULT CURRENT_TIMESTAMP
            )
          ''');
        },
      );
    });
    
    tearDown(() async {
      await database.close();
      String path = join(await getDatabasesPath(), 'test_flowplan.db');
      await deleteDatabase(path);
    });
    
    test('应该能够创建和查询数据', () async {
      // 插入测试数据
      await database.insert('test_user', {
        'username': 'testuser',
        'email': 'test@example.com',
      });
      
      // 查询数据
      List<Map<String, dynamic>> result = await database.query('test_user');
      
      expect(result.length, 1);
      expect(result[0]['username'], 'testuser');
      expect(result[0]['email'], 'test@example.com');
      
      print('SQLite数据库连接测试通过');
    });
    
    test('应该支持事务操作', () async {
      await database.transaction((txn) async {
        await txn.insert('test_user', {
          'username': 'user1',
          'email': 'user1@example.com',
        });
        
        await txn.insert('test_user', {
          'username': 'user2',
          'email': 'user2@example.com',
        });
      });
      
      List<Map<String, dynamic>> result = await database.query('test_user');
      expect(result.length, 2);
      
      print('SQLite事务操作测试通过');
    });
  });
}
```

### 8.4 环境变量配置

#### 8.4.1 开发环境变量文件

```properties
# .env.dev
# PostgreSQL配置
DB_HOST=localhost
DB_PORT=5432
DB_NAME=flowplan_dev
DB_USERNAME=postgres
DB_PASSWORD=123456
DB_INSTALL_PATH=F:/Program Files/PostgreSQL

# SQLite配置
SQLITE_INSTALL_PATH=F:/Program Files/sqlite
SQLITE_DB_PATH=%USERPROFILE%/Documents/FlowPlan/flowplan.db

# 应用配置
JWT_SECRET=your-super-secret-jwt-key-for-development
JWT_EXPIRATION=86400000
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=

# AI服务配置
AI_QWEN_API_KEY=your-qwen-api-key
AI_OPENAI_API_KEY=your-openai-api-key

# 文件上传配置
FILE_UPLOAD_PATH=./uploads
FILE_MAX_SIZE=20971520
```

### 8.5 IDE配置建议

#### 8.5.1 IntelliJ IDEA配置

**数据库连接配置**：
1. 打开Database工具窗口
2. 添加PostgreSQL数据源
   - Host: localhost
   - Port: 5432
   - Database: flowplan_dev
   - User: postgres
   - Password: 123456
3. 测试连接确保成功

#### 8.5.2 VS Code配置

```json
// .vscode/settings.json
{
  "sqltools.connections": [
    {
      "name": "FlowPlan Dev Database",
      "driver": "PostgreSQL",
      "previewLimit": 50,
      "server": "localhost",
      "port": 5432,
      "database": "flowplan_dev",
      "username": "postgres",
      "password": "123456"
    }
  ],
  "dart.flutterSdkPath": "C:/flutter",
  "java.configuration.runtimes": [
    {
      "name": "JavaSE-21",
      "path": "C:/Program Files/Java/jdk-21"
    }
  ]
}
```

这样配置后，您的FlowPlan项目将能够：

1. **后端服务**：连接到本地PostgreSQL数据库（F:\Program Files\PostgreSQL，密码123456）
2. **Flutter客户端**：使用本地SQLite数据库进行离线存储
3. **开发环境**：通过脚本快速启动和初始化
4. **数据库管理**：通过IDE直接管理和查询数据库

### 7.1