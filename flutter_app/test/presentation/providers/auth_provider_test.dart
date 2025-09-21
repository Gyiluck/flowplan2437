import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:flowplan_app/presentation/providers/auth_provider.dart';
import 'package:flowplan_app/domain/entities/user.dart';
import 'package:flowplan_app/domain/usecases/auth_usecases.dart';
import 'package:flowplan_app/data/models/user_model.dart';
import 'package:flowplan_app/presentation/providers/dependencies.dart';

import 'auth_provider_test.mocks.dart';

@GenerateMocks([AuthUseCases])
void main() {
  group('AuthStateNotifier', () {
    late ProviderContainer container;
    late MockAuthUseCases mockAuthUseCases;

    setUp(() {
      mockAuthUseCases = MockAuthUseCases();
      container = ProviderContainer(
        overrides: [
          authUseCasesProvider.overrideWithValue(mockAuthUseCases),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state should be AuthInitial', () {
      final authState = container.read(authStateProvider);
      expect(authState, isA<AuthInitial>());
    });

    test('login success should emit AuthLoading then AuthSuccess', () async {
      // Arrange
      const username = 'testuser';
      const password = 'password123';

      final loginResponse = LoginResponse(
        token: 'test_token',
        refreshToken: 'refresh_token',
        tokenType: 'Bearer',
        expiresIn: 3600,
        user: UserInfo(
          id: 1,
          username: username,
          email: 'test@example.com',
          role: 'USER',
        ),
      );

      final loginResult = LoginResult.success(loginResponse);

      when(mockAuthUseCases.login(
        username: username,
        password: password,
      )).thenAnswer((_) async => loginResult);

      final notifier = container.read(authStateProvider.notifier);

      // Act
      final future = notifier.login(username, password);

      // Assert initial loading state
      expect(container.read(authStateProvider), isA<AuthLoading>());

      await future;

      // Assert final success state
      final finalState = container.read(authStateProvider);
      expect(finalState, isA<AuthSuccess>());

      final successState = finalState as AuthSuccess;
      expect(successState.user.username, equals(username));
      expect(successState.user.email, equals('test@example.com'));
    });

    test('login failure should emit AuthLoading then AuthError', () async {
      // Arrange
      const username = 'testuser';
      const password = 'wrongpassword';
      const errorMessage = 'Invalid credentials';

      final loginResult = LoginResult.failure(errorMessage);

      when(mockAuthUseCases.login(
        username: username,
        password: password,
      )).thenAnswer((_) async => loginResult);

      final notifier = container.read(authStateProvider.notifier);

      // Act
      await notifier.login(username, password);

      // Assert
      final finalState = container.read(authStateProvider);
      expect(finalState, isA<AuthError>());

      final errorState = finalState as AuthError;
      expect(errorState.message, equals(errorMessage));
    });

    test('logout should emit AuthInitial', () async {
      // Arrange
      final logoutResult = LogoutResult.success();

      when(mockAuthUseCases.logout()).thenAnswer((_) async => logoutResult);

      final notifier = container.read(authStateProvider.notifier);

      // Act
      await notifier.logout();

      // Assert
      final finalState = container.read(authStateProvider);
      expect(finalState, isA<AuthInitial>());
    });

    test('checkAuthStatus with valid user should emit AuthSuccess', () async {
      // Arrange
      final userInfo = UserInfo(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      final userResult = UserResult.success(userInfo);

      when(mockAuthUseCases.getCurrentUser())
          .thenAnswer((_) async => userResult);

      final notifier = container.read(authStateProvider.notifier);

      // Act
      await notifier.checkAuthStatus();

      // Assert
      final finalState = container.read(authStateProvider);
      expect(finalState, isA<AuthSuccess>());

      final successState = finalState as AuthSuccess;
      expect(successState.user.username, equals('testuser'));
    });

    test('checkAuthStatus with no user should emit AuthInitial', () async {
      // Arrange
      final userResult = UserResult.failure('No user found');

      when(mockAuthUseCases.getCurrentUser())
          .thenAnswer((_) async => userResult);

      final notifier = container.read(authStateProvider.notifier);

      // Act
      await notifier.checkAuthStatus();

      // Assert
      final finalState = container.read(authStateProvider);
      expect(finalState, isA<AuthInitial>());
    });
  });

  group('Auth Providers', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('currentUserProvider should return null when not logged in', () {
      final currentUser = container.read(currentUserProvider);
      expect(currentUser, isNull);
    });

    test('isLoggedInProvider should return false when not logged in', () {
      final isLoggedIn = container.read(isLoggedInProvider);
      expect(isLoggedIn, isFalse);
    });

    test('isLoggedInProvider should return true when logged in', () {
      // Simulate logged in state
      final user = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      container.read(authStateProvider.notifier).state = AuthSuccess(user);

      final isLoggedIn = container.read(isLoggedInProvider);
      expect(isLoggedIn, isTrue);

      final currentUser = container.read(currentUserProvider);
      expect(currentUser, equals(user));
    });
  });
}
