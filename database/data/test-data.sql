-- FlowPlan测试数据脚本
-- 说明: 插入用于单元测试和集成测试的数据

-- 插入测试用户
INSERT INTO sys_user (username, email, password_hash, role, org_id, is_active) VALUES
('test_user_1', 'test1@example.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'DEVELOPER', 1, true),
('test_user_2', 'test2@example.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'TESTER', 3, true),
('test_admin', 'testadmin@example.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'ADMIN', 1, true);

-- 插入测试项目
INSERT INTO project (project_name, description, status, priority, creator_id) VALUES
('测试项目1', '用于单元测试的项目', 'PLANNING', 'MEDIUM', 1),
('测试项目2', '用于集成测试的项目', 'IN_PROGRESS', 'HIGH', 1);

-- 插入测试待办
INSERT INTO todo (project_id, title, description, status, priority, todo_type, reporter_id) VALUES
(6, '测试待办1', '用于测试的待办任务1', 'TODO', 'MEDIUM', 'DEVELOP', 1),
(6, '测试待办2', '用于测试的待办任务2', 'IN_PROGRESS', 'HIGH', 'TEST', 1),
(7, '测试待办3', '用于测试的待办任务3', 'DONE', 'LOW', 'DOCUMENT', 1);

-- 插入测试审计日志
INSERT INTO audit_log (operator_id, operation_type, resource_type, resource_id, old_value, new_value) VALUES
(1, 'CREATE', 'PROJECT', 6, NULL, '{"name":"测试项目1","status":"PLANNING"}'),
(1, 'UPDATE', 'TODO', 1, '{"status":"TODO"}', '{"status":"IN_PROGRESS"}');