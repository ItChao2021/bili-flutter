import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import 'bili_mascot_header.dart';

/// 登录页与注册页复用的沉浸式视觉骨架（含珊瑚粉渐变头图、探头小电视、圆角卡片、分段切换与协议勾选）：
/// - 手机窄屏：全屏上下结构；
/// - 电脑宽屏（>= 640px）：居中 440px 悬浮圆角卡片。
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.isRegister,
    required this.title,
    required this.subtitle,
    required this.protectPassword,
    required this.formKey,
    required this.fields,
    required this.agreed,
    required this.onToggleAgreed,
    required this.isSubmitting,
    required this.submitLabel,
    required this.onSubmit,
    required this.onSwitchMode,
  });

  final bool isRegister;
  final String title;
  final String subtitle;
  final bool protectPassword;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final bool agreed;
  final VoidCallback onToggleAgreed;
  final bool isSubmitting;
  final String submitLabel;
  final VoidCallback onSubmit;
  final VoidCallback onSwitchMode;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final inputBg = isDark ? AppColors.darkInput : AppColors.lightInput;
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    final hero = Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFB7299),
            Color(0xFFF43F5E),
            Color(0xFFFB923C),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        top: !isWide,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _HeroPillButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    label: '返回',
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                  ),
                  _HeroPillButton(
                    label: '先逛逛',
                    onTap: () => context.go('/home'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.88),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              Transform.translate(
                offset: const Offset(0, 12),
                child: BiliMascotHeader(protectPassword: protectPassword),
              ),
            ],
          ),
        ),
      ),
    );

    final formContent = Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: inputBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                _SegmentTab(
                  label: '密码登录',
                  active: !isRegister,
                  surface: surface,
                  muted: muted,
                  onTap: isRegister ? onSwitchMode : null,
                ),
                _SegmentTab(
                  label: '账号注册',
                  active: isRegister,
                  surface: surface,
                  muted: muted,
                  onTap: isRegister ? null : onSwitchMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...fields,
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onToggleAgreed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  Icon(
                    agreed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: agreed ? AppColors.primary : muted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(fontSize: 12, color: muted),
                        children: const <InlineSpan>[
                          TextSpan(text: '已阅读并同意 '),
                          TextSpan(
                            text: '《用户协议》',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(text: ' 与 '),
                          TextSpan(
                            text: '《隐私政策》',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 46,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      submitLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          if (!isWide) const Spacer(),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: onSwitchMode,
              child: Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 13, color: muted),
                  children: <InlineSpan>[
                    TextSpan(text: isRegister ? '已有账号？' : '还没有账号？'),
                    TextSpan(
                      text: isRegister ? '直接登录 →' : '去注册一个 →',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                clipBehavior: Clip.antiAlias,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    hero,
                    Container(
                      width: double.infinity,
                      color: surface,
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                      child: formContent,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              children: <Widget>[
                hero,
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                    child: formContent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.active,
    required this.surface,
    required this.muted,
    this.onTap,
  });

  final String label;
  final bool active;
  final Color surface;
  final Color muted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: active
              ? BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(10),
                )
              : null,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? AppColors.primary : muted,
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPillButton extends StatelessWidget {
  const _HeroPillButton({
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 13, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
