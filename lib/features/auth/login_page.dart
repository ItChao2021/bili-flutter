import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import 'auth_controller.dart';
import 'widgets/auth_scaffold.dart';

/// 账号密码登录页面（对应 `POST /uapi/user/login`）。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _agreed = true;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordFocus.dispose();
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// 校验协议与表单后发起登录请求，成功则返回上一页或进入首页。
  Future<void> _submit() async {
    if (context.read<AuthController>().isSubmitting) return;
    if (!_agreed) {
      setState(() => _errorMessage = '请先勾选同意《用户协议》与《隐私政策》');
      return;
    }
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthController>();
    try {
      await auth.login(
        userName: _userController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      _showSnackBar('登录成功，欢迎回来');
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/home');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    }
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<AuthController>().isSubmitting;
    return AuthScaffold(
      isRegister: false,
      title: '登录 bilibili',
      subtitle: '欢迎回来，登录后即可同步收藏和点赞。',
      userController: _userController,
      passwordController: _passwordController,
      passwordFocus: _passwordFocus,
      formKey: _formKey,
      agreed: _agreed,
      errorMessage: _errorMessage,
      onToggleAgreed: () => setState(() {
        _agreed = !_agreed;
        _errorMessage = null;
      }),
      isSubmitting: isSubmitting,
      submitLabel: '立即登录',
      onSubmit: _submit,
      onSwitchMode: () => context.pushReplacement('/register'),
    );
  }
}
