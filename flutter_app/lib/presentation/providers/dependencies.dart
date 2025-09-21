import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/datasources/remote/auth_api_service.dart';
import '../../data/datasources/remote/project_api_service.dart';
import '../../data/datasources/local/auth_local_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

/**
 * 全局依赖注入配置
 */

// ============ 网络层依赖 ============

/// Dio实例
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();

  // 基础配置
  // 注意：后端运行在8080端口，前端开发服务器通常运行在不同端口
  dio.options.baseUrl = 'http://localhost:8080/api'; // 后端API地址
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  dio.options.sendTimeout = const Duration(seconds: 30);

  // 响应数据适配器
  dio.options.responseType = ResponseType.json;

  // 请求拦截器
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      // 添加通用请求头
      options.headers['Content-Type'] = 'application/json';
      options.headers['Accept'] = 'application/json';

      // 从存储中获取token并添加到请求头
      try {
        final token = await ref.read(authLocalDataSourceProvider).getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (e) {
        // 静默处理token获取错误
        // 获取token失败: $e
      }

      // 发送请求: ${options.method} ${options.uri}
      handler.next(options);
    },
    onResponse: (response, handler) {
      // 响应拦截处理
      // 收到响应: ${response.statusCode} ${response.requestOptions.uri}
      handler.next(response);
    },
    onError: (error, handler) {
      // 错误拦截处理
      // 请求错误: ${error.message} ${error.response?.statusCode}

      if (error.response?.statusCode == 401) {
        // Token过期，清除本地认证数据
        ref.read(authLocalDataSourceProvider).clearAuthData();
      }
      handler.next(error);
    },
  ));

  return dio;
});

// ============ 数据源依赖 ============

/// 认证本地数据源
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final dataSource = AuthLocalDataSource();
  // 确保数据源初始化
  dataSource.initialize();
  return dataSource;
});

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
    // [DEBUG] $message
  }

  void info(String message) {
    // [INFO] $message
  }

  void warning(String message) {
    // [WARNING] $message
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    // [ERROR] $message
    if (error != null) {
      // Error: $error
    }
    if (stackTrace != null) {
      // StackTrace: $stackTrace
    }
  }
}
