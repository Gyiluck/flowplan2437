import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show File;
import 'dart:async' show FutureOr;

// 导入原生数据库支持
import 'package:drift/native.dart';

/// 数据库适配器工厂
class DatabaseAdapterFactory {
  /// 创建适合当前平台的数据库连接
  static Future<DatabaseConnection> createConnection() async {
    // 在所有平台上都使用原生数据库
    return _createNativeConnection();
  }

  /// 创建原生数据库连接
  static Future<DatabaseConnection> _createNativeConnection() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'flowplan.sqlite'));
    return DatabaseConnection(NativeDatabase.createInBackground(file));
  }
}
