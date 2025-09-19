import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

import '../models/user_model.dart';
import '../models/project_model.dart';
import '../models/todo_model.dart';

part 'app_database.g.dart';

@DataClassName('User')
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text()();
  TextColumn get email => text()();
  TextColumn get avatar => text().nullable()();
  TextColumn get role => text()();
  BoolColumn get isActive => boolean().withDefault(Constant(true))();
  DateTimeColumn get createTime =>
      dateTime().withDefault(Constant(DateTime.now()))();
  DateTimeColumn get updateTime =>
      dateTime().withDefault(Constant(DateTime.now()))();
}

@DataClassName('Project')
class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get projectName => text()();
  TextColumn get description => text().nullable()();
  TextColumn get status => text()();
  IntColumn get ownerId => integer()();
  DateTimeColumn get createTime =>
      dateTime().withDefault(Constant(DateTime.now()))();
  DateTimeColumn get updateTime =>
      dateTime().withDefault(Constant(DateTime.now()))();
}

@DataClassName('Todo')
class Todos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get status => text()();
  IntColumn get projectId => integer()();
  IntColumn get assigneeId => integer().nullable()();
  IntColumn get reporterId => integer()();
  IntColumn get estimatedHours => integer().nullable()();
  IntColumn get actualHours => integer().nullable()();
  DateTimeColumn get createTime =>
      dateTime().withDefault(Constant(DateTime.now()))();
  DateTimeColumn get updateTime =>
      dateTime().withDefault(Constant(DateTime.now()))();
  DateTimeColumn get dueDate => dateTime().nullable()();
}

@DriftDatabase(tables: [Users, Projects, Todos])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // 用户相关操作
  Future<List<User>> getAllUsers() => select(users).get();

  Future<User?> findUserById(int id) =>
      (select(users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<int> insertUser(Insertable<User> user) => into(users).insert(user);

  Future<bool> updateUser(Insertable<User> user) => update(users).replace(user);

  Future<int> deleteUser(int id) =>
      (delete(users)..where((u) => u.id.equals(id))).go();

  // 项目相关操作
  Future<List<Project>> getAllProjects() => select(projects).get();

  Future<Project?> findProjectById(int id) =>
      (select(projects)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertProject(Insertable<Project> project) =>
      into(projects).insert(project);

  Future<bool> updateProject(Insertable<Project> project) =>
      update(projects).replace(project);

  Future<int> deleteProject(int id) =>
      (delete(projects)..where((p) => p.id.equals(id))).go();

  // 待办相关操作
  Future<List<Todo>> getAllTodos() => select(todos).get();

  Future<Todo?> findTodoById(int id) =>
      (select(todos)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertTodo(Insertable<Todo> todo) => into(todos).insert(todo);

  Future<bool> updateTodo(Insertable<Todo> todo) => update(todos).replace(todo);

  Future<int> deleteTodo(int id) =>
      (delete(todos)..where((t) => t.id.equals(id))).go();

  // 根据项目ID获取待办事项
  Future<List<Todo>> getTodosByProjectId(int projectId) {
    return (select(todos)..where((t) => t.projectId.equals(projectId))).get();
  }

  // 根据分配人ID获取待办事项
  Future<List<Todo>> getTodosByAssigneeId(int assigneeId) {
    return (select(todos)..where((t) => t.assigneeId.equals(assigneeId))).get();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'flowplan.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
