import 'package:flutter_test/flutter_test.dart';
import 'package:flowplan_app/data/models/user_model.dart';
import 'package:flowplan_app/data/models/api_response.dart';

void main() {
  group('认证模型测试', () {
    test('LoginResponse模型创建', () {
      final userInfo = UserInfo(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'DEVELOPER',
      );

      final loginResponse = LoginResponse(
        token: 'access_token',
        refreshToken: 'refresh_token',
        tokenType: 'Bearer',
        expiresIn: 3600,
        user: userInfo,
      );

      expect(loginResponse.token, 'access_token');
      expect(loginResponse.refreshToken, 'refresh_token');
      expect(loginResponse.tokenType, 'Bearer');
      expect(loginResponse.expiresIn, 3600);
      expect(loginResponse.user.username, 'testuser');
    });

    test('UserInfo模型创建', () {
      final userInfo = UserInfo(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'DEVELOPER',
        orgName: 'TestOrg',
        avatarUrl: 'https://example.com/avatar.jpg',
      );

      expect(userInfo.id, 1);
      expect(userInfo.username, 'testuser');
      expect(userInfo.email, 'test@example.com');
      expect(userInfo.role, 'DEVELOPER');
      expect(userInfo.orgName, 'TestOrg');
      expect(userInfo.avatarUrl, 'https://example.com/avatar.jpg');
    });

    test('LoginRequest模型创建', () {
      final loginRequest = LoginRequest(
        username: 'testuser',
        password: 'password123',
        rememberMe: true,
      );

      expect(loginRequest.username, 'testuser');
      expect(loginRequest.password, 'password123');
      expect(loginRequest.rememberMe, true);
    });

    test('NetworkException创建', () {
      final exception = NetworkException(
        message: '网络连接失败',
        statusCode: 500,
        originalError: Exception('Connection failed'),
      );

      expect(exception.message, '网络连接失败');
      expect(exception.statusCode, 500);
      expect(exception.originalError, isNotNull);
    });

    test('BusinessException创建', () {
      final exception = BusinessException(
        message: '业务错误',
        code: 400,
        data: {'error': 'Invalid input'},
      );

      expect(exception.message, '业务错误');
      expect(exception.code, 400);
      expect(exception.data, {'error': 'Invalid input'});
    });
  });
}
