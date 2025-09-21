import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'offline/offline_mode_manager.dart';
import 'connectivity/connectivity_service.dart';
import 'sync/data_sync_service.dart';
import '../data/database/app_database.dart';
import '../presentation/providers/dependencies.dart';
import '../presentation/providers/auth_provider.dart';

/// 应用初始化器
class AppInitializer extends ConsumerStatefulWidget {
  final Widget child;

  const AppInitializer({super.key, required this.child});

  @override
  ConsumerState<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends ConsumerState<AppInitializer> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // 初始化数据库
      final database = AppDatabase();

      // 初始化网络连接服务
      final connectivityService = ConnectivityService();
      await connectivityService.initialize();

      // 使用依赖注入获取API服务
      final authApiService = ref.read(authApiServiceProvider);
      final projectApiService = ref.read(projectApiServiceProvider);

      // 初始化数据同步服务
      final dataSyncService = DataSyncService();
      await dataSyncService.initialize(
        database: database,
        projectApiService: projectApiService,
        authApiService: authApiService,
        connectivityService: connectivityService,
      );

      // 初始化离线模式管理器
      final offlineModeManager = OfflineModeManager();
      await offlineModeManager.initialize(
        database: database,
        connectivityService: connectivityService,
        dataSyncService: dataSyncService,
      );

      // 检查认证状态（包括离线状态）
      await ref.read(authStateProvider.notifier).checkAuthStatus();

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      // 处理初始化错误
      debugPrint('应用初始化失败: $e');
      // 即使初始化失败，我们也允许应用继续运行（离线模式）
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return widget.child;
  }
}
