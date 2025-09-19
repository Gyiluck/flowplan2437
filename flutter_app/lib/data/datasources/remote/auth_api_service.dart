import 'package:dio/dio.dart';
import '../../models/user_model.dart';

/**
 * 认证API服务
 */
class AuthApiService {
  final Dio _dio;
  final String _baseUrl;

  AuthApiService(this._dio, {String? baseUrl}) 
      : _baseUrl = baseUrl ?? 'http://localhost:8080/api';

  /// 用户登录
  Future<ApiResponse<LoginResponseModel>> login(
    Map<String, dynamic> loginRequest,
  ) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/auth/login',
        data: loginRequest,
      );
      return ApiResponse.fromJson(
        response.data,
        (json) => LoginResponseModel.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw Exception('登录失败: ${e.message}');
    }
  }

  /// 刷新令牌
  Future<ApiResponse<LoginResponseModel>> refreshToken() async {
    try {
      final response = await _dio.post('$_baseUrl/auth/refresh');
      return ApiResponse.fromJson(
        response.data,
        (json) => LoginResponseModel.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw Exception('刷新令牌失败: ${e.message}');
    }
  }

  /// 用户登出
  Future<ApiResponse<void>> logout() async {
    try {
      final response = await _dio.post('$_baseUrl/auth/logout');
      return ApiResponse.fromJson(
        response.data,
        (json) => null,
      );
    } on DioException catch (e) {
      throw Exception('登出失败: ${e.message}');
    }
  }
}