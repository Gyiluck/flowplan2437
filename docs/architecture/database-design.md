# FlowPlan 数据库设计文档

## 概述

FlowPlan数据库采用PostgreSQL作为主数据库，设计遵循第三范式，支持事务处理和复杂查询。本文档详细描述了数据库的表结构、关系设计、索引策略和性能优化方案。

## 目标读者

本文档面向数据库设计师、后端开发工程师、DBA以及需要了解数据模型的团队成员。

## 前置条件

阅读本文档需要具备以下基础知识：
- PostgreSQL数据库基础
- 关系型数据库设计原理
- SQL语句编写

## 数据库概览

### 基础信息
- **数据库类型**: PostgreSQL 13+
- **字符集**: UTF-8
- **时区**: UTC
- **事务隔离级别**: READ_COMMITTED

### 设计原则
1. **数据完整性**: 通过外键约束确保数据一致性
2. **可扩展性**: 预留扩展字段，支持业务发展
3. **性能优化**: 合理设计索引，优化查询性能
4. **审计追踪**: 记录数据变更历史

## 数据库架构

### ER关系图

```mermaid
erDiagram
    SYS_ORG ||--o{ SYS_USER : contains
    SYS_USER ||--o{ PROJECT : creates
    SYS_USER ||--o{ TODO : "assigns/reports"
    PROJECT ||--o{ TODO : contains
    PROJECT ||--o{ EXCEL_PLAN : has
    PROJECT ||--o{ NOTE : documents
    TODO ||--o{ NOTE : documents
    TODO ||--o{ EXCEL_TODO_REL : relates
    EXCEL_PLAN ||--o{ EXCEL_TODO_REL : relates
    SYS_USER ||--o{ AUDIT_LOG : operates
    SYS_USER ||--o{ NOTE : authors
    
    SYS_ORG {
        bigint id PK
        varchar org_name
        varchar org_code UK
        bigint parent_id FK
        timestamp create_time
    }
    
    SYS_USER {
        bigint id PK
        varchar username UK
        varchar email UK
        varchar password_hash
        varchar role
        bigint org_id FK
        varchar avatar_url
        boolean is_active
        timestamp create_time
        timestamp update_time
    }
    
    PROJECT {
        bigint id PK
        varchar project_name
        text description
        varchar status
        varchar priority
        bigint creator_id FK
        timestamp deadline
        timestamp create_time
        timestamp update_time
    }
    
    TODO {
        bigint id PK
        bigint project_id FK
        varchar title
        text description
        varchar status
        varchar priority
        varchar todo_type
        bigint assignee_id FK
        bigint reporter_id FK
        timestamp due_date
        decimal estimated_hours
        decimal actual_hours
        timestamp create_time
        timestamp update_time
    }
    
    EXCEL_PLAN {
        bigint id PK
        bigint project_id FK
        varchar file_name
        varchar file_path
        bigint file_size
        jsonb sheet_names
        varchar demander
        bigint upload_user_id FK
        timestamp create_time
        timestamp update_time
    }
    
    EXCEL_TODO_REL {
        bigint id PK
        bigint excel_id FK
        bigint todo_id FK
        varchar relation_type
        timestamp create_time
    }
    
    NOTE {
        bigint id PK
        bigint project_id FK
        bigint todo_id FK
        varchar title
        text content
        varchar note_type
        varchar tags
        bigint author_id FK
        boolean is_public
        timestamp create_time
        timestamp update_time
    }
    
    AUDIT_LOG {
        bigint id PK
        bigint operator_id FK
        varchar operation_type
        varchar resource_type
        bigint resource_id
        jsonb old_value
        jsonb new_value
        inet ip_address
        text user_agent
        timestamp create_time
    }
```

## 表结构详细设计

### 1. 组织表 (sys_org)

**表描述**: 存储系统组织架构信息，支持多级组织结构

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| org_name | VARCHAR | 100 | Y | - | 组织名称 |
| org_code | VARCHAR | 50 | Y | - | 组织编码，唯一 |
| parent_id | BIGINT | - | N | NULL | 父组织ID，自关联 |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |

**索引设计**:
- PRIMARY KEY: id
- UNIQUE KEY: org_code
- INDEX: parent_id

**业务规则**:
- org_code全局唯一，用于组织识别
- parent_id为NULL表示顶级组织
- 支持无限级层次结构

### 2. 用户表 (sys_user)

**表描述**: 存储系统用户基本信息和认证数据

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| username | VARCHAR | 50 | Y | - | 用户名，唯一 |
| email | VARCHAR | 100 | Y | - | 邮箱，唯一 |
| password_hash | VARCHAR | 255 | Y | - | 密码哈希值 |
| role | VARCHAR | 20 | Y | 'DEVELOPER' | 用户角色 |
| org_id | BIGINT | - | Y | - | 所属组织ID |
| avatar_url | VARCHAR | 255 | N | NULL | 头像URL |
| is_active | BOOLEAN | - | N | TRUE | 是否激活 |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 更新时间 |

**角色枚举值**:
- `ADMIN`: 系统管理员
- `DEVELOPER`: 开发人员
- `DEMANDER`: 需求方
- `TESTER`: 测试人员
- `DBA`: 数据库管理员

**索引设计**:
- PRIMARY KEY: id
- UNIQUE KEY: username, email
- INDEX: org_id, role

### 3. 项目表 (project)

**表描述**: 存储项目基本信息和状态

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| project_name | VARCHAR | 200 | Y | - | 项目名称 |
| description | TEXT | - | N | NULL | 项目描述 |
| status | VARCHAR | 20 | Y | 'PLANNING' | 项目状态 |
| priority | VARCHAR | 10 | N | 'MEDIUM' | 优先级 |
| creator_id | BIGINT | - | Y | - | 创建人ID |
| deadline | TIMESTAMP | - | N | NULL | 截止时间 |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 更新时间 |

**状态枚举值**:
- `PLANNING`: 规划中
- `IN_PROGRESS`: 进行中
- `TESTING`: 测试中
- `COMPLETED`: 已完成
- `CANCELLED`: 已取消

**优先级枚举值**:
- `HIGH`: 高优先级
- `MEDIUM`: 中优先级
- `LOW`: 低优先级

### 4. Excel计划表 (excel_plan)

**表描述**: 存储上传的Excel文件信息和元数据

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| project_id | BIGINT | - | Y | - | 关联项目ID |
| file_name | VARCHAR | 255 | Y | - | Excel文件名 |
| file_path | VARCHAR | 500 | Y | - | 文件存储路径 |
| file_size | BIGINT | - | N | NULL | 文件大小(字节) |
| sheet_names | JSONB | - | N | NULL | Sheet页名称列表 |
| demander | VARCHAR | 100 | N | NULL | 需求提供方 |
| upload_user_id | BIGINT | - | Y | - | 上传用户ID |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 更新时间 |

**JSONB字段示例**:
```json
{
  "sheet_names": ["功能清单", "用户故事", "接口设计"]
}
```

### 5. 待办表 (todo)

**表描述**: 存储待办任务信息，支持8步工作流

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| project_id | BIGINT | - | Y | - | 关联项目ID |
| title | VARCHAR | 200 | Y | - | 待办标题 |
| description | TEXT | - | N | NULL | 待办描述 |
| status | VARCHAR | 20 | Y | 'TODO' | 任务状态 |
| priority | VARCHAR | 10 | N | 'MEDIUM' | 优先级 |
| todo_type | VARCHAR | 30 | Y | - | 任务类型 |
| assignee_id | BIGINT | - | N | NULL | 负责人ID |
| reporter_id | BIGINT | - | Y | - | 报告人ID |
| due_date | TIMESTAMP | - | N | NULL | 到期时间 |
| estimated_hours | DECIMAL | 5,2 | N | NULL | 预估工时 |
| actual_hours | DECIMAL | 5,2 | N | NULL | 实际工时 |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 更新时间 |

**任务类型枚举值**:
- `COMMUNICATION`: 沟通
- `SCHEDULE`: 排期
- `DOCUMENT`: 文档
- `DATA_SOURCE`: 数据源
- `DEVELOP`: 开发
- `TEST`: 测试
- `UAT`: 用户验收测试
- `RELEASE`: 发布

**状态枚举值**:
- `TODO`: 待办
- `IN_PROGRESS`: 进行中
- `DONE`: 已完成
- `BLOCKED`: 阻塞

### 6. Excel-待办关联表 (excel_todo_rel)

**表描述**: 存储Excel计划与待办任务的关联关系

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| excel_id | BIGINT | - | Y | - | Excel计划ID |
| todo_id | BIGINT | - | Y | - | 待办ID |
| relation_type | VARCHAR | 20 | N | 'DERIVED' | 关联类型 |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |

**关联类型枚举值**:
- `DERIVED`: 派生关系（从Excel需求生成的任务）
- `REFERENCED`: 引用关系（任务引用Excel内容）

### 7. 笔记表 (note)

**表描述**: 存储项目和任务相关的笔记信息

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| project_id | BIGINT | - | Y | - | 关联项目ID |
| todo_id | BIGINT | - | N | NULL | 关联待办ID |
| title | VARCHAR | 200 | Y | - | 笔记标题 |
| content | TEXT | - | Y | - | 笔记内容 |
| note_type | VARCHAR | 20 | N | 'GENERAL' | 笔记类型 |
| tags | VARCHAR | 500 | N | NULL | 标签，逗号分隔 |
| author_id | BIGINT | - | Y | - | 作者ID |
| is_public | BOOLEAN | - | N | FALSE | 是否公开 |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |
| update_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 更新时间 |

**笔记类型枚举值**:
- `GENERAL`: 一般笔记
- `MEETING`: 会议记录
- `SOLUTION`: 解决方案
- `ISSUE`: 问题记录

### 8. 审计日志表 (audit_log)

**表描述**: 记录系统操作日志，用于审计和追踪

| 字段名 | 类型 | 长度 | 非空 | 默认值 | 说明 |
|--------|------|------|------|--------|------|
| id | BIGSERIAL | - | Y | AUTO | 主键，自增 |
| operator_id | BIGINT | - | Y | - | 操作人ID |
| operation_type | VARCHAR | 30 | Y | - | 操作类型 |
| resource_type | VARCHAR | 30 | Y | - | 资源类型 |
| resource_id | BIGINT | - | N | NULL | 资源ID |
| old_value | JSONB | - | N | NULL | 变更前值 |
| new_value | JSONB | - | N | NULL | 变更后值 |
| ip_address | INET | - | N | NULL | IP地址 |
| user_agent | TEXT | - | N | NULL | 用户代理 |
| create_time | TIMESTAMP | - | N | CURRENT_TIMESTAMP | 创建时间 |

**操作类型枚举值**:
- `CREATE`: 创建
- `UPDATE`: 更新
- `DELETE`: 删除
- `LOGIN`: 登录
- `LOGOUT`: 登出

**资源类型枚举值**:
- `PROJECT`: 项目
- `TODO`: 待办
- `USER`: 用户
- `EXCEL_PLAN`: Excel计划

## 索引策略

### 主键索引
所有表都有基于`id`字段的主键索引，确保记录唯一性和快速定位。

### 唯一索引
```sql
-- 用户表唯一索引
CREATE UNIQUE INDEX uk_user_username ON sys_user(username);
CREATE UNIQUE INDEX uk_user_email ON sys_user(email);

-- 组织表唯一索引
CREATE UNIQUE INDEX uk_org_code ON sys_org(org_code);
```

### 业务查询索引
```sql
-- 用户相关索引
CREATE INDEX idx_user_org_id ON sys_user(org_id);
CREATE INDEX idx_user_role ON sys_user(role);

-- 项目相关索引
CREATE INDEX idx_project_creator_id ON project(creator_id);
CREATE INDEX idx_project_status ON project(status);
CREATE INDEX idx_project_deadline ON project(deadline) WHERE deadline IS NOT NULL;

-- 待办相关索引
CREATE INDEX idx_todo_project_status ON todo(project_id, status);
CREATE INDEX idx_todo_assignee_id ON todo(assignee_id);
CREATE INDEX idx_todo_type ON todo(todo_type);
CREATE INDEX idx_todo_due_date ON todo(due_date) WHERE due_date IS NOT NULL;

-- Excel计划索引
CREATE INDEX idx_excel_plan_project_id ON excel_plan(project_id);

-- 笔记相关索引
CREATE INDEX idx_note_project_id ON note(project_id);
CREATE INDEX idx_note_tags ON note USING gin((string_to_array(tags, ',')));

-- 审计日志索引
CREATE INDEX idx_audit_log_operator_id ON audit_log(operator_id);
CREATE INDEX idx_audit_log_resource ON audit_log(resource_type, resource_id);
CREATE INDEX idx_audit_log_create_time ON audit_log(create_time DESC);
```

### 全文搜索索引
```sql
-- 项目内容全文搜索
CREATE INDEX idx_project_fulltext ON project 
USING gin(to_tsvector('chinese', project_name || ' ' || COALESCE(description, '')));

-- 待办内容全文搜索
CREATE INDEX idx_todo_fulltext ON todo 
USING gin(to_tsvector('chinese', title || ' ' || COALESCE(description, '')));
```

## 视图设计

### 1. 项目统计视图 (project_stats)

```sql
CREATE OR REPLACE VIEW project_stats AS
SELECT 
    p.id as project_id,
    p.project_name,
    p.status as project_status,
    COUNT(t.id) as total_todos,
    COUNT(CASE WHEN t.status = 'DONE' THEN 1 END) as completed_todos,
    COUNT(CASE WHEN t.status = 'IN_PROGRESS' THEN 1 END) as in_progress_todos,
    COUNT(CASE WHEN t.status = 'TODO' THEN 1 END) as pending_todos,
    COUNT(CASE WHEN t.status = 'BLOCKED' THEN 1 END) as blocked_todos,
    ROUND(
        CASE 
            WHEN COUNT(t.id) > 0 
            THEN (COUNT(CASE WHEN t.status = 'DONE' THEN 1 END) * 100.0 / COUNT(t.id))
            ELSE 0 
        END, 2
    ) as completion_percentage
FROM project p
LEFT JOIN todo t ON p.id = t.project_id
GROUP BY p.id, p.project_name, p.status;
```

### 2. 用户工作负载视图 (user_workload)

```sql
CREATE OR REPLACE VIEW user_workload AS
SELECT 
    u.id as user_id,
    u.username,
    u.email,
    o.org_name,
    COUNT(t.id) as total_assigned_todos,
    COUNT(CASE WHEN t.status = 'TODO' THEN 1 END) as pending_todos,
    COUNT(CASE WHEN t.status = 'IN_PROGRESS' THEN 1 END) as active_todos,
    COUNT(CASE WHEN t.status = 'DONE' THEN 1 END) as completed_todos,
    SUM(t.estimated_hours) as total_estimated_hours,
    SUM(t.actual_hours) as total_actual_hours
FROM sys_user u
LEFT JOIN sys_org o ON u.org_id = o.id
LEFT JOIN todo t ON u.id = t.assignee_id
WHERE u.is_active = true
GROUP BY u.id, u.username, u.email, o.org_name;
```

## 存储过程和函数

### 1. 自动更新时间戳函数

```sql
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.update_time = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';
```

### 2. 自动更新触发器

```sql
-- 用户表自动更新时间戳
CREATE TRIGGER update_sys_user_modtime 
    BEFORE UPDATE ON sys_user 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

-- 项目表自动更新时间戳
CREATE TRIGGER update_project_modtime 
    BEFORE UPDATE ON project 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

-- 待办表自动更新时间戳
CREATE TRIGGER update_todo_modtime 
    BEFORE UPDATE ON todo 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

-- Excel计划表自动更新时间戳
CREATE TRIGGER update_excel_plan_modtime 
    BEFORE UPDATE ON excel_plan 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

-- 笔记表自动更新时间戳
CREATE TRIGGER update_note_modtime 
    BEFORE UPDATE ON note 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();
```

## 数据完整性约束

### 外键约束
```sql
-- 用户表外键
ALTER TABLE sys_user ADD CONSTRAINT fk_user_org 
    FOREIGN KEY (org_id) REFERENCES sys_org(id);

-- 项目表外键
ALTER TABLE project ADD CONSTRAINT fk_project_creator 
    FOREIGN KEY (creator_id) REFERENCES sys_user(id);

-- 待办表外键
ALTER TABLE todo ADD CONSTRAINT fk_todo_project 
    FOREIGN KEY (project_id) REFERENCES project(id);
ALTER TABLE todo ADD CONSTRAINT fk_todo_assignee 
    FOREIGN KEY (assignee_id) REFERENCES sys_user(id);
ALTER TABLE todo ADD CONSTRAINT fk_todo_reporter 
    FOREIGN KEY (reporter_id) REFERENCES sys_user(id);

-- Excel计划表外键
ALTER TABLE excel_plan ADD CONSTRAINT fk_excel_project 
    FOREIGN KEY (project_id) REFERENCES project(id);
ALTER TABLE excel_plan ADD CONSTRAINT fk_excel_uploader 
    FOREIGN KEY (upload_user_id) REFERENCES sys_user(id);

-- Excel-待办关联表外键
ALTER TABLE excel_todo_rel ADD CONSTRAINT fk_rel_excel 
    FOREIGN KEY (excel_id) REFERENCES excel_plan(id);
ALTER TABLE excel_todo_rel ADD CONSTRAINT fk_rel_todo 
    FOREIGN KEY (todo_id) REFERENCES todo(id);

-- 笔记表外键
ALTER TABLE note ADD CONSTRAINT fk_note_project 
    FOREIGN KEY (project_id) REFERENCES project(id);
ALTER TABLE note ADD CONSTRAINT fk_note_todo 
    FOREIGN KEY (todo_id) REFERENCES todo(id);
ALTER TABLE note ADD CONSTRAINT fk_note_author 
    FOREIGN KEY (author_id) REFERENCES sys_user(id);

-- 审计日志表外键
ALTER TABLE audit_log ADD CONSTRAINT fk_audit_operator 
    FOREIGN KEY (operator_id) REFERENCES sys_user(id);
```

### 检查约束
```sql
-- 用户角色检查
ALTER TABLE sys_user ADD CONSTRAINT chk_user_role 
    CHECK (role IN ('ADMIN', 'DEVELOPER', 'DEMANDER', 'TESTER', 'DBA'));

-- 项目状态检查
ALTER TABLE project ADD CONSTRAINT chk_project_status 
    CHECK (status IN ('PLANNING', 'IN_PROGRESS', 'TESTING', 'COMPLETED', 'CANCELLED'));

-- 项目优先级检查
ALTER TABLE project ADD CONSTRAINT chk_project_priority 
    CHECK (priority IN ('HIGH', 'MEDIUM', 'LOW'));

-- 待办状态检查
ALTER TABLE todo ADD CONSTRAINT chk_todo_status 
    CHECK (status IN ('TODO', 'IN_PROGRESS', 'DONE', 'BLOCKED'));

-- 待办类型检查
ALTER TABLE todo ADD CONSTRAINT chk_todo_type 
    CHECK (todo_type IN ('COMMUNICATION', 'SCHEDULE', 'DOCUMENT', 'DATA_SOURCE', 'DEVELOP', 'TEST', 'UAT', 'RELEASE'));

-- 工时检查
ALTER TABLE todo ADD CONSTRAINT chk_estimated_hours 
    CHECK (estimated_hours >= 0);
ALTER TABLE todo ADD CONSTRAINT chk_actual_hours 
    CHECK (actual_hours >= 0);
```

## 性能优化建议

### 1. 查询优化
- 避免SELECT *，只查询需要的字段
- 使用合适的索引，避免全表扫描
- 合理使用LIMIT进行分页
- 对于复杂查询，考虑使用视图或存储过程

### 2. 索引优化
- 定期分析索引使用情况
- 删除不使用的索引
- 对高频查询字段建立复合索引
- 使用部分索引减少索引大小

### 3. 数据库配置
```sql
-- 建议的PostgreSQL配置参数
shared_buffers = 256MB
effective_cache_size = 1GB
maintenance_work_mem = 64MB
checkpoint_completion_target = 0.9
wal_buffers = 16MB
default_statistics_target = 100
```

### 4. 分区策略（未来扩展）
对于大数据量表，可考虑按时间分区：
```sql
-- 审计日志表按月分区示例
CREATE TABLE audit_log_y2024m03 PARTITION OF audit_log
    FOR VALUES FROM ('2024-03-01') TO ('2024-04-01');
```

## 备份和恢复策略

### 1. 全量备份
```bash
# 每日全量备份
pg_dump -h localhost -U postgres -d flowplan -f backup/flowplan_$(date +%Y%m%d).sql
```

### 2. 增量备份
```bash
# WAL归档配置
archive_mode = on
archive_command = 'cp %p /backup/archive/%f'
```

### 3. 数据恢复
```bash
# 从备份文件恢复
psql -h localhost -U postgres -d flowplan -f backup/flowplan_20240320.sql
```

## 监控指标

### 1. 性能监控
- 查询响应时间
- 数据库连接数
- 缓存命中率
- 索引使用率

### 2. 容量监控
- 数据库大小增长
- 表空间使用率
- 事务日志大小

### 3. 业务监控
- 用户活跃度
- 项目创建频率
- 任务完成率

## 更新记录

| 版本 | 日期 | 修改内容 | 修改人 |
|------|------|----------|--------|
| v1.0.0 | 2024-03-20 | 初始版本，完整数据库设计 | 数据库设计师 |

---

**最后更新：** 2024年3月20日  
**文档状态：** 已发布