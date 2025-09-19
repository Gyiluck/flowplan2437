import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import 'dart:convert';

/**
 * 本地认证数据源
 */
class AuthLocalDataSource {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'current_user';

  final FlutterSecureStorage _secureStorage;

  AuthLocalDataSource(this._secureStorage);

  /// 保存认证信息
  Future<void> saveAuthData(LoginResponseModel loginResponse) async {
    await Future.wait([
      _secureStorage.write(key: _tokenKey, value: loginResponse.token),
      _secureStorage.write(key: _refreshTokenKey, value: loginResponse.refreshToken),
      _secureStorage.write(key: _userKey, value: jsonEncode(loginResponse.user.toJson())),
    ]);
  }

  /// 获取访问令牌
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  /// 获取刷新令牌
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  /// 获取当前用户
  Future<UserModel?> getCurrentUser() async {
    final userJson = await _secureStorage.read(key: _userKey);
    if (userJson != null) {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return UserModel.fromJson(userMap);
    }
    return null;
  }

  /// 清除认证信息
  Future<void> clearAuthData() async {
    await Future.wait([
      _secureStorage.delete(key: _tokenKey),
      _secureStorage.delete(key: _refreshTokenKey),
      _secureStorage.delete(key: _userKey),
    ]);
  }

  /// 检查是否已登录
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}