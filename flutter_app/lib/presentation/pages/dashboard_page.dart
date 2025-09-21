import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/platform/adaptive_navigation.dart';
import 'home/home_page.dart';
import 'project/project_list_page.dart';
import 'todo/todo_list_page.dart';
import 'excel/excel_page.dart';

/// 仪表板页面，包含自适应导航
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  int _selectedIndex = 0;

  static final List<Widget> _pages = <Widget>[
    const HomePage(),
    const ProjectListPage(),
    const TodoListPage(),
    const ExcelPage(),
  ];

  static final List<Widget> _sidebarDestinations = <Widget>[
    const ListTile(
      leading: Icon(Icons.home),
      title: Text('首页'),
    ),
    const ListTile(
      leading: Icon(Icons.folder),
      title: Text('项目'),
    ),
    const ListTile(
      leading: Icon(Icons.assignment),
      title: Text('待办'),
    ),
    const ListTile(
      leading: Icon(Icons.upload_file),
      title: Text('Excel'),
    ),
  ];

  static final List<NavigationDestination> _bottomDestinations =
      <NavigationDestination>[
    const NavigationDestination(
      icon: Icon(Icons.home),
      label: '首页',
    ),
    const NavigationDestination(
      icon: Icon(Icons.folder),
      label: '项目',
    ),
    const NavigationDestination(
      icon: Icon(Icons.assignment),
      label: '待办',
    ),
    const NavigationDestination(
      icon: Icon(Icons.upload_file),
      label: 'Excel',
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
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
      body: AdaptiveNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: _bottomDestinations,
        pages: _pages,
      ),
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
