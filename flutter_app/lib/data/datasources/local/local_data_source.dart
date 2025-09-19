import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../models/project_model.dart' as project_model;
import '../../models/todo_model.dart' as todo_model;
import '../../models/user_model.dart';

/// 本地数据源
class LocalDataSource {
  final AppDatabase _database;

  LocalDataSource(this._database);

  // ==================== 用户相关 ====================

  /// 获取所有用户
  Future<List<UserModel>> getAllUsers() async {
    final users = await _database.getAllUsers();
    return users.map((user) => _userFromDatabase(user)).toList();
  }

  /// 根据ID查找用户
  Future<UserModel?> findUserById(int id) async {
    final user = await _database.findUserById(id);
    return user != null ? _userFromDatabase(user) : null;
  }

  /// 保存用户
  Future<void> saveUser(UserModel user) async {
    final userCompanion = UsersCompanion(
      id: Value(user.id),
      username: Value(user.username),
      email: Value(user.email),
      role: Value(user.role),
      isActive: Value(user.isActive),
      createTime: Value(user.createTime),
      updateTime: Value(user.updateTime ?? DateTime.now()),
    );

    await _database.insertUser(userCompanion);
  }

  /// 删除用户
  Future<void> deleteUser(int id) async {
    await _database.deleteUser(id);
  }

  // ==================== 项目相关 ====================

  /// 获取所有项目
  Future<List<project_model.ProjectModel>> getAllProjects() async {
    final projects = await _database.getAllProjects();
    return projects.map((project) => _projectFromDatabase(project)).toList();
  }

  /// 根据ID查找项目
  Future<project_model.ProjectModel?> findProjectById(int id) async {
    final project = await _database.findProjectById(id);
    return project != null ? _projectFromDatabase(project) : null;
  }

  /// 保存项目
  Future<void> saveProject(project_model.ProjectModel project) async {
    final projectCompanion = ProjectsCompanion(
      id: Value(project.id),
      projectName: Value(project.projectName),
      description: Value(project.description),
      status: Value(project.status.code),
      ownerId: Value(project.creatorId),
      createTime: Value(project.createTime),
      updateTime: Value(project.updateTime ?? DateTime.now()),
    );

    await _database.insertProject(projectCompanion);
  }

  /// 删除项目
  Future<void> deleteProject(int id) async {
    await _database.deleteProject(id);
  }

  /// 根据创建者ID获取项目
  Future<List<project_model.ProjectModel>> getProjectsByCreatorId(
      int creatorId) async {
    final projects = await _database.getAllProjects();
    final filteredProjects =
        projects.where((project) => project.ownerId == creatorId).toList();
    return filteredProjects
        .map((project) => _projectFromDatabase(project))
        .toList();
  }

  // ==================== 待办事项相关 ====================

  /// 获取所有待办事项
  Future<List<todo_model.TodoModel>> getAllTodos() async {
    final todos = await _database.getAllTodos();
    return todos.map((todo) => _todoFromDatabase(todo)).toList();
  }

  /// 根据ID查找待办事项
  Future<todo_model.TodoModel?> findTodoById(int id) async {
    final todo = await _database.findTodoById(id);
    return todo != null ? _todoFromDatabase(todo) : null;
  }

  /// 保存待办事项
  Future<void> saveTodo(todo_model.TodoModel todo) async {
    final todoCompanion = TodosCompanion(
      id: Value(todo.id),
      title: Value(todo.title),
      description: Value(todo.description),
      status: Value(todo.status.code),
      projectId: Value(todo.projectId),
      assigneeId: Value(todo.assigneeId),
      reporterId: Value(todo.reporterId),
      estimatedHours: Value(todo.estimatedHours?.toInt()),
      actualHours: Value(todo.actualHours?.toInt()),
      createTime: Value(todo.createTime),
      updateTime: Value(todo.updateTime ?? DateTime.now()),
      dueDate: Value(todo.dueDate),
    );

    await _database.insertTodo(todoCompanion);
  }

  /// 删除待办事项
  Future<void> deleteTodo(int id) async {
    await _database.deleteTodo(id);
  }

  /// 根据项目ID获取待办事项
  Future<List<todo_model.TodoModel>> getTodosByProjectId(int projectId) async {
    final todos = await _database.getTodosByProjectId(projectId);
    return todos.map((todo) => _todoFromDatabase(todo)).toList();
  }

  /// 根据分配人ID获取待办事项
  Future<List<todo_model.TodoModel>> getTodosByAssigneeId(
      int assigneeId) async {
    final todos = await _database.getTodosByAssigneeId(assigneeId);
    return todos.map((todo) => _todoFromDatabase(todo)).toList();
  }

  // ==================== 转换方法 ====================

  /// 将数据库User转换为UserModel
  UserModel _userFromDatabase(User user) {
    return UserModel(
      id: user.id,
      username: user.username,
      email: user.email,
      role: user.role,
      isActive: user.isActive,
      createTime: user.createTime,
      updateTime: user.updateTime,
    );
  }

  /// 将数据库Project转换为ProjectModel
  project_model.ProjectModel _projectFromDatabase(Project project) {
    return project_model.ProjectModel(
      id: project.id,
      projectName: project.projectName,
      description: project.description,
      status: project_model.ProjectStatus.fromCode(project.status),
      priority: project_model.Priority.medium, // 数据库中没有优先级字段，使用默认值
      creatorId: project.ownerId,
      createTime: project.createTime,
      updateTime: project.updateTime,
    );
  }

  /// 将数据库Todo转换为TodoModel
  todo_model.TodoModel _todoFromDatabase(Todo todo) {
    return todo_model.TodoModel(
      id: todo.id,
      projectId: todo.projectId,
      title: todo.title,
      description: todo.description,
      status: todo_model.TodoStatus.fromCode(todo.status),
      priority: todo_model.Priority.medium, // 数据库中没有优先级字段，使用默认值
      todoType: todo_model.TodoType.develop, // 数据库中没有类型字段，使用默认值
      reporterId: todo.reporterId,
      assigneeId: todo.assigneeId,
      dueDate: todo.dueDate,
      estimatedHours: todo.estimatedHours?.toDouble(),
      actualHours: todo.actualHours?.toDouble(),
      createTime: todo.createTime,
      updateTime: todo.updateTime,
    );
  }
}
