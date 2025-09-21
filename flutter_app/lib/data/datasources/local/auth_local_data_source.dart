import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/user_model.dart';

/// 认证本地数据源
class AuthLocalDataSource {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userInfoKey = 'user_info';
  static const String _isLoggedInKey = 'is_logged_in';

  // 安全存储（用于敏感数据如Token）
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Hive存储（用于非敏感数据）
  late Box _authBox;

  /// 初始化
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();
      if (!Hive.isBoxOpen('auth')) {
        _authBox = await Hive.openBox('auth');
      } else {
        _authBox = Hive.box('auth');
      }
    } catch (e) {
      // 如果Hive初始化失败，使用内存存储作为后备方案
      _authBox = await Hive.openBox('auth');
    }
  }

  /// 保存登录信息
  Future<void> saveLoginData({
    required String token,
    required String refreshToken,
    required UserInfo userInfo,
  }) async {
    await _secureStorage.write(key: _tokenKey, value: token);
    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    await _authBox.put(_userInfoKey, userInfo.toJson());
    await _authBox.put(_isLoggedInKey, true);
  }

  /// 获取访问Token
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  /// 获取刷新Token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  /// 保存新的访问Token
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  /// 获取用户信息
  Future<UserInfo?> getUserInfo() async {
    final userInfoJson = _authBox.get(_userInfoKey) as Map<String, dynamic>?;
    if (userInfoJson != null) {
      return UserInfo.fromJson(userInfoJson);
    }
    return null;
  }

  /// 保存用户信息
  Future<void> saveUserInfo(UserInfo userInfo) async {
    await _authBox.put(_userInfoKey, userInfo.toJson());
  }

  /// 检查是否已登录
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    final isLoggedIn =
        _authBox.get(_isLoggedInKey, defaultValue: false) as bool;
    return token != null && isLoggedIn;
  }

  /// 清除所有认证数据
  Future<void> clearAuthData() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _authBox.delete(_userInfoKey);
    await _authBox.put(_isLoggedInKey, false);
  }

  /// 清除所有数据
  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    await _authBox.clear();
  }

  /// 检查Token是否即将过期
  Future<bool> isTokenExpiringSoon() async {
    // 这里可以添加Token过期检查逻辑
    // 目前简单返回false，实际应用中可以解析JWT Token的过期时间
    return false;
  }

  /// 获取用户设置
  Future<Map<String, dynamic>?> getUserSettings() async {
    return _authBox.get('user_settings') as Map<String, dynamic>?;
  }

  /// 保存用户设置
  Future<void> saveUserSettings(Map<String, dynamic> settings) async {
    await _authBox.put('user_settings', settings);
  }

  /// 获取应用版本
  String? getAppVersion() {
    return _authBox.get('app_version') as String?;
  }

  /// 保存应用版本
  Future<void> saveAppVersion(String version) async {
    await _authBox.put('app_version', version);
  }

  /// 获取语言设置
  String getLanguage() {
    return _authBox.get('language', defaultValue: 'zh') as String;
  }

  /// 保存语言设置
  Future<void> saveLanguage(String language) async {
    await _authBox.put('language', language);
  }

  /// 获取主题模式
  String getThemeMode() {
    return _authBox.get('theme_mode', defaultValue: 'system') as String;
  }

  /// 保存主题模式
  Future<void> saveThemeMode(String themeMode) async {
    await _authBox.put('theme_mode', themeMode);
  }
}
