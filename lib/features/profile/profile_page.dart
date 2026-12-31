import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/profile_model.dart';
import '../auth/auth_controller.dart';
import 'profile_controller.dart';

/// 个人中心页面：展示用户信息、5 项核心统计、通知横幅、职场进阶课程、增值服务与深色模式开关。
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const List<List<Color>> _courseGradients = <List<Color>>[
    <Color>[Color(0xFFFB7299), Color(0xFFF43F5E)],
    <Color>[Color(0xFF2563EB), Color(0xFF4F46E5)],
    <Color>[Color(0xFF059669), Color(0xFF0D9488)],
    <Color>[Color(0xFF7C3AED), Color(0xFFDB2777)],
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<ProfileController>().refresh());
    });
  }

  /// 跳转外部课程或增值服务链接，无法拉起浏览器时给予轻提示反馈。
  Future<void> _openExternalUrl(String url, String fallbackLabel) async {
    final uri = Uri.tryParse(url);
    if (uri != null && url.startsWith('http')) {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('已打开：$fallbackLabel')));
  }

  /// 执行退出登录并刷新个人中心展示状态。
  Future<void> _handleLogout() async {
    await context.read<AuthController>().logout();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已退出登录')));
    unawaited(context.read<ProfileController>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final controller = context.watch<ProfileController>();
    final theme = context.watch<ThemeController>();
    final isDark = theme.isDark(context);
    final profile = controller.profile;

    if (controller.isLoading && profile == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (controller.errorMessage != null && profile == null) {
      return Scaffold(
        body: StatePlaceholderView(
          icon: Icons.cloud_off_rounded,
          title: '个人中心加载失败',
          subtitle: controller.errorMessage!,
          actionLabel: '重试',
          onAction: controller.refresh,
        ),
      );
    }

    final isDesktop = Responsive.isDesktop(context);
    final horizontalPad = isDesktop ? 24.0 : 12.0;

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.refresh,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 920 : double.infinity,
            ),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop ? horizontalPad : 0,
                      isDesktop ? 20 : 0,
                      isDesktop ? horizontalPad : 0,
                      0,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(isDesktop ? 16 : 0),
                      child: _buildHeader(context, auth, profile, isDark),
                    ),
                  ),
                ),
                if (profile != null && profile.bannerList.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        12,
                        horizontalPad,
                        0,
                      ),
                      child: _buildNoticeBanner(context, profile),
                    ),
                  ),
                if (profile != null && profile.courseList.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        16,
                        horizontalPad,
                        0,
                      ),
                      child: _buildCourseSection(profile, isDesktop: isDesktop),
                    ),
                  ),
                if (profile != null && profile.benefitList.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        16,
                        horizontalPad,
                        0,
                      ),
                      child: _buildBenefitSection(profile),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      16,
                      horizontalPad,
                      24,
                    ),
                    child: _buildSettingsCard(context, theme, isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AuthController auth,
    ProfileModel? profile,
    bool isDark,
  ) {
    final muted =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Stack(
      children: <Widget>[
        Container(
          height: 168,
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
          child: Stack(
            children: <Widget>[
              Positioned(
                right: 14,
                bottom: 8,
                child: Icon(
                  Icons.live_tv_rounded,
                  size: 108,
                  color: Colors.white.withOpacity(0.14),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          auth.isLoggedIn ? '已登录 · course-flag: fa' : '未登录',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.push('/notice'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black.withOpacity(0.2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          size: 16,
                        ),
                        label: const Text('通知', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 108, 12, 0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      AppAvatar(
                        url: profile?.face ?? '',
                        fallbackText: auth.isLoggedIn ? 'FL' : '?',
                        radius: 26,
                        backgroundColor: AppColors.lightTextPrimary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              auth.isLoggedIn
                                  ? (profile?.name ?? auth.userName)
                                  : '点击登录账号',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              auth.isLoggedIn ? '同步收藏与个人中心数据' : '登录后使用点赞、收藏等功能',
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                      if (auth.isLoggedIn)
                        OutlinedButton(
                          onPressed: _handleLogout,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: const Text(
                            '退出登录',
                            style: TextStyle(fontSize: 12),
                          ),
                        )
                      else
                        FilledButton(
                          onPressed: () async {
                            final profileController =
                                context.read<ProfileController>();
                            await context.push('/login');
                            if (mounted) {
                              unawaited(profileController.refresh());
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: const Text(
                            '登录',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      _StatTile(
                        label: '收藏',
                        value: Formatters.count(profile?.favorite ?? 0),
                        onTap: () => context.go('/favorite'),
                      ),
                      _StatTile(
                        label: '点赞',
                        value: Formatters.count(profile?.like ?? 0),
                      ),
                      _StatTile(
                        label: '浏览',
                        value: Formatters.count(profile?.browsing ?? 0),
                      ),
                      _StatTile(
                        label: '金币',
                        value: Formatters.count(profile?.coin ?? 0),
                      ),
                      _StatTile(
                        label: '粉丝',
                        value: Formatters.count(profile?.fans ?? 0),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoticeBanner(BuildContext context, ProfileModel profile) {
    final banner = profile.bannerList.first;
    return InkWell(
      onTap: () => context.push('/notice'),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: <Color>[
              Color(0xFF4F46E5),
              Color(0xFF9333EA),
              Color(0xFFEC4899),
            ],
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    banner.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (banner.subtitle.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      banner.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.86),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '查看',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseSection(ProfileModel profile, {bool isDesktop = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            '职场进阶',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: profile.courseList.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 4 : 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: isDesktop ? 1.75 : 2.1,
          ),
          itemBuilder: (_, index) {
            final course = profile.courseList[index];
            final colors = _courseGradients[index % _courseGradients.length];
            return InkWell(
              onTap: () => _openExternalUrl(course.url, course.name),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '推荐课程',
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                    Text(
                      course.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBenefitSection(ProfileModel profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            '增值服务',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        Row(
          children: profile.benefitList.map((benefit) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _openExternalUrl(benefit.url, benefit.name),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: Text(
                          benefit.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(
    BuildContext context,
    ThemeController theme,
    bool isDark,
  ) {
    return Card(
      child: Column(
        children: <Widget>[
          SwitchListTile(
            value: isDark,
            activeColor: AppColors.primary,
            title: const Text(
              '深色模式',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              '本地主题实时切换与持久化',
              style: TextStyle(fontSize: 12),
            ),
            onChanged: (_) => theme.toggleDarkMode(context),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text(
              '新账号注册',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              '前往注册页面创建新账号',
              style: TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/register'),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: <Widget>[
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: onTap != null ? AppColors.primary : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 12, color: muted)),
            ],
          ),
        ),
      ),
    );
  }
}
