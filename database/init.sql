-- FlowPlan数据库初始化脚本
-- 创建数据库和用户(如果不存在)

-- 创建数据库
CREATE DATABASE flowplan;

-- 创建用户
CREATE USER flowplan_user WITH PASSWORD 'flowplan_pass';

-- 授权
GRANT ALL PRIVILEGES ON DATABASE flowplan TO flowplan_user;

-- 连接到flowplan数据库
\c flowplan;

-- 授予schema权限
GRANT ALL ON SCHEMA public TO flowplan_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO flowplan_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO flowplan_user;