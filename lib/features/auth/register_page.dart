import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_exception.dart';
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

  bool _agreed = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordFocus.dispose();
    _userController.dispose();
    _passwordController.dispose();
    _imoocIdController.dispose();
    _orderIdController.dispose();
    _courseFlagController.dispose();
    super.dispose();
  }

  /// 校验协议与表单后提交注册，注册完成后自动登录并返回原页面。
  Future<void> _submit() async {
    if (context.read<AuthController>().isSubmitting) return;
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreed) {
      setState(() => _errorMessage = '请先阅读并勾选使用和隐私说明');
      return;
    }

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
      isRegister: true,
      title: '创建账号',
      subtitle: '请填写慕课网用户 ID 和购课订单号末四位，课程标识已预填。',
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
      submitLabel: '立即注册',
      onSubmit: _submit,
      onSwitchMode: () => context.pushReplacement('/login'),
      fields: <Widget>[
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AuthField(
                label: '慕课网 ID',
                hint: '用户 ID',
                controller: _imoocIdController,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? '请输入用户 ID' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AuthField(
                label: '订单号后四位',
                hint: '后四位',
                controller: _orderIdController,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? '请输入后四位' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AuthField(
          label: '课程标识',
          hint: 'fa',
          controller: _courseFlagController,
          validator: (v) => v == null || v.trim().isEmpty ? '请输入课程标识' : null,
          onDone: _submit,
        ),
      ],
    );
  }
}
