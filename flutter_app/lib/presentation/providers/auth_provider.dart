import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import 'dependencies.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// 认证状态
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

/// 认证状态通知器
class AuthStateNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthStateNotifier(this._ref) : super(AuthInitial());

  /// 登录
  Future<void> login(String username, String password) async {
    state = AuthLoading();

    try {
      // 检查网络连接状态
      final connectivityResult = await Connectivity().checkConnectivity();
      final isOnline =
          connectivityResult.contains(ConnectivityResult.none) == false;

      if (!isOnline) {
        // 离线模式提示
        state = AuthError('您当前处于离线状态，正在尝试使用本地存储的认证信息登录...');
      }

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
      // 提供更详细的错误信息
      String errorMessage = '登录失败';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('无网络连接')) {
        errorMessage = '网络连接失败，请检查网络设置或使用本地存储的认证信息';
      } else if (e.toString().contains('401')) {
        errorMessage = '用户名或密码错误';
      } else {
        errorMessage = '登录失败：${e.toString()}';
      }
      state = AuthError(errorMessage);
    }
  }

  /// 登出
  Future<void> logout() async {
    try {
      final authUseCases = _ref.read(authUseCasesProvider);
      await authUseCases.logout();
      state = AuthInitial();
    } catch (e) {
      state = AuthError('登出失败：${e.toString()}');
    }
  }

  /// 检查登录状态
  Future<void> checkAuthStatus() async {
    try {
      final authUseCases = _ref.read(authUseCasesProvider);

      // 首先检查网络连接状态
      final connectivityResult = await Connectivity().checkConnectivity();
      final isOnline =
          connectivityResult.contains(ConnectivityResult.none) == false;

      if (isOnline) {
        // 在线模式：从服务器获取用户信息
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
      } else {
        // 离线模式：尝试从本地获取用户信息
        try {
          final storedUserInfo = await authUseCases.getStoredUserInfo();

          if (storedUserInfo != null) {
            final user = User(
              id: storedUserInfo.id,
              username: storedUserInfo.username,
              email: storedUserInfo.email,
              role: storedUserInfo.role,
              orgName: storedUserInfo.orgName,
              avatarUrl: storedUserInfo.avatarUrl,
            );
            state = AuthSuccess(user);
          } else {
            state = AuthInitial();
          }
        } catch (innerE) {
          // 如果本地也没有用户信息，则认为未登录
          state = AuthInitial();
        }
      }
    } catch (e) {
      // 网络错误处理
      if (e.toString().contains('无网络连接') ||
          e.toString().contains('SocketException')) {
        // 尝试从本地获取用户信息
        try {
          final authUseCases = _ref.read(authUseCasesProvider);
          final storedUserInfo = await authUseCases.getStoredUserInfo();

          if (storedUserInfo != null) {
            final user = User(
              id: storedUserInfo.id,
              username: storedUserInfo.username,
              email: storedUserInfo.email,
              role: storedUserInfo.role,
              orgName: storedUserInfo.orgName,
              avatarUrl: storedUserInfo.avatarUrl,
            );
            state = AuthSuccess(user);
            return;
          }
        } catch (innerE) {
          // 静默处理内部错误
        }
      }
      state = AuthInitial();
    }
  }
}

/// 认证状态Provider
final authStateProvider =
    StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  return AuthStateNotifier(ref);
});

/// 当前用户Provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthSuccess ? authState.user : null;
});

/// 是否已登录Provider
final isLoggedInProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthSuccess;
});
