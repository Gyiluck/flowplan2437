-- FlowPlan近期任务视图
-- 说明: 提供近期到期任务的视图

CREATE OR REPLACE VIEW upcoming_todos AS
SELECT 
    t.id as todo_id,
    t.title,
    t.description,
    t.status,
    t.priority,
    t.todo_type,
    t.due_date,
    t.estimated_hours,
    p.project_name,
    p.id as project_id,
    u.username as assignee_name,
    u.email as assignee_email,
    o.org_name as assignee_org,
    CASE 
        WHEN t.due_date < NOW() THEN 'OVERDUE'
        WHEN t.due_date <= NOW() + INTERVAL '1 day' THEN 'TODAY'
        WHEN t.due_date <= NOW() + INTERVAL '7 days' THEN 'THIS_WEEK'
        ELSE 'FUTURE'
    END as due_category
FROM todo t
LEFT JOIN project p ON t.project_id = p.id
LEFT JOIN sys_user u ON t.assignee_id = u.id
LEFT JOIN sys_org o ON u.org_id = o.id
WHERE t.status IN ('TODO', 'IN_PROGRESS')
    AND t.due_date IS NOT NULL
    AND t.due_date <= NOW() + INTERVAL '7 days'
ORDER BY t.due_date ASC;