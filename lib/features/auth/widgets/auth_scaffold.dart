import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/cloud_scene.dart';
import 'bili_mascot_header.dart';

/// 手机纵向排列，宽屏时插画与表单并排。整个页面可以随键盘滚动。
class AuthScaffold extends StatefulWidget {
  const AuthScaffold({
    super.key,
    required this.isRegister,
    required this.title,
    required this.subtitle,
    required this.userController,
    required this.passwordController,
    required this.passwordFocus,
    required this.formKey,
    this.fields = const [],
    required this.agreed,
    required this.onToggleAgreed,
    required this.isSubmitting,
    required this.submitLabel,
    required this.onSubmit,
    required this.onSwitchMode,
    this.errorMessage,
  });

  final bool isRegister;
  final String title;
  final String subtitle;
  final TextEditingController userController;
  final TextEditingController passwordController;
  final FocusNode passwordFocus;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final bool agreed;
  final VoidCallback onToggleAgreed;
  final bool isSubmitting;
  final String submitLabel;
  final VoidCallback onSubmit;
  final VoidCallback onSwitchMode;
  final String? errorMessage;

  @override
  State<AuthScaffold> createState() => _AuthScaffoldState();
}

class _AuthScaffoldState extends State<AuthScaffold> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final split = size.width >= 860;
    final inset = size.width >= 600;
    final compact =
        size.height < 650 || MediaQuery.viewInsetsOf(context).bottom > 0;
    final dense = compact || widget.isRegister;
    final scene = CloudScene(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            top: split ? 32 : 48,
            bottom: split ? 0 : 8,
            child: Center(
              child: FractionallySizedBox(
                widthFactor: split ? 0.66 : 0.52,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: ListenableBuilder(
                    listenable: widget.passwordFocus,
                    builder: (_, __) => BiliMascotHeader(
                      protectPassword: widget.passwordFocus.hasFocus,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 10,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: '返回',
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.surface.withOpacity(.84),
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                  icon: const Icon(Icons.arrow_back_rounded, size: 21),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.onSurface,
                    backgroundColor: scheme.surface.withOpacity(.84),
                  ),
                  onPressed: () => context.go('/home'),
                  child: const Text('先逛逛'),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final form = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: split
            ? 44
            : inset
                ? 34
                : size.width < 360
                    ? 20
                    : 26,
        vertical: split
            ? 40
            : dense
                ? 18
                : 28,
      ),
      child: AutofillGroup(
        child: Form(
          key: widget.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: split ? 30 : 26,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.subtitle,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: context.mutedText,
                ),
              ),
              SizedBox(height: dense ? 18 : 26),
              AuthField(
                label: '账号或手机号',
                hint: '请输入账号或手机号',
                controller: widget.userController,
                icon: Icons.person_outline_rounded,
                autofillHints: const [AutofillHints.username],
                validator: (v) =>
                    v == null || v.trim().isEmpty ? '请输入账号或手机号' : null,
                suffix: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: widget.userController,
                  builder: (_, value, __) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: '清空账号',
                          onPressed: widget.userController.clear,
                          icon: const Icon(Icons.cancel_rounded, size: 18),
                        ),
                ),
              ),
              SizedBox(height: dense ? 12 : 18),
              AuthField(
                label: '密码',
                controller: widget.passwordController,
                focusNode: widget.passwordFocus,
                obscureText: !_showPassword,
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  tooltip: _showPassword ? '隐藏密码' : '显示密码',
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
                hint: widget.isRegister ? '至少 4 位' : '请输入密码',
                autofillHints: widget.isRegister
                    ? const [AutofillHints.newPassword]
                    : const [AutofillHints.password],
                validator: (v) {
                  if (widget.isRegister) {
                    return v == null || v.length < 4 ? '密码长度至少为 4 位' : null;
                  }
                  return v == null || v.isEmpty ? '请输入密码' : null;
                },
                onDone: widget.isRegister ? null : widget.onSubmit,
              ),
              ...widget.fields,
              const SizedBox(height: 10),
              Semantics(
                checked: widget.agreed,
                child: InkWell(
                  onTap: widget.isSubmitting ? null : widget.onToggleAgreed,
                  borderRadius: BorderRadius.circular(10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 46),
                    child: Row(
                      children: [
                        Icon(
                          widget.agreed
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: widget.agreed
                              ? context.accent
                              : context.mutedText,
                          size: 20,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            '已阅读并同意《用户协议》和《隐私政策》',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.5,
                              color: context.mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.errorMessage != null)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      widget.errorMessage!,
                      style: TextStyle(color: scheme.error, fontSize: 13),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: widget.isSubmitting ? null : widget.onSubmit,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                child: widget.isSubmitting
                    ? SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: widget.isRegister ? '注册中' : '登录中',
                        ),
                      )
                    : Text(
                        widget.submitLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    widget.isRegister ? '已有账号？' : '还没有账号？',
                    style: TextStyle(color: context.mutedText, fontSize: 14),
                  ),
                  TextButton(
                    onPressed: widget.isSubmitting ? null : widget.onSwitchMode,
                    style: TextButton.styleFrom(
                      foregroundColor: context.accent,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    child: Text(
                      widget.isRegister ? '去登录' : '立即注册',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final heroHeight = compact || widget.isRegister
        ? 146.0
        : (size.height * 0.305).clamp(178.0, 278.0);
    return Scaffold(
      backgroundColor: inset ? null : scheme.surface,
      body: SafeArea(
        child: Align(
          alignment: inset ? Alignment.center : Alignment.topCenter,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.all(inset ? 24 : 0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: split
                    ? 980
                    : inset
                        ? 520
                        : double.infinity,
              ),
              child: Material(
                borderRadius: BorderRadius.circular(inset ? 24 : 0),
                color: scheme.surface,
                clipBehavior: Clip.antiAlias,
                child: split
                    ? Stack(
                        children: [
                          Positioned.fill(
                            child: FractionallySizedBox(
                              widthFactor: .48,
                              alignment: Alignment.centerLeft,
                              child: scene,
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FractionallySizedBox(
                              widthFactor: .52,
                              child: form,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: heroHeight, child: scene),
                          form,
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 两种账号表单共用的标签、焦点边框与错误提示。
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.focusNode,
    this.obscureText = false,
    this.autofillHints,
    this.icon,
    this.suffix,
    this.onDone,
  });
  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final FocusNode? focusNode;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final IconData? icon;
  final Widget? suffix;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          autofillHints: autofillHints,
          obscureText: obscureText,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction:
              onDone == null ? TextInputAction.next : TextInputAction.done,
          onFieldSubmitted: onDone == null ? null : (_) => onDone!(),
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null ? null : Icon(icon, size: 21),
            suffixIcon: suffix,
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
