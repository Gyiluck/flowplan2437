import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/user_model.dart';

part 'auth_api_service.g.dart';

/**
 * 认证API服务
 */
@RestApi()
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String baseUrl}) = _AuthApiService;

  /// 用户登录
  @POST('/auth/login')
  Future<ApiResponse<LoginResponseModel>> login(
    @Body() Map<String, dynamic> loginRequest,
  );

  /// 刷新令牌
  @POST('/auth/refresh')
  Future<ApiResponse<LoginResponseModel>> refreshToken();

  /// 用户登出
  @POST('/auth/logout')
  Future<ApiResponse<void>> logout();
}