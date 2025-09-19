import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_api_service.dart';
import '../datasources/local/auth_local_data_source.dart';
import '../models/user_model.dart';
import '../models/api_response.dart';

/**
 * 认证仓储实现类
 */
class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl(this._apiService, this._localDataSource);

  @override
  Future<LoginResponse> login(LoginRequest request) async {
    try {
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
    } catch (e) {
      if (e is BusinessException) rethrow;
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
      print('远程登出失败：$e');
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
    } catch (e) {
      if (e is BusinessException) rethrow;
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