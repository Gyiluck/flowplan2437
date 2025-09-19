import '../../domain/entities/project.dart';

/**
 * 项目数据模型
 */
class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.projectName,
    super.description,
    required super.status,
    required super.priority,
    required super.creatorName,
    super.deadline,
    required super.createTime,
    required super.updateTime,
    super.todoStats,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as int,
      projectName: json['projectName'] as String,
      description: json['description'] as String?,
      status: ProjectStatus.values.firstWhere(
        (e) => e.code == json['status'],
        orElse: () => ProjectStatus.planning,
      ),
      priority: Priority.values.firstWhere(
        (e) => e.code == json['priority'],
        orElse: () => Priority.medium,
      ),
      creatorName: json['creatorName'] as String,
      deadline: json['deadline'] != null 
          ? DateTime.parse(json['deadline'] as String)
          : null,
      createTime: DateTime.parse(json['createTime'] as String),
      updateTime: DateTime.parse(json['updateTime'] as String),
      todoStats: json['todoStats'] != null
          ? TodoStatsModel.fromJson(json['todoStats'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectName': projectName,
      'description': description,
      'status': status.code,
      'priority': priority.code,
      'creatorName': creatorName,
      'deadline': deadline?.toIso8601String(),
      'createTime': createTime.toIso8601String(),
      'updateTime': updateTime.toIso8601String(),
      'todoStats': todoStats != null
          ? TodoStatsModel(
              total: todoStats!.total,
              completed: todoStats!.completed,
              inProgress: todoStats!.inProgress,
              todo: todoStats!.todo,
              blocked: todoStats!.blocked,
            ).toJson()
          : null,
    };
  }

  factory ProjectModel.fromEntity(Project project) {
    return ProjectModel(
      id: project.id,
      projectName: project.projectName,
      description: project.description,
      status: project.status,
      priority: project.priority,
      creatorName: project.creatorName,
      deadline: project.deadline,
      createTime: project.createTime,
      updateTime: project.updateTime,
      todoStats: project.todoStats,
    );
  }
}

/**
 * 项目创建请求模型
 */
class ProjectCreateRequest {
  final String projectName;
  final String? description;
  final Priority priority;
  final DateTime? deadline;

  const ProjectCreateRequest({
    required this.projectName,
    this.description,
    required this.priority,
    this.deadline,
  });

  factory ProjectCreateRequest.fromJson(Map<String, dynamic> json) {
    return ProjectCreateRequest(
      projectName: json['projectName'] as String,
      description: json['description'] as String?,
      priority: Priority.values.firstWhere(
        (e) => e.code == json['priority'],
        orElse: () => Priority.medium,
      ),
      deadline: json['deadline'] != null 
          ? DateTime.parse(json['deadline'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'projectName': projectName,
      'description': description,
      'priority': priority.code,
      'deadline': deadline?.toIso8601String(),
    };
  }
}

/**
 * 项目更新请求模型
 */
class ProjectUpdateRequest {
  final String? projectName;
  final String? description;
  final ProjectStatus? status;
  final Priority? priority;
  final DateTime? deadline;

  const ProjectUpdateRequest({
    this.projectName,
    this.description,
    this.status,
    this.priority,
    this.deadline,
  });

  factory ProjectUpdateRequest.fromJson(Map<String, dynamic> json) {
    return ProjectUpdateRequest(
      projectName: json['projectName'] as String?,
      description: json['description'] as String?,
      status: json['status'] != null
          ? ProjectStatus.values.firstWhere(
              (e) => e.code == json['status'],
              orElse: () => ProjectStatus.planning,
            )
          : null,
      priority: json['priority'] != null
          ? Priority.values.firstWhere(
              (e) => e.code == json['priority'],
              orElse: () => Priority.medium,
            )
          : null,
      deadline: json['deadline'] != null 
          ? DateTime.parse(json['deadline'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (projectName != null) 'projectName': projectName,
      if (description != null) 'description': description,
      if (status != null) 'status': status!.code,
      if (priority != null) 'priority': priority!.code,
      if (deadline != null) 'deadline': deadline!.toIso8601String(),
    };
  }
}

/**
 * 待办统计模型
 */
class TodoStatsModel extends TodoStats {
  const TodoStatsModel({
    required super.total,
    required super.completed,
    required super.inProgress,
    required super.todo,
    required super.blocked,
  });

  factory TodoStatsModel.fromJson(Map<String, dynamic> json) {
    return TodoStatsModel(
      total: json['total'] as int,
      completed: json['completed'] as int,
      inProgress: json['inProgress'] as int,
      todo: json['todo'] as int,
      blocked: json['blocked'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'completed': completed,
      'inProgress': inProgress,
      'todo': todo,
      'blocked': blocked,
    };
  }
}