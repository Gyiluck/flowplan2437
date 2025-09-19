-- FlowPlan数据库索引创建脚本
-- 版本: V002
-- 创建时间: 2024-03-20
-- 说明: 创建性能优化索引

-- 用户相关索引
CREATE INDEX idx_user_org_id ON sys_user(org_id);
CREATE INDEX idx_user_role ON sys_user(role);
CREATE UNIQUE INDEX uk_user_username ON sys_user(username);
CREATE UNIQUE INDEX uk_user_email ON sys_user(email);

-- 组织相关索引
CREATE UNIQUE INDEX uk_org_code ON sys_org(org_code);
CREATE INDEX idx_org_parent_id ON sys_org(parent_id);

-- 项目相关索引
CREATE INDEX idx_project_creator_id ON project(creator_id);
CREATE INDEX idx_project_status ON project(status);
CREATE INDEX idx_project_deadline ON project(deadline) WHERE deadline IS NOT NULL;

-- Excel计划索引
CREATE INDEX idx_excel_plan_project_id ON excel_plan(project_id);
CREATE INDEX idx_excel_plan_upload_user ON excel_plan(upload_user_id);

-- 待办相关索引
CREATE INDEX idx_todo_project_status ON todo(project_id, status);
CREATE INDEX idx_todo_assignee_id ON todo(assignee_id);
CREATE INDEX idx_todo_type ON todo(todo_type);
CREATE INDEX idx_todo_due_date ON todo(due_date) WHERE due_date IS NOT NULL;
CREATE INDEX idx_todo_reporter_id ON todo(reporter_id);

-- Excel-待办关联索引
CREATE INDEX idx_excel_todo_excel_id ON excel_todo_rel(excel_id);
CREATE INDEX idx_excel_todo_todo_id ON excel_todo_rel(todo_id);

-- 笔记相关索引
CREATE INDEX idx_note_project_id ON note(project_id);
CREATE INDEX idx_note_todo_id ON note(todo_id);
CREATE INDEX idx_note_author_id ON note(author_id);
CREATE INDEX idx_note_tags ON note USING gin((string_to_array(tags, ',')));

-- 审计日志索引
CREATE INDEX idx_audit_log_operator_id ON audit_log(operator_id);
CREATE INDEX idx_audit_log_resource ON audit_log(resource_type, resource_id);
CREATE INDEX idx_audit_log_create_time ON audit_log(create_time);

-- 全文搜索索引
CREATE INDEX idx_project_fulltext ON project 
USING gin(to_tsvector('chinese', project_name || ' ' || COALESCE(description, '')));

CREATE INDEX idx_todo_fulltext ON todo 
USING gin(to_tsvector('chinese', title || ' ' || COALESCE(description, '')));

CREATE INDEX idx_note_fulltext ON note 
USING gin(to_tsvector('chinese', title || ' ' || content));