-- FlowPlan数据库表结构创建脚本
-- 按照设计文档创建所有表

-- 1. 组织表
CREATE TABLE sys_org (
    id BIGSERIAL PRIMARY KEY,
    org_name VARCHAR(100) NOT NULL,
    org_code VARCHAR(50) UNIQUE NOT NULL,
    parent_id BIGINT,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES sys_org(id)
);

COMMENT ON COLUMN sys_org.org_name IS '组织名称';
COMMENT ON COLUMN sys_org.org_code IS '组织编码';
COMMENT ON COLUMN sys_org.parent_id IS '父组织ID';

-- 2. 用户表
CREATE TABLE sys_user (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'DEVELOPER',
    org_id BIGINT NOT NULL,
    avatar_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (org_id) REFERENCES sys_org(id)
);

COMMENT ON COLUMN sys_user.username IS '用户名';
COMMENT ON COLUMN sys_user.email IS '邮箱';
COMMENT ON COLUMN sys_user.password_hash IS '密码哈希';
COMMENT ON COLUMN sys_user.role IS '角色：ADMIN/DEVELOPER/DEMANDER/TESTER/DBA';
COMMENT ON COLUMN sys_user.org_id IS '所属组织';
COMMENT ON COLUMN sys_user.avatar_url IS '头像URL';
COMMENT ON COLUMN sys_user.is_active IS '是否激活';

-- 3. 项目表
CREATE TABLE project (
    id BIGSERIAL PRIMARY KEY,
    project_name VARCHAR(200) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'PLANNING',
    priority VARCHAR(10) DEFAULT 'MEDIUM',
    creator_id BIGINT NOT NULL,
    deadline TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (creator_id) REFERENCES sys_user(id)
);

COMMENT ON COLUMN project.project_name IS '项目名称';
COMMENT ON COLUMN project.description IS '项目描述';
COMMENT ON COLUMN project.status IS '状态：PLANNING/IN_PROGRESS/TESTING/COMPLETED/CANCELLED';
COMMENT ON COLUMN project.priority IS '优先级：HIGH/MEDIUM/LOW';
COMMENT ON COLUMN project.creator_id IS '创建人ID';
COMMENT ON COLUMN project.deadline IS '截止时间';

-- 4. Excel计划表
CREATE TABLE excel_plan (
    id BIGSERIAL PRIMARY KEY,
    project_id BIGINT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size BIGINT,
    sheet_names JSONB,
    demander VARCHAR(100),
    upload_user_id BIGINT NOT NULL,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id),
    FOREIGN KEY (upload_user_id) REFERENCES sys_user(id)
);

COMMENT ON COLUMN excel_plan.project_id IS '关联项目ID';
COMMENT ON COLUMN excel_plan.file_name IS 'Excel文件名';
COMMENT ON COLUMN excel_plan.file_path IS '文件路径';
COMMENT ON COLUMN excel_plan.file_size IS '文件大小(字节)';
COMMENT ON COLUMN excel_plan.sheet_names IS 'Sheet页名称列表';
COMMENT ON COLUMN excel_plan.demander IS '需求提供方';
COMMENT ON COLUMN excel_plan.upload_user_id IS '上传用户ID';

-- 5. 待办表
CREATE TABLE todo (
    id BIGSERIAL PRIMARY KEY,
    project_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'TODO',
    priority VARCHAR(10) DEFAULT 'MEDIUM',
    todo_type VARCHAR(30) NOT NULL,
    assignee_id BIGINT,
    reporter_id BIGINT NOT NULL,
    due_date TIMESTAMP,
    estimated_hours DECIMAL(5,2),
    actual_hours DECIMAL(5,2),
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id),
    FOREIGN KEY (assignee_id) REFERENCES sys_user(id),
    FOREIGN KEY (reporter_id) REFERENCES sys_user(id)
);

COMMENT ON COLUMN todo.project_id IS '关联项目ID';
COMMENT ON COLUMN todo.title IS '待办标题';
COMMENT ON COLUMN todo.description IS '待办描述';
COMMENT ON COLUMN todo.status IS '状态：TODO/IN_PROGRESS/DONE/BLOCKED';
COMMENT ON COLUMN todo.priority IS '优先级：HIGH/MEDIUM/LOW';
COMMENT ON COLUMN todo.todo_type IS '类型：COMMUNICATION/SCHEDULE/DOCUMENT/DATA_SOURCE/DEVELOP/TEST/UAT/RELEASE';
COMMENT ON COLUMN todo.assignee_id IS '负责人ID';
COMMENT ON COLUMN todo.reporter_id IS '报告人ID';
COMMENT ON COLUMN todo.due_date IS '到期时间';
COMMENT ON COLUMN todo.estimated_hours IS '预估工时';
COMMENT ON COLUMN todo.actual_hours IS '实际工时';

-- 6. Excel-待办关联表
CREATE TABLE excel_todo_rel (
    id BIGSERIAL PRIMARY KEY,
    excel_id BIGINT NOT NULL,
    todo_id BIGINT NOT NULL,
    relation_type VARCHAR(20) DEFAULT 'DERIVED',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (excel_id) REFERENCES excel_plan(id),
    FOREIGN KEY (todo_id) REFERENCES todo(id)
);

COMMENT ON COLUMN excel_todo_rel.excel_id IS 'Excel计划ID';
COMMENT ON COLUMN excel_todo_rel.todo_id IS '待办ID';
COMMENT ON COLUMN excel_todo_rel.relation_type IS '关联类型：DERIVED/REFERENCED';

-- 7. 笔记表
CREATE TABLE note (
    id BIGSERIAL PRIMARY KEY,
    project_id BIGINT NOT NULL,
    todo_id BIGINT,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    note_type VARCHAR(20) DEFAULT 'GENERAL',
    tags VARCHAR(500),
    author_id BIGINT NOT NULL,
    is_public BOOLEAN DEFAULT FALSE,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id),
    FOREIGN KEY (todo_id) REFERENCES todo(id),
    FOREIGN KEY (author_id) REFERENCES sys_user(id)
);

COMMENT ON COLUMN note.project_id IS '关联项目ID';
COMMENT ON COLUMN note.todo_id IS '关联待办ID';
COMMENT ON COLUMN note.title IS '笔记标题';
COMMENT ON COLUMN note.content IS '笔记内容';
COMMENT ON COLUMN note.note_type IS '类型：GENERAL/MEETING/SOLUTION/ISSUE';
COMMENT ON COLUMN note.tags IS '标签，逗号分隔';
COMMENT ON COLUMN note.author_id IS '作者ID';
COMMENT ON COLUMN note.is_public IS '是否公开';

-- 8. 审计日志表
CREATE TABLE audit_log (
    id BIGSERIAL PRIMARY KEY,
    operator_id BIGINT NOT NULL,
    operation_type VARCHAR(30) NOT NULL,
    resource_type VARCHAR(30) NOT NULL,
    resource_id BIGINT,
    old_value JSONB,
    new_value JSONB,
    ip_address INET,
    user_agent TEXT,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (operator_id) REFERENCES sys_user(id)
);

COMMENT ON COLUMN audit_log.operator_id IS '操作人ID';
COMMENT ON COLUMN audit_log.operation_type IS '操作类型：CREATE/UPDATE/DELETE/LOGIN/LOGOUT';
COMMENT ON COLUMN audit_log.resource_type IS '资源类型：PROJECT/TODO/USER/EXCEL_PLAN';
COMMENT ON COLUMN audit_log.resource_id IS '资源ID';
COMMENT ON COLUMN audit_log.old_value IS '变更前值';
COMMENT ON COLUMN audit_log.new_value IS '变更后值';
COMMENT ON COLUMN audit_log.ip_address IS 'IP地址';
COMMENT ON COLUMN audit_log.user_agent IS '用户代理';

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