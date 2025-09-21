import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async'; // 添加StreamSubscription导入
import '../../providers/auth_provider.dart';
import '../../widgets/platform/adaptive_button.dart';
import '../../widgets/platform/adaptive_text_field.dart';
import '../../widgets/platform/adaptive_card.dart';
import '../../../core/platform/platform_detector.dart';
// 修正导入路径

/// 登录页面
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isOnline = true; // 网络状态
  late StreamSubscription<List<ConnectivityResult>>
      _connectivitySubscription; // 网络状态监听

  @override
  void initState() {
    super.initState();
    _checkConnectivity(); // 初始化时检查网络状态
    _listenToConnectivityChanges(); // 监听网络状态变化
  }

  // 检查网络连接状态
  Future<void> _checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isOnline = connectivityResult.contains(ConnectivityResult.none) == false;
    });
  }

  // 监听网络状态变化
  void _listenToConnectivityChanges() {
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> result) {
      setState(() {
        _isOnline = result.contains(ConnectivityResult.none) == false;
      });
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _connectivitySubscription.cancel(); // 取消网络状态监听
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    // 监听认证状态变化
    ref.listen<AuthState>(authStateProvider, (previous, next) {
      if (next is AuthSuccess) {
        // 登录成功，跳转到仪表板页面
        context.go('/dashboard');
      } else if (next is AuthError) {
        // 显示错误信息
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 根据平台调整布局
            if (PlatformDetector.isDesktop() || PlatformDetector.isWeb()) {
              return _buildDesktopLayout(context, authState);
            } else {
              return _buildMobileLayout(context, authState);
            }
          },
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, AuthState authState) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo区域
              _buildLogo(),
              const SizedBox(height: 48),

              // 标题
              Text(
                'FlowPlan',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '需求全生命周期智能管理平台',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),

              // 网络状态提示
              if (!_isOnline)
                Container(
                  margin: const EdgeInsets.only(top: 16, bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.wifi_off, color: Colors.orange[700], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '您当前处于离线状态，将使用本地存储的认证信息登录',
                        style: TextStyle(
                          color: Colors.orange[800],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // 用户名输入框
              AdaptiveTextField(
                controller: _usernameController,
                labelText: '用户名',
                prefixIcon: Icons.person,
                hintText: '请输入用户名',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入用户名';
                  }
                  if (value.length < 3) {
                    return '用户名长度不能少于3位';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 密码输入框
              AdaptiveTextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                labelText: '密码',
                prefixIcon: Icons.lock,
                hintText: '请输入密码',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入密码';
                  }
                  if (value.length < 6) {
                    return '密码长度不能少于6位';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // 登录按钮
              AdaptiveButton(
                onPressed: authState is AuthLoading ? null : _handleLogin,
                isLoading: authState is AuthLoading,
                child: const Text('登录'),
              ),
              const SizedBox(height: 24),

              // 测试账号提示
              _buildTestAccountHint(),
              const SizedBox(height: 16),

              // 注册链接
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('没有账户？'),
                  TextButton(
                    onPressed: () => context.push('/register'),
                    child: const Text('立即注册'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, AuthState authState) {
    final maxWidth = MediaQuery.of(context).size.width * 0.4;

    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: AdaptiveCard(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo区域
                    _buildLogo(),
                    const SizedBox(height: 48),

                    // 标题
                    Text(
                      'FlowPlan',
                      style:
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '需求全生命周期智能管理平台',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),

                    // 网络状态提示
                    if (!_isOnline)
                      Container(
                        margin: const EdgeInsets.only(top: 16, bottom: 24),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.wifi_off,
                                color: Colors.orange[700], size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '您当前处于离线状态，将使用本地存储的认证信息登录',
                              style: TextStyle(
                                color: Colors.orange[800],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),

                    // 用户名输入框
                    AdaptiveTextField(
                      controller: _usernameController,
                      labelText: '用户名',
                      prefixIcon: Icons.person,
                      hintText: '请输入用户名',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入用户名';
                        }
                        if (value.length < 3) {
                          return '用户名长度不能少于3位';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // 密码输入框
                    AdaptiveTextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      labelText: '密码',
                      prefixIcon: Icons.lock,
                      hintText: '请输入密码',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入密码';
                        }
                        if (value.length < 6) {
                          return '密码长度不能少于6位';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 48),

                    // 登录按钮
                    AdaptiveButton(
                      onPressed: authState is AuthLoading ? null : _handleLogin,
                      isLoading: authState is AuthLoading,
                      width: double.infinity,
                      child: const Text('登录'),
                    ),
                    const SizedBox(height: 32),

                    // 测试账号提示
                    _buildTestAccountHint(),
                    const SizedBox(height: 24),

                    // 注册链接
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('没有账户？'),
                        TextButton(
                          onPressed: () => context.push('/register'),
                          child: const Text('立即注册'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(
        Icons.dashboard,
        color: Colors.white,
        size: 40,
      ),
    );
  }

  Widget _buildTestAccountHint() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue[600], size: 20),
              const SizedBox(width: 8),
              Text(
                '测试账号',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const SelectableText(
            '用户名: admin\n密码: admin123',
            style: TextStyle(
              color: Colors.blue,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogin() async {
    // 在登录前检查网络状态
    await _checkConnectivity();

    if (_formKey.currentState!.validate()) {
      // 调用现有的登录方法，传入用户名和密码
      ref.read(authStateProvider.notifier).login(
            _usernameController.text.trim(),
            _passwordController.text.trim(),
          );
    }
  }
}
