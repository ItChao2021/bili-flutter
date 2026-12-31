import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/skeleton_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../auth/auth_controller.dart';
import 'home_controller.dart';
import 'widgets/home_category_tab_view.dart';

/// 首页主界面：顶部品牌导航栏 + 动态分类 TabBar + 各频道独立滚动列表。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<HomeController>();
      if (controller.feedFor(HomeController.recommendCategory).videos.isEmpty) {
        unawaited(controller.initialize());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final auth = context.watch<AuthController>();
    final theme = context.watch<ThemeController>();
    final isDark = theme.isDark(context);

    if (controller.isBootstrapping && controller.categories.length <= 1) {
      return Scaffold(
        appBar: _buildAppBar(context, auth, theme, isDark),
        body: const SingleChildScrollView(child: HomeGridSkeleton()),
      );
    }

    if (controller.bootstrapError != null &&
        controller.feedFor(HomeController.recommendCategory).videos.isEmpty) {
      return Scaffold(
        appBar: _buildAppBar(context, auth, theme, isDark),
        body: StatePlaceholderView(
          icon: Icons.cloud_off_rounded,
          title: '首页加载失败',
          subtitle: controller.bootstrapError!,
          actionLabel: '重试',
          onAction: controller.initialize,
        ),
      );
    }

    final categories = controller.categories;
    final isDesktop = Responsive.isDesktop(context);
    final tabBar = TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      tabs: categories.map((c) => Tab(text: c.name)).toList(),
    );

    // 使用 categories.length 作为 Key，确保分类数动态变化时安全重建 TabController
    return DefaultTabController(
      key: ValueKey<int>(categories.length),
      length: categories.length,
      child: Scaffold(
        appBar: isDesktop
            ? AppBar(
                centerTitle: false,
                automaticallyImplyLeading: false,
                titleSpacing: 16,
                title: tabBar,
                actions: <Widget>[
                  IconButton(
                    tooltip: '刷新当前频道',
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    onPressed: controller.initialize,
                  ),
                  const SizedBox(width: 12),
                ],
              )
            : _buildAppBar(
                context,
                auth,
                theme,
                isDark,
                bottom: tabBar,
              ),
        body: TabBarView(
          children: categories
              .map((c) => HomeCategoryTabView(categoryName: c.name))
              .toList(),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AuthController auth,
    ThemeController theme,
    bool isDark, {
    PreferredSizeWidget? bottom,
  }) {
    return AppBar(
      centerTitle: false,
      titleSpacing: 14,
      title: Row(
        children: <Widget>[
          GestureDetector(
            onTap: () => context.go('/profile'),
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: <Color>[AppColors.primary, Color(0xFFFF9A9E)],
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                auth.isLoggedIn ? 'FL' : '登',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'bilibili',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.primarySoftDark
                  : AppColors.primarySoftLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Flutter',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        IconButton(
          tooltip: isDark ? '切换浅色模式' : '切换深色模式',
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () => theme.toggleDarkMode(context),
        ),
        IconButton(
          tooltip: '通知中心',
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () => context.push('/notice'),
        ),
        const SizedBox(width: 4),
      ],
      bottom: bottom,
    );
  }
}
