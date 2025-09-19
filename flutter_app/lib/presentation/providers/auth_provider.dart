import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import 'dependencies.dart';

/**
 * 认证状态
 */
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final User user;
  AuthSuccess(this.user);
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

/**
 * 认证状态通知器
 */
class AuthStateNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthStateNotifier(this._ref) : super(AuthInitial());

  /// 登录
  Future<void> login(String username, String password) async {
    state = AuthLoading();
    
    try {
      final authUseCases = _ref.read(authUseCasesProvider);
      final result = await authUseCases.login(
        username: username,
        password: password,
      );
      
      if (result.isSuccess && result.data != null) {
        // 将LoginResponse中的UserInfo转换为User实体
        final userInfo = result.data!.user;
        final user = User(
          id: userInfo.id,
          username: userInfo.username,
          email: userInfo.email,
          role: userInfo.role,
          orgName: userInfo.orgName,
          avatarUrl: userInfo.avatarUrl,
        );
        state = AuthSuccess(user);
      } else {
        state = AuthError(result.errorMessage ?? '登录失败');
      }
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  /// 登出
  Future<void> logout() async {
    try {
      final authUseCases = _ref.read(authUseCasesProvider);
      await authUseCases.logout();
      state = AuthInitial();
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  /// 检查登录状态
  Future<void> checkAuthStatus() async {
    try {
      final authUseCases = _ref.read(authUseCasesProvider);
      final result = await authUseCases.getCurrentUser();
      
      if (result.isSuccess && result.data != null) {
        final userInfo = result.data!;
        final user = User(
          id: userInfo.id,
          username: userInfo.username,
          email: userInfo.email,
          role: userInfo.role,
          orgName: userInfo.orgName,
          avatarUrl: userInfo.avatarUrl,
        );
        state = AuthSuccess(user);
      } else {
        state = AuthInitial();
      }
    } catch (e) {
      state = AuthInitial();
    }
  }
}

/**
 * 认证状态Provider
 */
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  return AuthStateNotifier(ref);
});

/**
 * 当前用户Provider
 */
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthSuccess ? authState.user : null;
});

/**
 * 是否已登录Provider
 */
final isLoggedInProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthSuccess;
});