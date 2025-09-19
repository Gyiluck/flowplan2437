# 离线/在线模式切换功能设计与实现

## 概述

FlowPlan应用支持离线和在线模式的无缝切换，确保用户在网络不稳定或无网络环境下仍能正常使用核心功能。该功能基于Drift + Hive混合存储方案实现，其中关系型数据使用Drift存储，配置和缓存数据使用Hive存储。

## 功能特性

### 1. 自动模式切换
- 自动检测网络连接状态
- 网络断开时自动切换到离线模式
- 网络恢复时自动切换到在线模式并触发数据同步

### 2. 数据持久化
- 使用Drift进行关系型数据本地存储
- 使用Hive进行配置和缓存数据存储
- 支持数据的增删改查操作

### 3. 数据同步机制
- 网络恢复时自动同步本地更改到服务器
- 支持手动触发数据同步
- 提供同步进度和状态反馈

### 4. 手动模式控制
- 支持用户强制切换到离线模式
- 支持用户强制切换到在线模式
- 提供模式切换状态显示

## 技术架构

### 核心组件

#### 1. ConnectivityService（网络连接服务）
- 监听网络连接状态变化
- 提供当前网络状态查询
- 发送网络状态变更通知

#### 2. OfflineModeManager（离线模式管理器）
- 管理应用的离线/在线模式状态
- 协调网络状态和数据同步
- 提供模式切换控制接口

#### 3. DataSyncService（数据同步服务）
- 处理离线数据与服务器数据的同步
- 提供同步进度和状态反馈
- 支持增量同步和全量同步

#### 4. LocalDataSource（本地数据源）
- 提供本地数据的访问接口
- 实现数据的增删改查操作
- 处理数据模型与数据库实体的转换

#### 5. AppDatabase（应用数据库）
- 基于Drift实现的关系型数据库
- 定义数据表结构和关系
- 提供类型安全的数据库操作

### 数据流图

```mermaid
graph TD
    A[用户操作] --> B[Repository层]
    B --> C{离线模式?}
    C -->|是| D[LocalDataSource]
    C -->|否| E[Remote API]
    D --> F[AppDatabase]
    E --> G[服务器]
    G --> H[数据同步服务]
    H --> F
    I[网络状态监听] --> J[ConnectivityService]
    J --> K[OfflineModeManager]
    K --> L[模式状态更新]
```

## 实现细节

### 1. 网络状态监听

ConnectivityService负责监听设备的网络连接状态：

```dart
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<ConnectivityResult> _connectionStatusController = 
      StreamController<ConnectivityResult>.broadcast();
  
  Stream<ConnectivityResult> get connectionStatus => _connectionStatusController.stream;
  bool get isOnline => _connectionStatus != ConnectivityResult.none;

  Future<void> initialize() async {
    // 监听网络状态变化
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    
    // 获取初始连接状态
    final connectivityResult = await _connectivity.checkConnectivity();
    _connectionStatus = connectivityResult;
    _connectionStatusController.add(_connectionStatus);
  }
}
```

### 2. 离线模式管理

OfflineModeManager管理应用的离线/在线模式：

```dart
class OfflineModeManager {
  final StreamController<OfflineModeStatus> _statusController = 
      StreamController<OfflineModeStatus>.broadcast();
  
  Stream<OfflineModeStatus> get status => _statusController.stream;
  OfflineModeStatus get currentStatus => _currentStatus;

  void _onConnectivityChanged(ConnectivityResult result) {
    if (_forceOfflineMode) return;

    if (result == ConnectivityResult.none) {
      // 网络断开，切换到离线模式
      _updateStatus(OfflineModeStatus.offline);
    } else {
      // 网络连接，切换到在线模式并尝试同步数据
      _updateStatus(OfflineModeStatus.syncing);
      _dataSyncService.syncAllData();
    }
  }
}
```

### 3. 数据同步机制

DataSyncService处理数据同步逻辑：

```dart
class DataSyncService {
  final StreamController<SyncStatus> _syncStatusController = 
      StreamController<SyncStatus>.broadcast();
  
  Stream<SyncStatus> get syncStatus => _syncStatusController.stream;

  Future<void> syncAllData() async {
    _updateStatus(SyncStatus.syncing);
    _updateProgress(0.0);

    try {
      // 1. 同步用户数据
      await _syncUsers();
      _updateProgress(0.2);

      // 2. 同步项目数据
      await _syncProjects();
      _updateProgress(0.5);

      // 3. 同步待办事项数据
      await _syncTodos();
      _updateProgress(0.8);

      // 4. 清理已同步的数据
      await _cleanupSyncedData();
      _updateProgress(1.0);

      _updateStatus(SyncStatus.completed);
    } catch (e) {
      _updateStatus(SyncStatus.failed);
    }
  }
}
```

### 4. 本地数据存储

LocalDataSource提供本地数据访问接口：

```dart
class LocalDataSource {
  final AppDatabase _database;

  /// 保存项目
  Future<void> saveProject(ProjectModel project) async {
    final projectCompanion = ProjectsCompanion(
      id: Value(project.id),
      projectName: Value(project.projectName),
      description: Value(project.description),
      status: Value(project.status.code),
      ownerId: Value(project.creatorId),
      createTime: Value(project.createTime),
      updateTime: Value(project.updateTime ?? DateTime.now()),
    );
    
    await _database.insertProject(projectCompanion);
  }

  /// 获取所有项目
  Future<List<ProjectModel>> getAllProjects() async {
    final projects = await _database.getAllProjects();
    return projects.map((project) => _projectFromDatabase(project)).toList();
  }
}
```

## 使用示例

### 1. 在Repository中使用

```dart
class ProjectRepositoryImpl implements ProjectRepository {
  @override
  Future<ProjectModel> getProject(int projectId) async {
    try {
      // 检查当前是否为离线模式
      if (_offlineModeManager.currentStatus == OfflineModeStatus.offline) {
        // 离线模式下从本地数据源获取项目
        final localProject = await _localDataSource.findProjectById(projectId);
        if (localProject != null) {
          return localProject;
        } else {
          throw Exception('项目不存在');
        }
      }

      // 在线模式下从远程API获取项目
      final response = await _apiService.getProject(projectId);
      
      if (response.success && response.data != null) {
        final project = response.data!;
        
        // 同步到本地数据源
        await _localDataSource.saveProject(project);
        
        return project;
      } else {
        // 如果远程获取失败，尝试从本地数据源获取
        final localProject = await _localDataSource.findProjectById(projectId);
        if (localProject != null) {
          return localProject;
        } else {
          throw Exception(response.message);
        }
      }
    } catch (e) {
      // 出现异常时，尝试从本地数据源获取
      final localProject = await _localDataSource.findProjectById(projectId);
      if (localProject != null) {
        return localProject;
      } else {
        throw Exception('获取项目详情失败: ${e.toString()}');
      }
    }
  }
}
```

### 2. 在UI中使用

```dart
class OfflineModeWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineModeStatus = ref.watch(offlineModeStatusProvider);
    final connectivityStatus = ref.watch(connectivityStatusProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('离线模式状态', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildStatusRow('连接状态', _connectivityStatusText(connectivityStatus)),
            _buildStatusRow('离线模式', _offlineModeStatusText(offlineModeStatus)),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    ref.read(offlineModeNotifierProvider.notifier).forceOffline();
                  },
                  child: const Text('强制离线'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(offlineModeNotifierProvider.notifier).forceOnline();
                  },
                  child: const Text('强制在线'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

## 状态管理

### 离线模式状态

```dart
enum OfflineModeStatus {
  online,    // 在线模式
  offline,   // 离线模式
  syncing    // 同步中
}
```

### 数据同步状态

```dart
enum SyncStatus {
  idle,      // 空闲
  syncing,   // 同步中
  completed, // 同步完成
  failed     // 同步失败
}
```

## 依赖注入

使用Riverpod进行依赖注入和状态管理：

```dart
/// OfflineModeManager Provider
final offlineModeManagerProvider = Provider<OfflineModeManager>((ref) {
  return OfflineModeManager();
});

/// ConnectivityService Provider
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

/// 离线模式状态Provider
final offlineModeStatusProvider = StreamProvider<OfflineModeStatus>((ref) {
  final manager = ref.watch(offlineModeManagerProvider);
  return manager.status;
});
```

## 测试策略

### 1. 单元测试
- 测试各服务类的核心逻辑
- 验证数据转换的正确性
- 测试异常处理逻辑

### 2. 集成测试
- 测试网络状态变化的响应
- 验证数据同步的完整流程
- 测试离线/在线模式切换

### 3. UI测试
- 测试离线模式下的UI显示
- 验证模式切换按钮的功能
- 测试数据同步进度显示

## 性能优化

### 1. 数据库优化
- 使用索引提高查询性能
- 合理设计表结构减少冗余
- 批量操作减少数据库访问次数

### 2. 网络优化
- 实现增量数据同步
- 使用数据压缩减少传输量
- 合理设置同步频率避免频繁请求

### 3. 内存优化
- 及时释放不需要的资源
- 使用懒加载减少内存占用
- 合理使用缓存避免重复计算

## 未来改进

### 1. 增强同步机制
- 实现冲突解决策略
- 支持部分数据同步
- 添加同步队列管理

### 2. 丰富离线功能
- 支持更多离线操作
- 提供离线数据编辑能力
- 增强离线数据查询功能

### 3. 用户体验优化
- 提供更详细的同步状态反馈
- 添加同步失败的重试机制
- 优化模式切换的动画效果

## 总结

离线/在线模式切换功能为FlowPlan应用提供了在网络不稳定环境下的可靠使用体验。通过合理的架构设计和实现，确保了数据的一致性和用户的操作流畅性。该功能的实现充分考虑了性能、可维护性和扩展性，为后续功能的开发奠定了良好的基础。