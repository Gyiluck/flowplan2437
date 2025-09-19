-- FlowPlan数据库触发器创建脚本
-- 版本: V003
-- 创建时间: 2024-03-20
-- 说明: 创建自动更新时间戳的触发器

-- 创建自动更新时间戳的函数
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.update_time = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 为需要自动更新时间戳的表创建触发器
CREATE TRIGGER update_sys_user_modtime 
    BEFORE UPDATE ON sys_user 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_project_modtime 
    BEFORE UPDATE ON project 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_todo_modtime 
    BEFORE UPDATE ON todo 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_excel_plan_modtime 
    BEFORE UPDATE ON excel_plan 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_note_modtime 
    BEFORE UPDATE ON note 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();