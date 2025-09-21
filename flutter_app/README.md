# FlowPlan 需求全生命周期智能管理平台

FlowPlan是一个支持多平台的需求管理平台，具有在线和离线功能。

## 平台支持

- **Web端**: 在线版本，仅支持在线功能
- **移动端/PC端**: 支持在线和离线功能

## 构建说明

### 自动构建（推荐）

运行 `build_all.bat` 脚本，根据提示选择要构建的平台：

```bash
build_all.bat
```

### 手动构建

#### Web端构建
```bash
# 使用Web专用配置构建
build_web.bat
```

#### 移动端/PC端构建
```bash
# 使用通用配置构建
build_mobile.bat
```

## 功能特性

### Web端（在线功能）
- 用户认证（需要网络连接）
- 项目管理
- 待办任务管理
- Excel数据处理

### 移动端/PC端（在线/离线功能）
- 用户认证（支持离线模式）
- 项目管理（支持离线访问）
- 待办任务管理（支持离线同步）
- Excel数据处理
- 离线数据存储
- 网络状态检测

## 技术栈

- Flutter 3.22+
- Riverpod 状态管理
- Go Router 路由管理
- Drift 数据库（移动端/PC端）
- Hive 本地存储
- Dio 网络请求
- Connectivity Plus 网络状态检测

## 开发环境

确保已安装：
- Flutter SDK 3.22+
- Dart SDK 3.0+
- Android Studio / VS Code
- Web浏览器（用于Web端开发）