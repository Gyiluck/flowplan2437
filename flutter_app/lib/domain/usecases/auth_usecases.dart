import '../repositories/auth_repository.dart';
import '../entities/user.dart';

/**
 * 登录用例
 */
class LoginUseCase {
  final AuthRepository _authRepository;

  LoginUseCase(this._authRepository);

  Future<LoginResult> execute(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      throw Exception('用户名和密码不能为空');
    }

    if (username.length < 3) {
      throw Exception('用户名长度不能少于3位');
    }

    if (password.length < 6) {
      throw Exception('密码长度不能少于6位');
    }

    return await _authRepository.login(username, password);
  }
}

/**
 * 登出用例
 */
class LogoutUseCase {
  final AuthRepository _authRepository;

  LogoutUseCase(this._authRepository);

  Future<void> execute() async {
    await _authRepository.logout();
  }
}

/**
 * 获取当前用户用例
 */
class GetCurrentUserUseCase {
  final AuthRepository _authRepository;

  GetCurrentUserUseCase(this._authRepository);

  Future<User?> execute() async {
    return await _authRepository.getCurrentUser();
  }
}