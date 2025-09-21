import 'package:flutter/material.dart';
import '../../../core/platform/platform_detector.dart';

/// 自适应导航栏组件，根据平台调整样式
class AdaptiveNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<Widget> destinations;
  final List<Widget> pages;

  const AdaptiveNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.pages,
  });

  @override
  Widget build(BuildContext context) {
    // 桌面和Web平台使用侧边栏导航
    if (PlatformDetector.isDesktop() || PlatformDetector.isWeb()) {
      return Row(
        children: [
          // 侧边栏导航
          _buildSidebarNavigation(context),
          // 内容区域
          Expanded(
            child: pages[selectedIndex],
          ),
        ],
      );
    } else {
      // 移动平台使用底部导航栏
      return Scaffold(
        body: pages[selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: destinations.cast<NavigationDestination>(),
        ),
      );
    }
  }

  Widget _buildSidebarNavigation(BuildContext context) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo区域
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.dashboard,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'FlowPlan',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                ),
              ],
            ),
          ),
          const Divider(),
          // 导航项
          Expanded(
            child: ListView.builder(
              itemCount: destinations.length,
              itemBuilder: (context, index) {
                return destinations[index];
              },
            ),
          ),
        ],
      ),
    );
  }
}
