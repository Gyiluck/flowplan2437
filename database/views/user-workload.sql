-- FlowPlan用户工作负载视图
-- 说明: 提供用户工作负载统计信息的视图

CREATE OR REPLACE VIEW user_workload AS
SELECT 
    u.id as user_id,
    u.username,
    u.email,
    o.org_name,
    u.role,
    COUNT(t.id) as total_assigned_todos,
    COUNT(CASE WHEN t.status = 'TODO' THEN 1 END) as pending_todos,
    COUNT(CASE WHEN t.status = 'IN_PROGRESS' THEN 1 END) as active_todos,
    COUNT(CASE WHEN t.status = 'DONE' THEN 1 END) as completed_todos,
    COUNT(CASE WHEN t.status = 'BLOCKED' THEN 1 END) as blocked_todos,
    SUM(t.estimated_hours) as total_estimated_hours,
    SUM(t.actual_hours) as total_actual_hours,
    ROUND(
        CASE 
            WHEN COUNT(t.id) > 0 
            THEN (COUNT(CASE WHEN t.status = 'DONE' THEN 1 END) * 100.0 / COUNT(t.id))
            ELSE 0 
        END, 2
    ) as task_completion_rate
FROM sys_user u
LEFT JOIN sys_org o ON u.org_id = o.id
LEFT JOIN todo t ON u.id = t.assignee_id
WHERE u.is_active = true
GROUP BY u.id, u.username, u.email, o.org_name, u.role;