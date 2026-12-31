import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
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
  final _userController = TextEditingController(text: 'flutter_dev');
  final _passwordController = TextEditingController(text: '123456');
  final _passwordFocus = FocusNode();

  bool _protectPassword = false;
  bool _showPassword = false;
  bool _agreed = true;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(_onPasswordFocusChanged);
  }

  /// 监听密码框焦点变化，驱动顶部小电视吉祥物抬爪捂眼/恢复眨眼。
  void _onPasswordFocusChanged() {
    if (_protectPassword != _passwordFocus.hasFocus) {
      setState(() => _protectPassword = _passwordFocus.hasFocus);
    }
  }

  @override
  void dispose() {
    _passwordFocus
      ..removeListener(_onPasswordFocusChanged)
      ..dispose();
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// 校验协议与表单后发起登录请求，成功则返回上一页或进入首页。
  Future<void> _submit() async {
    if (!_agreed) {
      _showSnackBar('请先勾选同意《用户协议》与《隐私政策》');
      return;
    }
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
      _showSnackBar(e.message);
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
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return AuthScaffold(
      isRegister: false,
      title: '登录 bilibili',
      subtitle: '登录后同步收藏、点赞与个人中心数据',
      protectPassword: _protectPassword,
      formKey: _formKey,
      agreed: _agreed,
      onToggleAgreed: () => setState(() => _agreed = !_agreed),
      isSubmitting: isSubmitting,
      submitLabel: '立即登录',
      onSubmit: _submit,
      onSwitchMode: () => context.pushReplacement('/register'),
      fields: <Widget>[
        Text(
          '账号 / 手机号',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: muted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _userController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: '请输入账号或手机号',
            prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: _userController.clear,
            ),
          ),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? '请输入账号或手机号' : null,
        ),
        const SizedBox(height: 14),
        Text(
          '密码',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: muted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _passwordController,
          focusNode: _passwordFocus,
          obscureText: !_showPassword,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: '请输入密码',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
          validator: (v) => (v == null || v.isEmpty) ? '请输入密码' : null,
        ),
      ],
    );
  }
}
