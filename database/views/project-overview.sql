-- FlowPlan项目概览视图
-- 说明: 提供项目统计信息的视图

CREATE OR REPLACE VIEW project_overview AS
SELECT 
    p.id as project_id,
    p.project_name,
    p.status as project_status,
    p.priority as project_priority,
    u.username as creator_name,
    o.org_name as creator_org,
    p.deadline,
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
    ) as completion_percentage,
    p.create_time,
    p.update_time
FROM project p
LEFT JOIN sys_user u ON p.creator_id = u.id
LEFT JOIN sys_org o ON u.org_id = o.id
LEFT JOIN todo t ON p.id = t.project_id
GROUP BY p.id, p.project_name, p.status, p.priority, u.username, o.org_name, p.deadline, p.create_time, p.update_time;