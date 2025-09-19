-- FlowPlan数据库表结构创建脚本
-- 版本: V001
-- 创建时间: 2024-03-20
-- 说明: 创建基础表结构

-- 1. 组织表
CREATE TABLE sys_org (
    id BIGSERIAL PRIMARY KEY,
    org_name VARCHAR(100) NOT NULL COMMENT '组织名称',
    org_code VARCHAR(50) UNIQUE NOT NULL COMMENT '组织编码',
    parent_id BIGINT COMMENT '父组织ID',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES sys_org(id)
);

-- 2. 用户表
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

-- 3. 项目表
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

-- 4. Excel计划表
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

-- 5. 待办表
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

-- 6. Excel-待办关联表
CREATE TABLE excel_todo_rel (
    id BIGSERIAL PRIMARY KEY,
    excel_id BIGINT NOT NULL COMMENT 'Excel计划ID',
    todo_id BIGINT NOT NULL COMMENT '待办ID',
    relation_type VARCHAR(20) DEFAULT 'DERIVED' COMMENT '关联类型：DERIVED/REFERENCED',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (excel_id) REFERENCES excel_plan(id),
    FOREIGN KEY (todo_id) REFERENCES todo(id)
);

-- 7. 笔记表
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

-- 8. 审计日志表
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

-- 添加检查约束
ALTER TABLE sys_user ADD CONSTRAINT chk_user_role 
    CHECK (role IN ('ADMIN', 'DEVELOPER', 'DEMANDER', 'TESTER', 'DBA'));

ALTER TABLE project ADD CONSTRAINT chk_project_status 
    CHECK (status IN ('PLANNING', 'IN_PROGRESS', 'TESTING', 'COMPLETED', 'CANCELLED'));

ALTER TABLE project ADD CONSTRAINT chk_project_priority 
    CHECK (priority IN ('HIGH', 'MEDIUM', 'LOW'));

ALTER TABLE todo ADD CONSTRAINT chk_todo_status 
    CHECK (status IN ('TODO', 'IN_PROGRESS', 'DONE', 'BLOCKED'));

ALTER TABLE todo ADD CONSTRAINT chk_todo_type 
    CHECK (todo_type IN ('COMMUNICATION', 'SCHEDULE', 'DOCUMENT', 'DATA_SOURCE', 'DEVELOP', 'TEST', 'UAT', 'RELEASE'));

ALTER TABLE todo ADD CONSTRAINT chk_estimated_hours 
    CHECK (estimated_hours >= 0);

ALTER TABLE todo ADD CONSTRAINT chk_actual_hours 
    CHECK (actual_hours >= 0);

ALTER TABLE excel_todo_rel ADD CONSTRAINT chk_relation_type 
    CHECK (relation_type IN ('DERIVED', 'REFERENCED'));

ALTER TABLE note ADD CONSTRAINT chk_note_type 
    CHECK (note_type IN ('GENERAL', 'MEETING', 'SOLUTION', 'ISSUE'));

ALTER TABLE audit_log ADD CONSTRAINT chk_operation_type 
    CHECK (operation_type IN ('CREATE', 'UPDATE', 'DELETE', 'LOGIN', 'LOGOUT'));

ALTER TABLE audit_log ADD CONSTRAINT chk_resource_type 
    CHECK (resource_type IN ('PROJECT', 'TODO', 'USER', 'EXCEL_PLAN', 'NOTE'));