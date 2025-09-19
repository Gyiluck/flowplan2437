# FlowPlan API 接口文档

## 概述

FlowPlan API 提供完整的 RESTful 接口，支持用户认证、项目管理、任务管理、Excel处理和AI智能辅助等核心功能。所有API遵循统一的响应格式和错误处理机制。

## 目标读者

本文档面向前端开发工程师、API集成开发者、测试工程师以及需要了解API接口规范的团队成员。

## 基础信息

### API基础路径
- **开发环境**: `http://localhost:8080`
- **生产环境**: `https://api.flowplan.com`

### 认证方式
API使用JWT Bearer Token进行认证：
```http
Authorization: Bearer {token}
```

### 统一响应格式

#### 成功响应
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    // 响应数据
  },
  "timestamp": "2024-03-20T10:30:00Z"
}
```

#### 错误响应
```json
{
  "code": 400,
  "message": "请求参数错误",
  "data": null,
  "timestamp": "2024-03-20T10:30:00Z"
}
```

## 1. 认证管理 API

### 1.1 用户登录
```http
POST /auth/login
```

**请求参数**:
```json
{
  "username": "string",     // 用户名
  "password": "string"      // 密码
}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "userInfo": {
      "id": 1,
      "username": "admin",
      "email": "admin@flowplan.com",
      "role": "ADMIN",
      "orgName": "技术部"
    }
  }
}
```

### 1.2 刷新Token
```http
POST /auth/refresh
Authorization: Bearer {refreshToken}
```

### 1.3 用户登出
```http
POST /auth/logout
Authorization: Bearer {token}
```

### 1.4 Token验证
```http
GET /auth/validate
Authorization: Bearer {token}
```

## 2. 项目管理 API

### 2.1 创建项目
```http
POST /projects
Authorization: Bearer {token}
```

**请求参数**:
```json
{
  "projectName": "string",      // 项目名称(必填)
  "description": "string",      // 项目描述
  "status": "PLANNING",         // 项目状态
  "priority": "HIGH",           // 优先级
  "deadline": "2024-06-30T18:00:00Z"  // 截止时间
}
```

### 2.2 更新项目
```http
PUT /projects/{projectId}
Authorization: Bearer {token}
```

### 2.3 删除项目
```http
DELETE /projects/{projectId}
Authorization: Bearer {token}
```

### 2.4 获取项目详情
```http
GET /projects/{projectId}
```

### 2.5 分页查询项目
```http
GET /projects?status={status}&creatorId={creatorId}&keyword={keyword}&page={page}&size={size}
```

**查询参数**:
- `status`: 项目状态 (PLANNING/IN_PROGRESS/TESTING/COMPLETED/CANCELLED)
- `creatorId`: 创建人ID
- `keyword`: 关键词搜索
- `page`: 页码，从0开始，默认0
- `size`: 每页大小，默认10

### 2.6 获取我的项目
```http
GET /projects/my
Authorization: Bearer {token}
```

### 2.7 获取即将到期项目
```http
GET /projects/near-deadline
```

### 2.8 获取已过期项目
```http
GET /projects/overdue
```

## 3. 待办任务 API

### 3.1 创建待办
```http
POST /todos
Authorization: Bearer {token}
```

**请求参数**:
```json
{
  "projectId": 1,               // 项目ID(必填)
  "title": "string",            // 待办标题(必填)
  "description": "string",      // 待办描述
  "priority": "HIGH",           // 优先级
  "todoType": "DEVELOP",        // 任务类型
  "assigneeId": 2,              // 负责人ID
  "dueDate": "2024-03-25T18:00:00Z",  // 到期时间
  "estimatedHours": 8.0         // 预估工时
}
```

**任务类型枚举**:
- `COMMUNICATION`: 沟通
- `SCHEDULE`: 排期
- `DOCUMENT`: 文档
- `DATA_SOURCE`: 数据源
- `DEVELOP`: 开发
- `TEST`: 测试
- `UAT`: 用户验收测试
- `RELEASE`: 发布

### 3.2 更新待办
```http
PUT /todos/{todoId}
Authorization: Bearer {token}
```

### 3.3 更新待办状态
```http
PATCH /todos/{todoId}/status?status={status}
Authorization: Bearer {token}
```

**状态枚举**:
- `TODO`: 待办
- `IN_PROGRESS`: 进行中
- `DONE`: 已完成
- `BLOCKED`: 阻塞

### 3.4 删除待办
```http
DELETE /todos/{todoId}
Authorization: Bearer {token}
```

### 3.5 获取待办详情
```http
GET /todos/{todoId}
```

### 3.6 分页查询待办
```http
GET /todos?projectId={projectId}&status={status}&assigneeId={assigneeId}&todoType={todoType}&page={page}&size={size}
```

### 3.7 获取我的待办
```http
GET /todos/my
Authorization: Bearer {token}
```

### 3.8 获取项目待办
```http
GET /todos/project/{projectId}
```

## 4. Excel管理 API

### 4.1 上传Excel文件
```http
POST /excel/upload
Authorization: Bearer {token}
Content-Type: multipart/form-data
```

**表单参数**:
- `file`: Excel文件 (必填)
- `projectId`: 项目ID (必填)
- `demander`: 需求提供方
- `description`: 描述

### 4.2 解析Excel文件
```http
POST /excel/parse?excelPlanId={excelPlanId}
```

### 4.3 上传并解析Excel
```http
POST /excel/upload-and-parse
Authorization: Bearer {token}
Content-Type: multipart/form-data
```

### 4.4 获取Excel计划详情
```http
GET /excel/{excelPlanId}
```

### 4.5 分页查询Excel计划
```http
GET /excel?projectId={projectId}&uploadUserId={uploadUserId}&keyword={keyword}&page={page}&size={size}
```

### 4.6 获取项目Excel计划
```http
GET /excel/project/{projectId}
```

### 4.7 下载Excel文件
```http
GET /excel/{excelPlanId}/download
```

### 4.8 删除Excel计划
```http
DELETE /excel/{excelPlanId}
Authorization: Bearer {token}
```

## 5. AI智能 API

### 5.1 获取AI服务状态
```http
GET /api/ai/status
```

### 5.2 需求分析
```http
POST /api/ai/analyze-requirement
Authorization: Bearer {token}
```

**请求参数**:
```json
{
  "requirementText": "string"   // 需求文本内容
}
```

### 5.3 生成技术文档
```http
POST /api/ai/generate-document
Authorization: Bearer {token}
```

**请求参数**:
```json
{
  "requirement": "string",      // 需求描述
  "documentType": "string"      // 文档类型
}
```

### 5.4 生成测试用例
```http
POST /api/ai/generate-test-cases
Authorization: Bearer {token}
```

### 5.5 获取智能建议
```http
POST /api/ai/smart-suggestions
Authorization: Bearer {token}
```

**请求参数**:
```json
{
  "projectContext": "string"    // 项目上下文
}
```

### 5.6 生成待办任务建议
```http
POST /api/ai/generate-todo-suggestions
Authorization: Bearer {token}
```

**请求参数**:
```json
{
  "excelContent": "string"      // Excel内容
}
```

## 错误码说明

| 错误码 | 说明 | 处理建议 |
|--------|------|----------|
| 200 | 请求成功 | - |
| 400 | 请求参数错误 | 检查请求参数格式和必填项 |
| 401 | 未授权 | 检查Token是否有效 |
| 403 | 禁止访问 | 检查用户权限 |
| 404 | 资源不存在 | 检查资源ID是否正确 |
| 500 | 服务器内部错误 | 联系技术支持 |

## 分页响应格式

```json
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "content": [
      // 数据列表
    ],
    "totalElements": 100,        // 总记录数
    "totalPages": 10,            // 总页数
    "size": 10,                  // 每页大小
    "number": 0,                 // 当前页码
    "numberOfElements": 10,      // 当前页记录数
    "first": true,               // 是否首页
    "last": false                // 是否末页
  }
}
```

## 权限说明

| 角色 | 权限范围 |
|------|----------|
| **ADMIN** | 系统管理员，拥有所有权限 |
| **DEVELOPER** | 开发人员，可创建项目、上传Excel、管理待办 |
| **DEMANDER** | 需求方，可创建项目、上传Excel |
| **TESTER** | 测试人员，可查看项目、管理测试相关待办 |
| **DBA** | 数据库管理员，主要负责数据相关操作 |

## 使用示例

### 完整的用户操作流程

1. **用户登录**
```bash
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'
```

2. **创建项目**
```bash
curl -X POST http://localhost:8080/projects \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json" \
  -d '{"projectName":"测试项目","description":"这是一个测试项目","priority":"HIGH"}'
```

3. **上传Excel文件**
```bash
curl -X POST http://localhost:8080/excel/upload \
  -H "Authorization: Bearer {token}" \
  -F "file=@requirements.xlsx" \
  -F "projectId=1" \
  -F "demander=产品部"
```

4. **创建待办任务**
```bash
curl -X POST http://localhost:8080/todos \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json" \
  -d '{"projectId":1,"title":"开发用户登录功能","todoType":"DEVELOP","priority":"HIGH"}'
```

## 开发工具

### Swagger UI
访问 `http://localhost:8080/swagger-ui.html` 可查看交互式API文档

### Postman集合
提供完整的Postman API集合，包含所有接口的示例请求。

## 更新记录

| 版本 | 日期 | 修改内容 | 修改人 |
|------|------|----------|--------|
| v1.0.0 | 2024-03-20 | 初始版本，完整API接口文档 | API开发团队 |

---

**最后更新：** 2024年3月20日  
**文档状态：** 已发布