import 'package:riverpod/riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../../core/offline/offline_mode_manager.dart';
import '../../core/connectivity/connectivity_service.dart';
import '../../core/sync/data_sync_service.dart';
import '../../data/database/app_database.dart';
import '../../data/datasources/remote/project_api_service.dart';
import '../../data/datasources/remote/auth_api_service.dart';
import '../../data/datasources/local/local_data_source.dart';
import '../../data/repositories/project_repository_impl.dart';

/// 离线模式状态Provider
final offlineModeStatusProvider = StreamProvider<OfflineModeStatus>((ref) {
  final manager = ref.watch(offlineModeManagerProvider);
  return manager.status;
});

/// 数据同步状态Provider
final dataSyncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final syncService = ref.watch(dataSyncServiceProvider);
  return syncService.syncStatus;
});

/// 数据同步进度Provider
final dataSyncProgressProvider = StreamProvider<double>((ref) {
  final syncService = ref.watch(dataSyncServiceProvider);
  return syncService.syncProgress;
});

/// 网络连接状态Provider
final connectivityStatusProvider = StreamProvider<ConnectivityResult>((ref) {
  final connectivityService = ref.watch(connectivityServiceProvider);
  return connectivityService.connectionStatus;
});

/// OfflineModeManager Provider
final offlineModeManagerProvider = Provider<OfflineModeManager>((ref) {
  return OfflineModeManager();
});

/// ConnectivityService Provider
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

/// DataSyncService Provider
final dataSyncServiceProvider = Provider<DataSyncService>((ref) {
  return DataSyncService();
});

/// AppDatabase Provider
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// LocalDataSource Provider
final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return LocalDataSource(database);
});

/// ProjectApiService Provider
final projectApiServiceProvider = Provider<ProjectApiService>((ref) {
  // 创建一个Dio实例，实际项目中应该使用配置好的Dio实例
  final dio = Dio();
  return ProjectApiService(dio);
});

/// AuthApiService Provider
final authApiServiceProvider = Provider<AuthApiService>((ref) {
  // 创建一个Dio实例，实际项目中应该使用配置好的Dio实例
  final dio = Dio();
  return AuthApiService(dio);
});

/// ProjectRepositoryImpl Provider
final projectRepositoryImplProvider = Provider<ProjectRepositoryImpl>((ref) {
  final apiService = ref.watch(projectApiServiceProvider);
  final localDataSource = ref.watch(localDataSourceProvider);
  final offlineModeManager = ref.watch(offlineModeManagerProvider);
  return ProjectRepositoryImpl(apiService, localDataSource, offlineModeManager);
});

/// 强制离线模式Provider
final forceOfflineModeProvider = StateProvider<bool>((ref) {
  return false;
});

/// 切换离线模式的Notifier
class OfflineModeNotifier extends StateNotifier<OfflineModeStatus> {
  final OfflineModeManager _offlineModeManager;
  final Ref _ref;

  OfflineModeNotifier(this._offlineModeManager, this._ref)
      : super(OfflineModeStatus.online) {
    // 监听离线模式状态变化
    _offlineModeManager.status.listen((status) {
      state = status;
    });
  }

  /// 强制切换到离线模式
  void forceOffline() {
    _offlineModeManager.forceOfflineMode();
  }

  /// 强制切换到在线模式
  void forceOnline() {
    _offlineModeManager.forceOnlineMode();
  }

  /// 手动触发数据同步
  Future<void> manualSync() async {
    await _offlineModeManager.manualSync();
  }
}

/// 离线模式Notifier Provider
final offlineModeNotifierProvider =
    StateNotifierProvider<OfflineModeNotifier, OfflineModeStatus>((ref) {
  final offlineModeManager = ref.watch(offlineModeManagerProvider);
  return OfflineModeNotifier(offlineModeManager, ref);
});
