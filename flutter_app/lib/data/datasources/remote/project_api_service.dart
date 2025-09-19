import 'package:dio/dio.dart';
import '../../models/user_model.dart';
import '../../models/project_model.dart';

/**
 * 项目API服务
 */
class ProjectApiService {
  final Dio _dio;
  final String _baseUrl;

  ProjectApiService(this._dio, {String? baseUrl}) 
      : _baseUrl = baseUrl ?? 'http://localhost:8080/api';

  /// 获取项目列表
  Future<ApiResponse<PaginatedResponse<ProjectModel>>> getProjects({
    int page = 0,
    int size = 10,
    String sortBy = 'createTime',
    String sortDir = 'desc',
    String? status,
    int? creatorId,
    String? keyword,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/projects',
        queryParameters: {
          'page': page,
          'size': size,
          'sortBy': sortBy,
          'sortDir': sortDir,
          if (status != null) 'status': status,
          if (creatorId != null) 'creatorId': creatorId,
          if (keyword != null) 'keyword': keyword,
        },
      );
      return ApiResponse.fromJson(
        response.data,
        (json) => PaginatedResponse.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => ProjectModel.fromJson(itemJson as Map<String, dynamic>),
        ),
      );
    } on DioException catch (e) {
      throw Exception('获取项目列表失败: ${e.message}');
    }
  }

  /// 获取项目详情
  Future<ApiResponse<ProjectModel>> getProject(int projectId) async {
    try {
      final response = await _dio.get('$_baseUrl/projects/$projectId');
      return ApiResponse.fromJson(
        response.data,
        (json) => ProjectModel.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw Exception('获取项目详情失败: ${e.message}');
    }
  }

  /// 创建项目
  Future<ApiResponse<ProjectModel>> createProject(
    ProjectCreateRequest request,
  ) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/projects',
        data: request.toJson(),
      );
      return ApiResponse.fromJson(
        response.data,
        (json) => ProjectModel.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw Exception('创建项目失败: ${e.message}');
    }
  }

  /// 更新项目
  Future<ApiResponse<ProjectModel>> updateProject(
    int projectId,
    ProjectUpdateRequest request,
  ) async {
    try {
      final response = await _dio.put(
        '$_baseUrl/projects/$projectId',
        data: request.toJson(),
      );
      return ApiResponse.fromJson(
        response.data,
        (json) => ProjectModel.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw Exception('更新项目失败: ${e.message}');
    }
  }

  /// 删除项目
  Future<ApiResponse<void>> deleteProject(int projectId) async {
    try {
      final response = await _dio.delete('$_baseUrl/projects/$projectId');
      return ApiResponse.fromJson(
        response.data,
        (json) => null,
      );
    } on DioException catch (e) {
      throw Exception('删除项目失败: ${e.message}');
    }
  }

  /// 获取即将到期的项目
  Future<ApiResponse<List<ProjectModel>>> getProjectsNearDeadline({
    int days = 7,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/projects/near-deadline',
        queryParameters: {'days': days},
      );
      return ApiResponse.fromJson(
        response.data,
        (json) => (json as List)
            .map((item) => ProjectModel.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      throw Exception('获取即将到期项目失败: ${e.message}');
    }
  }
}

/**
 * 分页响应模型
 */
class PaginatedResponse<T> {
  final List<T> content;
  final int totalElements;
  final int totalPages;
  final int number;
  final int size;

  const PaginatedResponse({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return PaginatedResponse(
      content: (json['content'] as List)
          .map((item) => fromJsonT(item))
          .toList(),
      totalElements: json['totalElements'] as int,
      totalPages: json['totalPages'] as int,
      number: json['number'] as int,
      size: json['size'] as int,
    );
  }
}