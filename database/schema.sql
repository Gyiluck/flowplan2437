-- FlowPlan数据库表结构创建脚本
-- 按照设计文档创建所有表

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

-- 创建索引
-- 用户相关索引
CREATE INDEX idx_user_org_id ON sys_user(org_id);
CREATE INDEX idx_user_role ON sys_user(role);

-- 项目相关索引
CREATE INDEX idx_project_creator_id ON project(creator_id);
CREATE INDEX idx_project_status ON project(status);
CREATE INDEX idx_excel_plan_project_id ON excel_plan(project_id);

-- 待办相关索引
CREATE INDEX idx_todo_project_status ON todo(project_id, status);
CREATE INDEX idx_todo_assignee_id ON todo(assignee_id);
CREATE INDEX idx_todo_type ON todo(todo_type);

-- 笔记相关索引
CREATE INDEX idx_note_project_id ON note(project_id);
CREATE INDEX idx_note_tags ON note USING gin((string_to_array(tags, ',')));

-- 审计日志索引
CREATE INDEX idx_audit_log_operator_id ON audit_log(operator_id);
CREATE INDEX idx_audit_log_resource ON audit_log(resource_type, resource_id);
CREATE INDEX idx_audit_log_create_time ON audit_log(create_time);

-- 插入初始数据
-- 1. 创建默认组织
INSERT INTO sys_org (org_name, org_code) VALUES ('技术部', 'TECH');
INSERT INTO sys_org (org_name, org_code) VALUES ('产品部', 'PRODUCT');
INSERT INTO sys_org (org_name, org_code) VALUES ('测试部', 'QA');

-- 2. 创建默认管理员用户 (密码: admin123)
INSERT INTO sys_user (username, email, password_hash, role, org_id) 
VALUES ('admin', 'admin@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'ADMIN', 1);

-- 3. 创建示例项目
INSERT INTO project (project_name, description, status, priority, creator_id)
VALUES ('需求管理流程优化', '优化现有需求管理流程，提升协作效率', 'PLANNING', 'HIGH', 1);