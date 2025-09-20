-- 验证表注释的查询
SELECT 
    tbl.relname AS table_name,
    descr.description AS table_comment
FROM pg_class tbl
LEFT JOIN pg_description descr ON descr.objoid = tbl.oid AND descr.objsubid = 0
WHERE tbl.relkind = 'r' AND tbl.relname IN (
    'sys_org', 'sys_user', 'project', 'excel_plan', 
    'todo', 'excel_todo_rel', 'note', 'audit_log'
)
ORDER BY tbl.relname;

-- 验证字段注释的查询
SELECT 
    tbl.relname AS table_name,
    col.attname AS column_name,
    descr.description AS column_comment
FROM pg_class tbl
INNER JOIN pg_attribute col ON col.attrelid = tbl.oid
LEFT JOIN pg_description descr ON descr.objoid = tbl.oid AND descr.objsubid = col.attnum
WHERE tbl.relkind = 'r' AND tbl.relname IN (
    'sys_org', 'sys_user', 'project', 'excel_plan', 
    'todo', 'excel_todo_rel', 'note', 'audit_log'
) AND col.attnum > 0
ORDER BY tbl.relname, col.attnum;