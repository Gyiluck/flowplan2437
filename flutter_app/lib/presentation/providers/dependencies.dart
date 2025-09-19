import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/datasources/remote/auth_api_service.dart';
import '../../data/datasources/remote/project_api_service.dart';
import '../../data/datasources/local/auth_local_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/entities/user.dart';
import '../../data/models/user_model.dart';

/**
 * 全局依赖注入配置
 */

// ============ 网络层依赖 ============

/// Dio实例
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  
  // 基础配置
  dio.options.baseUrl = 'http://localhost:8080/api';
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  dio.options.sendTimeout = const Duration(seconds: 30);
  
  // 请求拦截器
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      // 添加通用请求头
      options.headers['Content-Type'] = 'application/json';
      options.headers['Accept'] = 'application/json';
      
      // 从存储中获取token并添加到请求头
      // TODO: 实现token获取逻辑
      // final token = ref.read(authLocalDataSourceProvider).getToken();
      // if (token != null) {
      //   options.headers['Authorization'] = 'Bearer $token';
      // }
      
      handler.next(options);
    },
    onResponse: (response, handler) {
      // 响应拦截处理
      handler.next(response);
    },
    onError: (error, handler) {
      // 错误拦截处理
      if (error.response?.statusCode == 401) {
        // Token过期，跳转到登录页
        // TODO: 实现自动跳转登录逻辑
      }
      handler.next(error);
    },
  ));
  
  return dio;
});

// ============ 数据源依赖 ============

/// 认证API服务
final authApiServiceProvider = Provider<AuthApiService>((ref) {
  final dio = ref.read(dioProvider);
  return AuthApiService(dio);
});

/// 项目API服务
final projectApiServiceProvider = Provider<ProjectApiService>((ref) {
  final dio = ref.read(dioProvider);
  return ProjectApiService(dio);
});

/// 认证本地数据源
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSource();
});

// ============ 仓储层依赖 ============

/// 认证仓储
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiService = ref.read(authApiServiceProvider);
  final localDataSource = ref.read(authLocalDataSourceProvider);
  return AuthRepositoryImpl(apiService, localDataSource);
});

// ============ 用例层依赖 ============

/// 认证用例
final authUseCasesProvider = Provider<AuthUseCases>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return AuthUseCases(repository);
});

/// 登录用例（重用AuthUseCases）
final loginUseCaseProvider = Provider<AuthUseCases>((ref) {
  return ref.read(authUseCasesProvider);
});

/// 登出用例（重用AuthUseCases）
final logoutUseCaseProvider = Provider<AuthUseCases>((ref) {
  return ref.read(authUseCasesProvider);
});

/// 获取当前用户用例（重用AuthUseCases）
final getCurrentUserUseCaseProvider = Provider<AuthUseCases>((ref) {
  return ref.read(authUseCasesProvider);
});

// ============ 配置依赖 ============

/// 应用配置
final appConfigProvider = Provider<AppConfig>((ref) {
  return const AppConfig(
    apiBaseUrl: 'http://localhost:8080/api',
    appName: 'FlowPlan',
    version: '1.0.0',
    environment: Environment.development,
  );
});

/// 应用配置类
class AppConfig {
  final String apiBaseUrl;
  final String appName;
  final String version;
  final Environment environment;
  
  const AppConfig({
    required this.apiBaseUrl,
    required this.appName,
    required this.version,
    required this.environment,
  });
}

/// 环境枚举
enum Environment {
  development,
  staging,
  production,
}

// ============ 工具类依赖 ============

/// 日志服务
final loggerProvider = Provider<Logger>((ref) {
  return Logger();
});

/// 简单日志类
class Logger {
  void debug(String message) {
    print('[DEBUG] $message');
  }
  
  void info(String message) {
    print('[INFO] $message');
  }
  
  void warning(String message) {
    print('[WARNING] $message');
  }
  
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    print('[ERROR] $message');
    if (error != null) {
      print('Error: $error');
    }
    if (stackTrace != null) {
      print('StackTrace: $stackTrace');
    }
  }
}