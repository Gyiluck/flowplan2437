import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'config/theme.dart';
import 'router/app_router.dart';
import 'platform/platform_detector.dart'; // 添加平台检测导入
import 'router/app_router_web.dart'; // 添加Web路由导入

class FlowPlanApp extends ConsumerWidget {
  const FlowPlanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 根据平台类型选择路由配置
    final routerConfig = PlatformDetector.isWeb()
        ? AppRouterWeb.router // Web端使用专用路由
        : AppRouter.router; // 移动端/PC端使用通用路由

    return MaterialApp.router(
      title: 'FlowPlan',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: routerConfig,
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
