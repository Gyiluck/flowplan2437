import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flowplan_app/presentation/pages/auth/login_page.dart';
import 'package:flowplan_app/presentation/providers/auth_provider.dart';

void main() {
  group('LoginPage Widget Tests', () {
    testWidgets('should display login form elements', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Verify UI elements are present
      expect(find.text('FlowPlan'), findsOneWidget);
      expect(find.text('需求全生命周期智能管理平台'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2)); // Username and password fields
      expect(find.text('用户名'), findsOneWidget);
      expect(find.text('密码'), findsOneWidget);
      expect(find.text('登录'), findsOneWidget);
      expect(find.text('测试账号'), findsOneWidget);
      expect(find.text('立即注册'), findsOneWidget);
    });

    testWidgets('should show validation errors for empty fields', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Tap login button without entering any data
      await tester.tap(find.text('登录'));
      await tester.pump();

      // Verify validation messages
      expect(find.text('请输入用户名'), findsOneWidget);
      expect(find.text('请输入密码'), findsOneWidget);
    });

    testWidgets('should show validation error for short username', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Enter short username
      await tester.enterText(find.byType(TextFormField).first, 'ab');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      
      await tester.tap(find.text('登录'));
      await tester.pump();

      expect(find.text('用户名长度不能少于3位'), findsOneWidget);
    });

    testWidgets('should show validation error for short password', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Enter short password
      await tester.enterText(find.byType(TextFormField).first, 'testuser');
      await tester.enterText(find.byType(TextFormField).last, '123');
      
      await tester.tap(find.text('登录'));
      await tester.pump();

      expect(find.text('密码长度不能少于6位'), findsOneWidget);
    });

    testWidgets('should toggle password visibility', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Find visibility toggle button
      final visibilityToggle = find.byIcon(Icons.visibility);
      expect(visibilityToggle, findsOneWidget);

      // Tap visibility toggle
      await tester.tap(visibilityToggle);
      await tester.pump();

      // Icon should change to visibility_off
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      expect(find.byIcon(Icons.visibility), findsNothing);

      // Tap again to toggle back
      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      // Icon should change back to visibility
      expect(find.byIcon(Icons.visibility), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off), findsNothing);
    });

    testWidgets('should show loading indicator during login', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Set loading state
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LoginPage)),
      );
      container.read(authStateProvider.notifier).state = AuthLoading();
      await tester.pump();

      // Verify loading indicator is shown in button
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should contain all necessary form fields', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Check for username field with hint
      expect(find.text('请输入用户名'), findsOneWidget);
      
      // Check for password field with hint
      expect(find.text('请输入密码'), findsOneWidget);
      
      // Check for login button
      expect(find.widgetWithText(ElevatedButton, '登录'), findsOneWidget);
      
      // Check for logo/icon
      expect(find.byIcon(Icons.dashboard), findsOneWidget);
    });

    testWidgets('should show test account information', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const LoginPage(),
          ),
        ),
      );

      // Check for test account info
      expect(find.text('测试账号'), findsOneWidget);
      expect(find.text('用户名: admin\n密码: admin123'), findsOneWidget);
    });
  });
}