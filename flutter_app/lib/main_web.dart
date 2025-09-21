import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/app_web.dart'; // Web专用的应用组件
import 'core/app_initializer_web.dart'; // 使用Web专用的应用初始化器

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化本地存储（Web端）
  await Hive.initFlutter();

  runApp(
    ProviderScope(
      child: AppInitializerWeb(
        // 使用Web专用的应用初始化器
        child: FlowPlanWebApp(), // Web专用的应用组件
      ),
    ),
  );
}
