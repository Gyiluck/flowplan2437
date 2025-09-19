-- FlowPlan主数据脚本
-- 说明: 插入系统必需的主数据

-- 插入默认组织数据
INSERT INTO sys_org (org_name, org_code, parent_id) VALUES 
('技术部', 'TECH', NULL),
('产品部', 'PRODUCT', NULL),
('测试部', 'QA', NULL),
('运维部', 'OPS', NULL),
('设计部', 'DESIGN', NULL);

-- 插入子组织
INSERT INTO sys_org (org_name, org_code, parent_id) VALUES 
('前端组', 'TECH_FE', 1),
('后端组', 'TECH_BE', 1),
('移动端组', 'TECH_MOBILE', 1),
('产品规划组', 'PRODUCT_PLAN', 2),
('用户研究组', 'PRODUCT_UX', 2),
('功能测试组', 'QA_FUNC', 3),
('自动化测试组', 'QA_AUTO', 3);

-- 插入系统角色
INSERT INTO sys_user (username, email, password_hash, role, org_id, avatar_url, is_active) VALUES 
-- 管理员
('admin', 'admin@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'ADMIN', 1, NULL, true),

-- 开发人员
('zhang_san', 'zhangsan@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'DEVELOPER', 6, NULL, true),
('li_si', 'lisi@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'DEVELOPER', 7, NULL, true),
('wang_wu', 'wangwu@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'DEVELOPER', 8, NULL, true),

-- 需求方/产品经理
('product_manager', 'pm@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'DEMANDER', 9, NULL, true),
('business_analyst', 'ba@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'DEMANDER', 10, NULL, true),

-- 测试人员
('test_engineer', 'test@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'TESTER', 11, NULL, true),
('qa_lead', 'qalead@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'TESTER', 12, NULL, true),

-- DBA
('dba_admin', 'dba@flowplan.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y', 'DBA', 4, NULL, true);

-- 插入系统配置参数
-- (根据实际需要添加系统配置表和数据)