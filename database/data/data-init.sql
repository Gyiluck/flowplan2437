-- FlowPlan数据库初始数据脚本
-- 按依赖顺序插入数据

-- 1. 插入默认组织数据
INSERT INTO sys_org (org_name, org_code, parent_id) VALUES 
('技术部', 'TECH', NULL),
('产品部', 'PRODUCT', NULL),
('测试部', 'QA', NULL),
('运维部', 'OPS', NULL),
('设计部', 'DESIGN', NULL);

-- 2. 插入子组织
INSERT INTO sys_org (org_name, org_code, parent_id) VALUES 
('前端组', 'TECH_FE', 1),
('后端组', 'TECH_BE', 1),
('移动端组', 'TECH_MOBILE', 1),
('产品规划组', 'PRODUCT_PLAN', 2),
('用户研究组', 'PRODUCT_UX', 2),
('功能测试组', 'QA_FUNC', 3),
('自动化测试组', 'QA_AUTO', 3);

-- 3. 插入默认用户数据（密码统一为：flowplan123）
-- 密码哈希值：$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9P2kg9xjdNdCj0y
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

-- 4. 插入示例项目数据
INSERT INTO project (project_name, description, status, priority, creator_id, deadline) VALUES 
('FlowPlan需求管理平台', '开发一个全生命周期的需求管理平台，支持Excel需求上传、待办任务管理、AI智能辅助等功能', 'IN_PROGRESS', 'HIGH', 5, '2024-06-30 18:00:00'),
('用户权限管理系统', '设计和实现基于角色的权限管理系统，支持多级组织架构和细粒度权限控制', 'PLANNING', 'HIGH', 5, '2024-05-15 18:00:00'),
('移动端应用优化', '优化现有移动端应用的性能，提升用户体验，支持离线模式', 'TESTING', 'MEDIUM', 6, '2024-04-20 18:00:00'),
('数据可视化大屏', '开发实时数据监控大屏，展示关键业务指标和运营数据', 'PLANNING', 'MEDIUM', 5, '2024-07-10 18:00:00'),
('API网关升级', '升级现有API网关，增加限流、熔断、监控等功能', 'COMPLETED', 'LOW', 2, '2024-03-01 18:00:00');

-- 5. 插入示例Excel计划数据
INSERT INTO excel_plan (project_id, file_name, file_path, file_size, sheet_names, demander, upload_user_id) VALUES 
(1, 'FlowPlan功能需求清单.xlsx', '/uploads/excel/flowplan_requirements_20240301.xlsx', 245760, '["功能清单", "用户故事", "接口设计"]', '产品部', 5),
(2, '权限管理需求说明.xlsx', '/uploads/excel/permission_requirements_20240302.xlsx', 189440, '["权限模型", "角色定义", "功能矩阵"]', '产品部', 5),
(3, '移动端优化需求.xlsx', '/uploads/excel/mobile_optimization_20240303.xlsx', 156672, '["性能优化", "UI改进", "功能增强"]', '用户体验部', 6);

-- 6. 插入示例待办任务数据
INSERT INTO todo (project_id, title, description, status, priority, todo_type, assignee_id, reporter_id, due_date, estimated_hours) VALUES 
-- FlowPlan项目的待办任务
(1, '需求分析和整理', '分析产品需求文档，整理功能清单和用户故事', 'DONE', 'HIGH', 'COMMUNICATION', 5, 5, '2024-03-05 18:00:00', 16.0),
(1, '技术方案设计', '设计系统架构，选择技术栈，制定开发计划', 'DONE', 'HIGH', 'DOCUMENT', 2, 5, '2024-03-10 18:00:00', 24.0),
(1, '数据库设计', '设计数据库表结构，建立实体关系模型', 'DONE', 'HIGH', 'DATA_SOURCE', 9, 2, '2024-03-12 18:00:00', 12.0),
(1, '后端API开发', '开发Spring Boot后端服务，实现认证、项目管理、待办管理等API', 'IN_PROGRESS', 'HIGH', 'DEVELOP', 3, 2, '2024-03-25 18:00:00', 80.0),
(1, 'Flutter客户端开发', '开发Flutter移动端应用，实现用户界面和业务逻辑', 'IN_PROGRESS', 'HIGH', 'DEVELOP', 4, 2, '2024-03-30 18:00:00', 120.0),
(1, 'Excel处理功能', '实现Excel文件上传、解析和需求提取功能', 'TODO', 'HIGH', 'DEVELOP', 3, 5, '2024-03-28 18:00:00', 32.0),
(1, 'AI服务集成', '集成通义千问API，实现智能需求分析和文档生成', 'TODO', 'MEDIUM', 'DEVELOP', 3, 5, '2024-04-05 18:00:00', 24.0),
(1, '单元测试编写', '为后端服务编写单元测试，确保代码质量', 'TODO', 'MEDIUM', 'TEST', 7, 3, '2024-04-10 18:00:00', 40.0),
(1, '集成测试', '进行前后端集成测试，验证业务流程', 'TODO', 'HIGH', 'TEST', 8, 7, '2024-04-15 18:00:00', 32.0),
(1, 'UAT用户验收', '邀请用户进行验收测试，收集反馈意见', 'TODO', 'HIGH', 'UAT', 5, 5, '2024-04-20 18:00:00', 16.0),

-- 权限管理项目的待办任务
(2, '权限模型设计', '设计RBAC权限模型，定义用户、角色、权限关系', 'IN_PROGRESS', 'HIGH', 'DOCUMENT', 2, 5, '2024-03-20 18:00:00', 20.0),
(2, '组织架构设计', '设计多级组织架构，支持部门和岗位管理', 'TODO', 'HIGH', 'DOCUMENT', 2, 5, '2024-03-25 18:00:00', 16.0),
(2, '权限数据库设计', '设计权限相关的数据库表结构', 'TODO', 'HIGH', 'DATA_SOURCE', 9, 2, '2024-03-28 18:00:00', 12.0),

-- 移动端优化项目的待办任务
(3, '性能问题分析', '分析当前移动端应用的性能瓶颈', 'DONE', 'HIGH', 'COMMUNICATION', 4, 6, '2024-03-01 18:00:00', 8.0),
(3, '优化方案制定', '制定性能优化的具体方案和实施计划', 'DONE', 'HIGH', 'DOCUMENT', 4, 6, '2024-03-05 18:00:00', 12.0),
(3, '代码优化实施', '实施代码层面的性能优化', 'IN_PROGRESS', 'HIGH', 'DEVELOP', 4, 4, '2024-03-15 18:00:00', 40.0),
(3, '性能测试', '进行性能测试，验证优化效果', 'TODO', 'HIGH', 'TEST', 7, 4, '2024-03-18 18:00:00', 16.0);

-- 7. 插入Excel与待办的关联关系
INSERT INTO excel_todo_rel (excel_id, todo_id, relation_type) VALUES 
(1, 1, 'DERIVED'),
(1, 2, 'DERIVED'),
(1, 6, 'DERIVED'),
(1, 7, 'DERIVED'),
(2, 11, 'DERIVED'),
(2, 12, 'DERIVED'),
(2, 13, 'DERIVED'),
(3, 14, 'DERIVED'),
(3, 15, 'DERIVED'),
(3, 16, 'DERIVED'),
(3, 17, 'DERIVED');

-- 8. 插入示例笔记数据
INSERT INTO note (project_id, todo_id, title, content, note_type, tags, author_id, is_public) VALUES 
(1, 1, '需求分析会议纪要', '参会人员：产品经理、技术负责人、UI设计师
会议内容：
1. 确认核心功能范围
2. 讨论技术实现方案
3. 明确项目里程碑

决议：
- 采用Spring Boot + Flutter技术栈
- 分阶段迭代开发
- 每周进行进度review', 'MEETING', '需求分析,会议纪要,技术方案', 5, true),
(1, 4, '后端API设计规范', '# API设计规范

## 1. 接口命名
- 使用RESTful风格
- 动词使用HTTP方法表示
- 名词使用复数形式

## 2. 响应格式
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {}
}
```

## 3. 错误处理
- 统一错误码定义
- 提供清晰的错误信息
- 记录详细的错误日志', 'SOLUTION', 'API设计,后端开发,规范', 2, true),
(1, 5, 'Flutter状态管理方案', '# Flutter状态管理选型

经过调研和对比，决定使用Riverpod作为状态管理方案：

## 优势：
1. 类型安全
2. 测试友好
3. 编译时依赖检查
4. 良好的性能表现

## 实施计划：
1. 搭建基础Provider结构
2. 实现认证状态管理
3. 完善业务状态管理', 'SOLUTION', 'Flutter,状态管理,Riverpod', 4, true),
(2, 11, '权限设计思路', '# RBAC权限模型设计

## 核心概念：
- User（用户）
- Role（角色）
- Permission（权限）
- Resource（资源）

## 设计原则：
1. 最小权限原则
2. 职责分离
3. 权限继承
4. 动态权限检查

## 实现要点：
- 支持多级组织架构
- 权限可继承和覆盖
- 支持动态权限分配', 'SOLUTION', '权限管理,RBAC,设计思路', 2, true);

-- 9. 插入审计日志示例数据
INSERT INTO audit_log (operator_id, operation_type, resource_type, resource_id, old_value, new_value, ip_address, user_agent) VALUES 
(1, 'CREATE', 'PROJECT', 1, NULL, '{"name":"FlowPlan需求管理平台","status":"PLANNING"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'),
(5, 'UPDATE', 'PROJECT', 1, '{"status":"PLANNING"}', '{"status":"IN_PROGRESS"}', '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'),
(2, 'CREATE', 'TODO', 1, NULL, '{"title":"需求分析和整理","status":"TODO"}', '192.168.1.102', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'),
(5, 'UPDATE', 'TODO', 1, '{"status":"TODO"}', '{"status":"DONE"}', '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'),
(5, 'CREATE', 'EXCEL_PLAN', 1, NULL, '{"fileName":"FlowPlan功能需求清单.xlsx"}', '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36');