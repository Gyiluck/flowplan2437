import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/datasources/remote/auth_api_service.dart';
import '../data/datasources/local/auth_local_data_source.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/auth_usecases.dart';

/**
 * Dio HTTP客户端Provider
 */
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  
  // 添加基础配置
  dio.options.baseUrl = 'http://localhost:8080/api';
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  
  // 添加请求拦截器
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // 自动添加Token到请求头
        final authLocalDataSource = ref.read(authLocalDataSourceProvider);
        final token = await authLocalDataSource.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        // 处理401错误，自动刷新Token
        if (error.response?.statusCode == 401) {
          try {
            final authRepository = ref.read(authRepositoryProvider);
            await authRepository.refreshToken();
            
            // 重新发起请求
            final response = await dio.fetch(error.requestOptions);
            return handler.resolve(response);
          } catch (e) {
            // 刷新失败，跳转到登录页
            final authRepository = ref.read(authRepositoryProvider);
            await authRepository.logout();
          }
        }
        handler.next(error);
      },
    ),
  );
  
  return dio;
});

/**
 * 安全存储Provider
 */
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
});

/**
 * 认证API服务Provider
 */
final authApiServiceProvider = Provider<AuthApiService>((ref) {
  final dio = ref.read(dioProvider);
  return AuthApiService(dio);
});

/**
 * 认证本地数据源Provider
 */
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final secureStorage = ref.read(secureStorageProvider);
  return AuthLocalDataSource(secureStorage);
});

/**
 * 认证仓储Provider
 */
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiService = ref.read(authApiServiceProvider);
  final localDataSource = ref.read(authLocalDataSourceProvider);
  return AuthRepositoryImpl(apiService, localDataSource);
});

/**
 * 登录用例Provider
 */
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final authRepository = ref.read(authRepositoryProvider);
  return LoginUseCase(authRepository);
});

/**
 * 登出用例Provider
 */
final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  final authRepository = ref.read(authRepositoryProvider);
  return LogoutUseCase(authRepository);
});

/**
 * 获取当前用户用例Provider
 */
final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  final authRepository = ref.read(authRepositoryProvider);
  return GetCurrentUserUseCase(authRepository);
});