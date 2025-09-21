import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// 内存数据库实现（用于所有平台）
class MemoryDatabase extends DatabaseConnection {
  MemoryDatabase() : super(_createDatabase());

  static DatabaseConnection _createDatabase() {
    // 在所有平台上都使用内存数据库
    return DatabaseConnection(NativeDatabase.memory());
  }
}
