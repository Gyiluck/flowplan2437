import '../entities/user.dart';

/**
 * 认证仓储接口
 */
abstract class AuthRepository {
  /// 用户登录
  Future<LoginResult> login(String username, String password);
  
  /// 刷新令牌
  Future<LoginResult> refreshToken();
  
  /// 用户登出
  Future<void> logout();
  
  /// 检查是否已登录
  Future<bool> isLoggedIn();
  
  /// 获取当前用户信息
  Future<User?> getCurrentUser();
}

/**
 * 登录结果
 */
class LoginResult {
  final String token;
  final String refreshToken;
  final int expiresIn;
  final User user;

  LoginResult({
    required this.token,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });
}