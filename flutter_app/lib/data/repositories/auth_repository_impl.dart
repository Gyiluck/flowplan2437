import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_api_service.dart';
import '../datasources/local/auth_local_data_source.dart';
import '../models/user_model.dart';
import '../models/api_response.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// 认证仓储实现类
class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl(this._apiService, this._localDataSource);

  @override
  Future<LoginResponse> login(LoginRequest request) async {
    try {
      // 首先检查网络连接状态
      final connectivityResult = await Connectivity().checkConnectivity();
      final isOnline =
          connectivityResult.contains(ConnectivityResult.none) == false;

      if (isOnline) {
        // 在线模式：尝试远程登录
        final response = await _apiService.login(request);

        if (response.success && response.data != null) {
          final loginData = response.data!;

          // 保存登录信息到本地
          await _localDataSource.saveLoginData(
            token: loginData.token,
            refreshToken: loginData.refreshToken,
            userInfo: loginData.user,
          );

          return loginData;
        } else {
          throw BusinessException(
            message: response.message,
            code: response.code,
          );
        }
      } else {
        // 离线模式：检查本地是否有存储的用户信息
        final storedToken = await _localDataSource.getToken();
        final storedUserInfo = await _localDataSource.getUserInfo();

        if (storedToken != null && storedUserInfo != null) {
          // 有本地存储的认证信息，构造登录响应
          final loginData = LoginResponse(
            token: storedToken,
            refreshToken: await _localDataSource.getRefreshToken() ?? '',
            tokenType: 'Bearer', // 默认token类型
            expiresIn: 3600, // 默认1小时过期
            user: storedUserInfo,
          );

          return loginData;
        } else {
          // 没有本地存储的认证信息，无法离线登录
          throw NetworkException(
            message: '无网络连接且无本地认证信息',
            originalError: Exception('Offline login failed'),
          );
        }
      }
    } catch (e) {
      if (e is BusinessException) rethrow;
      if (e is NetworkException) rethrow;
      throw NetworkException(
        message: '登录失败：${e.toString()}',
        originalError: e,
      );
    }
  }

  @override
  Future<LoginResponse> refreshToken() async {
    try {
      final response = await _apiService.refreshToken();

      if (response.success && response.data != null) {
        final loginData = response.data!;

        // 更新本地Token
        await _localDataSource.saveToken(loginData.token);

        return loginData;
      } else {
        throw BusinessException(
          message: response.message,
          code: response.code,
        );
      }
    } catch (e) {
      if (e is BusinessException) rethrow;
      throw NetworkException(
        message: 'Token刷新失败：${e.toString()}',
        originalError: e,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      // 先调用远程登出接口
      await _apiService.logout();
    } catch (e) {
      // 即使远程登出失败，也要清除本地数据
      // 远程登出失败：$e
    } finally {
      // 清除本地认证数据
      await _localDataSource.clearAuthData();
    }
  }

  @override
  Future<bool> validateToken() async {
    try {
      final response = await _apiService.validateToken();
      return response.success && (response.data ?? false);
    } catch (e) {
      return false;
    }
  }

  @override
  Future<UserInfo> getCurrentUser() async {
    try {
      // 首先检查网络连接状态
      final connectivityResult = await Connectivity().checkConnectivity();
      final isOnline =
          connectivityResult.contains(ConnectivityResult.none) == false;

      if (isOnline) {
        // 在线模式：从服务器获取用户信息
        final response = await _apiService.getCurrentUser();

        if (response.success && response.data != null) {
          final userInfo = response.data!;

          // 更新本地用户信息
          await _localDataSource.saveUserInfo(userInfo);

          return userInfo;
        } else {
          throw BusinessException(
            message: response.message,
            code: response.code,
          );
        }
      } else {
        // 离线模式：从本地存储获取用户信息
        final storedUserInfo = await _localDataSource.getUserInfo();

        if (storedUserInfo != null) {
          return storedUserInfo;
        } else {
          throw NetworkException(
            message: '无网络连接且无本地用户信息',
            originalError: Exception('Offline get current user failed'),
          );
        }
      }
    } catch (e) {
      if (e is BusinessException) rethrow;
      if (e is NetworkException) rethrow;
      throw NetworkException(
        message: '获取用户信息失败：${e.toString()}',
        originalError: e,
      );
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await _localDataSource.isLoggedIn();
  }

  @override
  Future<String?> getStoredToken() async {
    return await _localDataSource.getToken();
  }

  @override
  Future<UserInfo?> getStoredUserInfo() async {
    return await _localDataSource.getUserInfo();
  }

  @override
  Future<void> clearAuthData() async {
    await _localDataSource.clearAuthData();
  }

  /// 检查并刷新Token（如果需要的话）
  Future<bool> checkAndRefreshToken() async {
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) return false;

      final isTokenValid = await validateToken();
      if (isTokenValid) return true;

      // Token无效，尝试刷新
      final isExpiringSoon = await _localDataSource.isTokenExpiringSoon();
      if (isExpiringSoon) {
        await refreshToken();
        return true;
      }

      return false;
    } catch (e) {
      // 刷新失败，清除认证数据
      await clearAuthData();
      return false;
    }
  }
}
