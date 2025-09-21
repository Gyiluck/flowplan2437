import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/platform/adaptive_card.dart';
import '../../widgets/offline/offline_mode_widget.dart';
import '../../../core/platform/platform_detector.dart';

/// 主页页面
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FlowPlan'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'logout':
                  _handleLogout(context, ref);
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout),
                    const SizedBox(width: 8),
                    const Text('退出登录'),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      currentUser?.username.substring(0, 1).toUpperCase() ??
                          'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // 根据平台调整布局
          if (PlatformDetector.isDesktop() || PlatformDetector.isWeb()) {
            return _buildDesktopLayout(context, currentUser);
          } else {
            return _buildMobileLayout(context, currentUser);
          }
        },
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, dynamic currentUser) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 离线模式状态显示
          const OfflineModeWidget(),
          const SizedBox(height: 24),

          // 欢迎信息
          _buildWelcomeCard(context, currentUser),
          const SizedBox(height: 24),

          // 功能模块
          _buildQuickActions(context),
          const SizedBox(height: 24),

          // 统计概览
          _buildStatsOverview(context),
          const SizedBox(height: 24),

          // 最近项目
          _buildRecentProjects(context),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, dynamic currentUser) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 离线模式状态显示
          const OfflineModeWidget(),
          const SizedBox(height: 32),

          // 欢迎信息
          _buildWelcomeCard(context, currentUser),
          const SizedBox(height: 32),

          // 功能模块
          _buildQuickActions(context),
          const SizedBox(height: 32),

          // 统计概览
          _buildStatsOverview(context),
          const SizedBox(height: 32),

          // 最近项目
          _buildRecentProjects(context),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, dynamic currentUser) {
    return AdaptiveCard(
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.dashboard,
              color: Theme.of(context).primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '欢迎回来，${currentUser?.username ?? '用户'}！',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '今天是个开始新项目的好日子',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                // 桌面平台添加更多信息
                if (PlatformDetector.isDesktop() ||
                    PlatformDetector.isWeb()) ...[
                  const SizedBox(height: 8),
                  Text(
                    '当前时间: ${DateTime.now().toString().split('.')[0]}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                  ),
                ],
              ],
            ),
          ),
          // 桌面平台添加刷新按钮
          if (PlatformDetector.isDesktop() || PlatformDetector.isWeb())
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                // 刷新数据的逻辑
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('数据已刷新')),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {
        'icon': Icons.add_box,
        'title': '创建项目',
        'subtitle': '开始新的项目',
        'route': '/projects',
        'color': Colors.blue,
      },
      {
        'icon': Icons.list_alt,
        'title': '我的待办',
        'subtitle': '查看待办任务',
        'route': '/todos',
        'color': Colors.orange,
      },
      {
        'icon': Icons.upload_file,
        'title': 'Excel导入',
        'subtitle': '上传需求文件',
        'route': '/excel',
        'color': Colors.green,
      },
      {
        'icon': Icons.analytics,
        'title': '数据分析',
        'subtitle': '查看项目统计',
        'route': '/analytics',
        'color': Colors.purple,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '快速操作',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            // 桌面平台添加更多按钮
            if (PlatformDetector.isDesktop() || PlatformDetector.isWeb())
              TextButton(
                onPressed: () {
                  // 查看所有的逻辑
                },
                child: const Text('查看全部'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: PlatformDetector.isDesktop() ? 4 : 2,
            childAspectRatio: PlatformDetector.isDesktop() ? 1.5 : 1.2,
            crossAxisSpacing: PlatformDetector.isDesktop() ? 24 : 16,
            mainAxisSpacing: PlatformDetector.isDesktop() ? 24 : 16,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return AdaptiveCard(
              onTap: () => context.go(action['route'] as String),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: (action['color'] as Color).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      action['icon'] as IconData,
                      color: action['color'] as Color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    action['title'] as String,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    action['subtitle'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatsOverview(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '数据概览',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                '活跃项目',
                '5',
                Icons.folder,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '待办任务',
                '12',
                Icons.assignment,
                Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                '本周完成',
                '8',
                Icons.check_circle,
                Colors.green,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '总工时',
                '42h',
                Icons.schedule,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return AdaptiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentProjects(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '最近项目',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () => context.go('/projects'),
              child: const Text('查看全部'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return AdaptiveCard(
              onTap: () => context.go('/projects/${index + 1}'),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.folder,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                title: Text('项目名称 ${index + 1}'),
                subtitle: const Text('最后更新：2小时前'),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '进行中',
                    style: TextStyle(
                      color: Colors.green[700],
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _handleLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认退出'),
        content: const Text('您确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(authStateProvider.notifier).logout();
              context.go('/login');
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
}
