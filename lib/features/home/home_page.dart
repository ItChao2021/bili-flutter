import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/skeleton_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../auth/auth_controller.dart';
import 'home_controller.dart';
import 'widgets/home_category_tab_view.dart';
import 'widgets/video_search.dart';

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
    final tabBar = ChannelTabs(
      labels: categories.map((c) => c.name).toList(),
      inset: isDesktop ? 0 : 12,
    );

    // 使用 categories.length 作为 Key，确保分类数动态变化时安全重建 TabController
    return DefaultTabController(
      key: ValueKey<int>(categories.length),
      length: categories.length,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: isDesktop
            ? AppBar(
                centerTitle: false,
                automaticallyImplyLeading: false,
                titleSpacing: 22,
                title: tabBar,
                toolbarHeight: 60,
                actions: <Widget>[
                  const Center(child: VideoSearchButton()),
                  Builder(
                      builder: (ctx) => IconButton(
                            tooltip: '刷新当前频道',
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            onPressed: () async {
                              final category =
                                  categories[DefaultTabController.of(ctx).index]
                                      .name;
                              await controller.refreshCategory(category);
                              if (!ctx.mounted) return;
                              final error =
                                  controller.feedFor(category).errorMessage;
                              ScaffoldMessenger.of(ctx)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(SnackBar(
                                    content: Text(error ?? '已刷新「$category」'),
                                    duration: const Duration(seconds: 2)));
                            },
                          )),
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
      titleSpacing: 16,
      toolbarHeight: 56,
      title: Row(
        children: <Widget>[
          const AppLogo(size: 34),
          const SizedBox(width: 9),
          if (MediaQuery.sizeOf(context).width >= 370)
            SizedBox(
              width: 72,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'bilibili',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: AppColors.primary,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.1,
                      ),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
              flex: 2,
              child: Align(
                  alignment: Alignment.centerRight,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: const SizedBox(
                        width: double.infinity, child: VideoSearchButton()),
                  ))),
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
          tooltip: '个人中心',
          onPressed: () => context.go('/profile'),
          padding: EdgeInsets.zero,
          icon: CircleAvatar(
            radius: 17,
            backgroundColor:
                isDark ? AppColors.primarySoftDark : AppColors.primarySoftLight,
            child: Icon(
              auth.isLoggedIn
                  ? Icons.person_rounded
                  : Icons.person_outline_rounded,
              color: isDark ? AppColors.primaryLight : AppColors.primaryInk,
              size: 21,
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
      bottom: bottom,
    );
  }
}
