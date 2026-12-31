import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/cloud_scene.dart';
import '../../core/widgets/section_heading.dart';
import '../../data/models/profile_model.dart';
import '../auth/auth_controller.dart';
import '../favorite/favorite_controller.dart';
import 'profile_controller.dart';

/// 个人资料、互动统计与账号设置。
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _signingOut = false;
  bool _loggedIn = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loggedIn = context.watch<AuthController>().isLoggedIn;
    if (_loggedIn == loggedIn) return;
    _loggedIn = loggedIn;
    if (loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _loggedIn) unawaited(_refresh());
      });
    }
  }

  Future<void> _refresh() async {
    if (!_loggedIn) return;
    await Future.wait([
      context.read<ProfileController>().refresh(),
      context.read<FavoriteController>().refresh(),
    ]);
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出当前账号？'),
        content: const Text('退出后仍可浏览视频，再次登录即可查看收藏。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认退出'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _signingOut = true);
    await context.read<AuthController>().logout();
    if (!mounted) return;
    setState(() => _signingOut = false);
    context.read<ProfileController>().clear();
    context.read<FavoriteController>().clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已退出登录')));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final controller = context.watch<ProfileController>();
    final theme = context.watch<ThemeController>();
    final isDark = theme.isDark(context);
    final profile = auth.isLoggedIn ? controller.profile : null;
    final name = profile?.name ?? auth.userName;
    final surface = Theme.of(context).colorScheme.surface;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(
                  MediaQuery.sizeOf(context).width >= 600 ? 24 : 16,
                ),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child:
                            SectionHeading('个人中心', icon: Icons.person_rounded),
                      ),
                      if (auth.isLoggedIn)
                        IconButton(
                          tooltip: '刷新个人中心',
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: _refresh,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Material(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            const Positioned.fill(
                              child: CloudScene(soft: true),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 34,
                              ),
                              child: Row(
                                children: [
                                  if (auth.isLoggedIn)
                                    AppAvatar(
                                      url: profile?.face ?? '',
                                      fallbackText: name.isEmpty
                                          ? 'B'
                                          : name.characters.first,
                                      radius: 30,
                                    )
                                  else
                                    const AppLogo(size: 52),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          auth.isLoggedIn ? name : '未登录',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          auth.isLoggedIn
                                              ? '已登录'
                                              : '登录后同步点赞与收藏',
                                          style: TextStyle(
                                            color: context.mutedText,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!auth.isLoggedIn) ...[
                                    const SizedBox(width: 6),
                                    FilledButton(
                                      onPressed: () => context.push('/login'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.primaryInk,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                        ),
                                      ),
                                      child: const Text('登录'),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (auth.isLoggedIn && controller.isLoading)
                          const LinearProgressIndicator(minHeight: 2),
                        if (auth.isLoggedIn && controller.errorMessage != null)
                          ListTile(
                            title: const Text('个人资料加载失败'),
                            subtitle: Text(controller.errorMessage!),
                            trailing: TextButton(
                              onPressed: controller.refresh,
                              child: const Text('重试'),
                            ),
                          )
                        else if (profile != null)
                          _ProfileStats(profile: profile),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: const _FavoritePreview(),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.dark_mode_outlined,
                            color: context.accent,
                          ),
                          value: isDark,
                          title: const Text('深色模式'),
                          onChanged: (_) => theme.toggleDarkMode(context),
                        ),
                        if (!auth.isLoggedIn) ...[
                          Divider(
                            height: 1,
                            indent: 56,
                            endIndent: 16,
                            color: Theme.of(context).dividerColor,
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.person_add_alt_rounded,
                              color: context.accent,
                            ),
                            title: const Text('新账号注册'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push('/register'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (auth.isLoggedIn) ...[
                    const SizedBox(height: 22),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: context.mutedText,
                      ),
                      onPressed: _signingOut ? null : _handleLogout,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('退出登录'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.profile});

  final ProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final stats = {
      '收藏': profile.favorite,
      '点赞': profile.like,
      '浏览': profile.browsing,
      '金币': profile.coin,
      '粉丝': profile.fans,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      child: Row(
        children: [
          for (final entry in stats.entries)
            Expanded(
              child: InkWell(
                onTap: entry.key == '收藏' ? () => context.go('/favorite') : null,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Formatters.count(entry.value),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.mutedText,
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
  }
}

class _FavoritePreview extends StatelessWidget {
  const _FavoritePreview();

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthController>().isLoggedIn;
    final favorites = context.watch<FavoriteController>();
    final available =
        loggedIn && !favorites.needLogin && favorites.videos.isNotEmpty;
    return Column(
      children: [
        ListTile(
          leading: Icon(Icons.star_rounded, color: context.accent),
          title:
              const Text('我的收藏', style: TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.go('/favorite'),
        ),
        if (available)
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth > 520 ? 3 : 2;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final video in favorites.videos.take(columns)) ...[
                      if (video != favorites.videos.first)
                        const SizedBox(width: 12),
                      SizedBox(
                        width:
                            (box.maxWidth - 32 - (columns - 1) * 12) / columns,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () =>
                              context.push('/video/${video.vid}', extra: video),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AspectRatio(
                                aspectRatio: 16 / 9,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: AppNetworkImage(
                                    url: video.cover,
                                    seed: video.vid,
                                    showPlayOverlay: false,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                video.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.45,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
