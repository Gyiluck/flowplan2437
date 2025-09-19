# FlowPlan 端到端集成测试文档

## 测试环境要求

### 后端环境
- Java 17+
- Spring Boot 3.2.x
- PostgreSQL 15+
- Redis 6+

### 前端环境
- Flutter 3.22.x
- Dart 3.4.x

### Docker环境
- Docker Desktop
- Docker Compose v2

## 测试场景

### 1. 环境启动测试
**目标**: 验证完整的Docker容器化环境能够正常启动

**步骤**:
1. 运行 `docker-compose up -d`
2. 验证数据库容器启动成功
3. 验证后端服务启动成功
4. 验证前端应用构建成功
5. 检查所有服务的健康状态

**预期结果**:
- 所有容器状态为 `running`
- 后端API响应正常 (GET /actuator/health)
- 数据库连接正常
- 前端应用可以正常访问

### 2. 用户认证流程测试
**目标**: 验证完整的用户认证流程

**步骤**:
1. 前端发起登录请求
2. 后端验证用户凭据
3. 生成JWT Token
4. 前端存储Token
5. 使用Token访问保护资源

**API测试**:
```bash
# 登录测试
POST /api/auth/login
{
  "username": "admin",
  "password": "admin123"
}

# 验证Token
GET /api/auth/me
Authorization: Bearer {token}

# 刷新Token
POST /api/auth/refresh
Authorization: Bearer {token}
```

### 3. 项目管理流程测试
**目标**: 验证项目CRUD操作的完整流程

**步骤**:
1. 创建新项目
2. 查询项目列表
3. 更新项目信息
4. 删除项目

**API测试**:
```bash
# 创建项目
POST /api/projects
{
  "projectName": "测试项目",
  "description": "集成测试项目",
  "priority": "HIGH"
}

# 查询项目列表
GET /api/projects?page=0&size=10

# 更新项目
PUT /api/projects/{id}
{
  "projectName": "更新后的项目名称",
  "status": "IN_PROGRESS"
}

# 删除项目
DELETE /api/projects/{id}
```

### 4. 待办任务管理流程测试
**目标**: 验证待办任务的完整生命周期

**步骤**:
1. 创建待办任务
2. 查询任务列表
3. 更新任务状态
4. 分配任务
5. 完成任务

**API测试**:
```bash
# 创建待办任务
POST /api/todos
{
  "title": "测试任务",
  "description": "集成测试任务",
  "priority": "HIGH",
  "todoType": "DEVELOP",
  "projectId": 1
}

# 更新任务状态
PUT /api/todos/{id}/status
{
  "status": "IN_PROGRESS"
}

# 分配任务
PUT /api/todos/{id}/assign
{
  "assigneeId": 1
}
```

### 5. Excel功能集成测试
**目标**: 验证Excel文件上传和解析功能

**步骤**:
1. 上传Excel文件
2. 解析Excel内容
3. 生成待办任务建议
4. 批量创建任务

**API测试**:
```bash
# 上传Excel文件
POST /api/excel/upload
Content-Type: multipart/form-data
file: [Excel文件]

# 解析Excel
GET /api/excel/{id}/parse

# 生成任务建议
POST /api/excel/{id}/generate-suggestions
```

### 6. AI服务集成测试
**目标**: 验证AI服务的需求分析和文档生成功能

**步骤**:
1. 发送需求文本进行分析
2. 生成功能设计文档
3. 生成测试用例
4. 获取智能建议

**API测试**:
```bash
# 需求分析
POST /api/ai/analyze-requirement
{
  "requirementText": "用户希望能够快速登录系统..."
}

# 生成功能设计文档
POST /api/ai/generate-function-spec
{
  "requirement": "用户登录功能需求..."
}

# 获取智能建议
POST /api/ai/smart-suggestions
{
  "projectContext": "电商平台项目..."
}
```

### 7. 数据库集成测试
**目标**: 验证数据库操作的完整性和一致性

**测试内容**:
1. 数据库连接
2. 表结构验证
3. 初始数据验证
4. 事务完整性
5. 外键约束

**SQL验证**:
```sql
-- 验证表结构
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public';

-- 验证初始数据
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM projects;
SELECT COUNT(*) FROM todos;

-- 验证外键约束
SELECT constraint_name, table_name, column_name, foreign_table_name, foreign_column_name
FROM information_schema.key_column_usage
WHERE constraint_schema = 'public';
```

## 测试执行

### 自动化测试脚本

#### 1. 环境启动脚本 (start-test-env.sh)
```bash
#!/bin/bash
echo "启动测试环境..."
docker-compose -f docker-compose.test.yml up -d

echo "等待服务启动..."
sleep 30

echo "检查服务状态..."
docker-compose -f docker-compose.test.yml ps

echo "测试后端API健康状态..."
curl -f http://localhost:8080/actuator/health || exit 1

echo "测试数据库连接..."
docker exec flowplan-db pg_isready -U flowplan || exit 1

echo "环境启动完成！"
```

#### 2. API测试脚本 (run-api-tests.sh)
```bash
#!/bin/bash
echo "执行API集成测试..."

# 设置基础URL
BASE_URL="http://localhost:8080/api"

# 登录获取Token
echo "测试用户登录..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}')

TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.data.token')

if [ "$TOKEN" != "null" ]; then
  echo "✓ 登录成功"
else
  echo "✗ 登录失败"
  exit 1
fi

# 测试项目API
echo "测试项目管理API..."
curl -f -X GET "$BASE_URL/projects" \
  -H "Authorization: Bearer $TOKEN" || exit 1
echo "✓ 项目列表获取成功"

# 测试待办API
echo "测试待办管理API..."
curl -f -X GET "$BASE_URL/todos" \
  -H "Authorization: Bearer $TOKEN" || exit 1
echo "✓ 待办列表获取成功"

# 测试AI服务API
echo "测试AI服务API..."
curl -f -X GET "$BASE_URL/ai/status" || exit 1
echo "✓ AI服务状态获取成功"

echo "所有API测试通过！"
```

### 测试结果验证

#### 成功标准
1. 所有Docker容器正常运行
2. 数据库连接和初始化成功
3. 后端API响应正常，返回正确格式的数据
4. 前端应用能正常加载和交互
5. JWT认证流程完整可用
6. CRUD操作数据一致性正确
7. AI服务集成功能正常

#### 失败处理
1. 记录详细错误日志
2. 检查容器状态和日志
3. 验证配置文件正确性
4. 重启服务重新测试

## 性能测试

### 响应时间要求
- API响应时间 < 500ms
- 数据库查询时间 < 100ms
- 页面加载时间 < 2s

### 并发测试
- 支持至少50个并发用户
- 数据库连接池正常工作
- 内存使用稳定

## 测试报告

### 测试执行记录
- [ ] 环境启动测试
- [ ] 用户认证流程测试
- [ ] 项目管理流程测试
- [ ] 待办任务管理流程测试
- [ ] Excel功能集成测试
- [ ] AI服务集成测试
- [ ] 数据库集成测试

### 问题记录
| 测试项目 | 状态 | 问题描述 | 解决方案 |
|---------|------|----------|----------|
|         |      |          |          |

### 测试结论
- 整体集成测试: ⬜ 通过 / ⬜ 失败
- 核心功能可用性: ⬜ 良好 / ⬜ 一般 / ⬜ 较差
- 推荐发布: ⬜ 是 / ⬜ 否

---

**测试执行者**: FlowPlan团队  
**测试日期**: $(date)  
**测试环境**: Docker + Local Development  
**版本**: v1.0.0