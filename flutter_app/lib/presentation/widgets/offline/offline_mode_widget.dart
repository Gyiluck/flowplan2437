import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../providers/offline_mode_provider.dart';
import '../../../core/offline/offline_mode_manager.dart';
import '../../../core/sync/data_sync_service.dart';

/// 离线模式状态显示Widget
class OfflineModeWidget extends ConsumerWidget {
  const OfflineModeWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineModeStatus = ref.watch(offlineModeStatusProvider);
    final connectivityStatus = ref.watch(connectivityStatusProvider);
    final syncStatus = ref.watch(dataSyncStatusProvider);
    final syncProgress = ref.watch(dataSyncProgressProvider);

    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '离线模式状态',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildStatusRow(
                '连接状态', _connectivityStatusText(connectivityStatus)),
            _buildStatusRow('离线模式', _offlineModeStatusText(offlineModeStatus)),
            _buildStatusRow('数据同步', _syncStatusText(syncStatus)),
            if (syncStatus is AsyncData<SyncStatus> &&
                syncStatus.value == SyncStatus.syncing)
              LinearProgressIndicator(value: syncProgress.asData?.value ?? 0),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(offlineModeNotifierProvider.notifier)
                        .forceOffline();
                  },
                  child: const Text('强制离线'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(offlineModeNotifierProvider.notifier)
                        .forceOnline();
                  },
                  child: const Text('强制在线'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    ref.read(offlineModeNotifierProvider.notifier).manualSync();
                  },
                  child: const Text('手动同步'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建状态行
  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  /// 获取网络连接状态文本
  String _connectivityStatusText(AsyncValue<ConnectivityResult> status) {
    if (status is AsyncData<ConnectivityResult>) {
      switch (status.value) {
        case ConnectivityResult.wifi:
          return 'WiFi';
        case ConnectivityResult.mobile:
          return '移动数据';
        case ConnectivityResult.none:
          return '无连接';
        default:
          return '未知';
      }
    }
    return '加载中...';
  }

  /// 获取离线模式状态文本
  String _offlineModeStatusText(AsyncValue<OfflineModeStatus> status) {
    if (status is AsyncData<OfflineModeStatus>) {
      switch (status.value) {
        case OfflineModeStatus.online:
          return '在线模式';
        case OfflineModeStatus.offline:
          return '离线模式';
        case OfflineModeStatus.syncing:
          return '同步中...';
        default:
          return '未知';
      }
    }
    return '加载中...';
  }

  /// 获取数据同步状态文本
  String _syncStatusText(AsyncValue<SyncStatus> status) {
    if (status is AsyncData<SyncStatus>) {
      switch (status.value) {
        case SyncStatus.idle:
          return '空闲';
        case SyncStatus.syncing:
          return '同步中...';
        case SyncStatus.completed:
          return '同步完成';
        case SyncStatus.failed:
          return '同步失败';
        default:
          return '未知';
      }
    }
    return '加载中...';
  }
}
