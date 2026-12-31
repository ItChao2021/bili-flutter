import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import 'auth_controller.dart';
import 'widgets/auth_scaffold.dart';

/// 新用户注册页面（对应 `POST /uapi/user/registration`）：
/// 字段严格对齐 Swagger 文档中的 `userName`、`password`、`imoocId`、`orderId`、`courseFlag`。
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  final _imoocIdController = TextEditingController();
  final _orderIdController = TextEditingController();
  final _courseFlagController =
      TextEditingController(text: AppConfig.courseFlag);
  final _passwordFocus = FocusNode();

  bool _protectPassword = false;
  bool _showPassword = false;
  bool _agreed = true;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(_onPasswordFocusChanged);
  }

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
    _imoocIdController.dispose();
    _orderIdController.dispose();
    _courseFlagController.dispose();
    super.dispose();
  }

  /// 校验协议与表单后提交注册，注册完成后自动登录并进入首页。
  Future<void> _submit() async {
    if (!_agreed) {
      _showSnackBar('请先勾选同意《用户协议》与《隐私政策》');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthController>();
    try {
      await auth.register(
        userName: _userController.text.trim(),
        password: _passwordController.text,
        imoocId: _imoocIdController.text.trim(),
        orderId: _orderIdController.text.trim(),
        courseFlag: _courseFlagController.text.trim().isEmpty
            ? AppConfig.courseFlag
            : _courseFlagController.text.trim(),
      );
      if (!mounted) return;
      _showSnackBar('注册成功，已自动登录');
      context.go('/home');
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
      isRegister: true,
      title: '注册 Bili-Flutter',
      subtitle: '填写账号与课程校验信息完成注册',
      protectPassword: _protectPassword,
      formKey: _formKey,
      agreed: _agreed,
      onToggleAgreed: () => setState(() => _agreed = !_agreed),
      isSubmitting: isSubmitting,
      submitLabel: '立即注册',
      onSubmit: _submit,
      onSwitchMode: () => context.pushReplacement('/login'),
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
          decoration: const InputDecoration(
            hintText: '请输入账号或手机号',
            prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
          ),
          validator: (v) => (v == null || v.trim().isEmpty) ? '请输入账号' : null,
        ),
        const SizedBox(height: 12),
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
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: '请设置登录密码',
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
          validator: (v) => (v == null || v.length < 4) ? '密码长度至少为 4 位' : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '慕课网 ID (imoocId)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _imoocIdController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: '慕课网用户ID'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? '必填' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '订单后四位 (orderId)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _orderIdController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: '订单ID后四位'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? '必填' : null,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '课程标识 (courseFlag)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: muted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _courseFlagController,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(hintText: 'fa'),
          validator: (v) => (v == null || v.trim().isEmpty) ? '请输入课程标识' : null,
        ),
      ],
    );
  }
}
