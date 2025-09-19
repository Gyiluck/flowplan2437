# Flutter 环境配置指南

## 当前状态

Flutter项目结构已经搭建完成，现在需要正确配置Flutter SDK环境。

## Flutter SDK 安装与配置

### 1. 下载 Flutter SDK

根据项目要求，您需要下载 **Flutter 3.22.0 或更新版本**。

**推荐下载地址：**
- 官方中国镜像：https://flutter.cn/docs/get-started/install/windows
- 直接下载链接：https://storage.flutter-io.cn/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.3-stable.zip

### 2. 解压并配置环境变量

1. **解压SDK**
   ```bash
   # 解压到合适位置，例如：
   C:\flutter
   ```

2. **配置环境变量**
   - 打开 "系统属性" > "高级" > "环境变量"
   - 在 "用户变量" 中找到 `Path`，添加：`C:\flutter\bin`
   - 或使用PowerShell命令：
   ```powershell
   [Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path", "User") + ";C:\flutter\bin", "User")
   ```

3. **配置中国镜像（可选但推荐）**
   ```powershell
   [Environment]::SetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", "https://storage.flutter-io.cn", "User")
   [Environment]::SetEnvironmentVariable("PUB_HOSTED_URL", "https://pub.flutter-io.cn", "User")
   ```

### 3. 验证安装

重新打开PowerShell并运行：
```bash
flutter --version
flutter doctor
```

期望输出类似：
```
Flutter 3.24.3 • channel stable
Framework • revision 2663184aa7 (2 weeks ago) • 2024-09-11 16:27:48 -0500
Engine • revision 36335019a8
Tools • Dart 3.5.3 • DevTools 2.37.3
```

### 4. 解决依赖问题

运行 `flutter doctor` 检查依赖，常见问题：

**Android工具链：**
```bash
# 如果需要Android开发，下载Android Studio
# https://developer.android.com/studio
```

**Windows开发：**
```bash
# 启用Windows开发
flutter config --enable-windows-desktop
```

**VS Code插件：**
- Flutter
- Dart

## 项目启动步骤

### 1. 安装依赖
```bash
cd e:\works\flowplan\flutter_app
flutter pub get
```

### 2. 生成代码（如果需要）
```bash
flutter packages pub run build_runner build
```

### 3. 启动项目
```bash
# 启动Web版本（推荐用于测试）
flutter run -d web-server --web-port 8081

# 启动Windows桌面版
flutter run -d windows

# 查看可用设备
flutter devices
```

## 项目结构说明

```
flutter_app/
├── lib/
│   ├── main.dart                    # 应用入口
│   ├── core/                        # 核心配置
│   │   ├── app.dart                # 应用配置
│   │   ├── config/theme.dart       # 主题配置
│   │   └── router/app_router.dart  # 路由配置
│   ├── data/                       # 数据层
│   │   ├── models/                 # 数据模型
│   │   ├── datasources/           # 数据源
│   │   └── repositories/          # 仓储实现
│   ├── domain/                     # 领域层
│   │   ├── entities/              # 实体类
│   │   ├── repositories/          # 仓储接口
│   │   └── usecases/              # 用例
│   └── presentation/              # 表现层
│       ├── pages/                 # 页面
│       ├── widgets/              # 组件
│       └── providers/            # 状态管理
├── pubspec.yaml                   # 依赖配置
└── assets/                       # 资源文件
```

## 核心功能页面

已创建的页面：
- ✅ **登录页面** (`lib/presentation/pages/auth/login_page.dart`)
- ✅ **主页** (`lib/presentation/pages/home/home_page.dart`)
- ✅ **项目列表** (`lib/presentation/pages/project/project_list_page.dart`)
- ✅ **项目详情** (`lib/presentation/pages/project/project_detail_page.dart`)
- ✅ **待办列表** (`lib/presentation/pages/todo/todo_list_page.dart`)

## 状态管理

使用 **Riverpod** 进行状态管理：
- `AuthStateProvider` - 认证状态管理
- `Dependencies` - 依赖注入配置
- Clean Architecture 模式实现

## 测试账号

默认测试账号（需要后端服务运行）：
- 用户名：`admin`
- 密码：`admin123`

## 下一步开发

1. **完善认证逻辑**
2. **实现项目管理功能**
3. **添加待办任务功能**
4. **集成Excel处理**
5. **添加数据可视化**

## 常见问题

### 1. Flutter命令不识别
确保已正确添加到PATH环境变量，重启PowerShell

### 2. 依赖下载慢
配置中国镜像环境变量

### 3. 代码生成错误
运行 `flutter packages pub run build_runner clean` 后重新生成

### 4. 热重载不工作
确保使用 `flutter run` 而不是直接运行编译后的程序