import '../entities/project.dart';

/**
 * 项目仓储接口
 */
abstract class ProjectRepository {
  /// 获取项目列表
  Future<List<Project>> getProjects({
    int page = 0,
    int size = 10,
    ProjectStatus? status,
    int? creatorId,
    String? keyword,
  });
  
  /// 获取项目详情
  Future<Project> getProject(int projectId);
  
  /// 创建项目
  Future<Project> createProject(ProjectCreateRequest request);
  
  /// 更新项目
  Future<Project> updateProject(int projectId, ProjectUpdateRequest request);
  
  /// 删除项目
  Future<void> deleteProject(int projectId);
  
  /// 获取即将到期的项目
  Future<List<Project>> getProjectsNearDeadline(int days);
}

/**
 * 项目创建请求
 */
class ProjectCreateRequest {
  final String projectName;
  final String? description;
  final Priority priority;
  final DateTime? deadline;

  ProjectCreateRequest({
    required this.projectName,
    this.description,
    this.priority = Priority.medium,
    this.deadline,
  });
}

/**
 * 项目更新请求
 */
class ProjectUpdateRequest {
  final String? projectName;
  final String? description;
  final ProjectStatus? status;
  final Priority? priority;
  final DateTime? deadline;

  ProjectUpdateRequest({
    this.projectName,
    this.description,
    this.status,
    this.priority,
    this.deadline,
  });
}