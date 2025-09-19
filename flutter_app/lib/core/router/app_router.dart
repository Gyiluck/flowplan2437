import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/home/home_page.dart';
import '../../presentation/pages/project/project_list_page.dart';
import '../../presentation/pages/project/project_detail_page.dart';
import '../../presentation/pages/todo/todo_list_page.dart';
import '../../presentation/pages/excel/excel_page.dart';
import '../../presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * 应用路由配置
 */
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [
      // 认证相关路由
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      
      // 主页路由
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      
      // 项目相关路由
      GoRoute(
        path: '/projects',
        name: 'projects',
        builder: (context, state) => const ProjectListPage(),
        routes: [
          GoRoute(
            path: '/:projectId',
            name: 'project-detail',
            builder: (context, state) {
              final projectId = int.parse(state.pathParameters['projectId']!);
              return ProjectDetailPage(projectId: projectId);
            },
          ),
        ],
      ),
      
      // 待办任务路由
      GoRoute(
        path: '/todos',
        name: 'todos',
        builder: (context, state) => const TodoListPage(),
      ),
      
      // Excel功能路由
      GoRoute(
        path: '/excel',
        name: 'excel',
        builder: (context, state) => const ExcelPage(),
      ),
    ],
    
    // 路由重定向逻辑
    redirect: (context, state) {
      // 获取认证状态
      // 注意：在生产环境中需要使用 ProviderContainer 来获取状态
      final publicRoutes = ['/login', '/register'];
      
      // 如果是公开路由，直接通过
      if (publicRoutes.contains(state.fullPath)) {
        return null;
      }
      
      // TODO: 实现认证检查逻辑
      // final container = ProviderContainer();
      // final authState = container.read(authProvider);
      // if (!authState.isAuthenticated) {
      //   return '/login';
      // }
      
      return null;
    },
    
    // 错误页面
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              '页面未找到',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '路径: ${state.fullPath}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('返回首页'),
            ),
          ],
        ),
      ),
    ),
  );
}