import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user.dart';
import '../datasources/remote/auth_api_service.dart';
import '../datasources/local/auth_local_data_source.dart';
import '../models/user_model.dart';

/**
 * 认证仓储实现
 */
class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl(this._apiService, this._localDataSource);

  @override
  Future<LoginResult> login(String username, String password) async {
    try {
      final response = await _apiService.login({
        'username': username,
        'password': password,
      });

      if (response.code == 200 && response.data != null) {
        final loginData = response.data!;
        
        // 保存认证信息到本地
        await _localDataSource.saveAuthData(loginData);

        return LoginResult(
          token: loginData.token,
          refreshToken: loginData.refreshToken,
          expiresIn: loginData.expiresIn,
          user: loginData.user,
        );
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      throw Exception('登录失败: ${e.toString()}');
    }
  }

  @override
  Future<LoginResult> refreshToken() async {
    try {
      final response = await _apiService.refreshToken();

      if (response.code == 200 && response.data != null) {
        final loginData = response.data!;
        
        // 更新本地认证信息
        await _localDataSource.saveAuthData(loginData);

        return LoginResult(
          token: loginData.token,
          refreshToken: loginData.refreshToken,
          expiresIn: loginData.expiresIn,
          user: loginData.user,
        );
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      throw Exception('刷新令牌失败: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // 调用服务端登出接口
      await _apiService.logout();
    } catch (e) {
      // 即使服务端登出失败，也要清除本地数据
    } finally {
      // 清除本地认证信息
      await _localDataSource.clearAuthData();
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await _localDataSource.isLoggedIn();
  }

  @override
  Future<User?> getCurrentUser() async {
    return await _localDataSource.getCurrentUser();
  }
}