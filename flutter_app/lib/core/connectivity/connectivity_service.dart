import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// 网络连接状态服务
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  final StreamController<ConnectivityResult> _connectionStatusController =
      StreamController<ConnectivityResult>.broadcast();

  Stream<ConnectivityResult> get connectionStatus =>
      _connectionStatusController.stream;

  ConnectivityResult _connectionStatus = ConnectivityResult.none;
  ConnectivityResult get connectionStatusValue => _connectionStatus;

  bool get isOnline => _connectionStatus != ConnectivityResult.none;

  /// 初始化网络监听
  Future<void> initialize() async {
    // 监听网络状态变化
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);

    // 获取初始连接状态
    final connectivityResult = await _connectivity.checkConnectivity();
    _connectionStatus = connectivityResult;
    _connectionStatusController.add(_connectionStatus);
  }

  /// 更新连接状态
  void _updateConnectionStatus(ConnectivityResult result) {
    _connectionStatus = result;
    _connectionStatusController.add(_connectionStatus);
  }

  /// 检查当前连接状态
  Future<ConnectivityResult> checkConnection() async {
    final result = await _connectivity.checkConnectivity();
    _connectionStatus = result;
    return _connectionStatus;
  }

  /// 释放资源
  void dispose() {
    _connectionStatusController.close();
  }
}
