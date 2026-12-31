import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/load_more_footer.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/skeleton_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/video_card.dart';
import '../auth/auth_controller.dart';
import '../profile/profile_controller.dart';
import 'favorite_controller.dart';

/// 我的收藏页面：展示当前账号收藏的视频，支持下拉刷新、触底分页、取消收藏与未登录引导。
class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final ScrollController _scrollController = ScrollController();
  bool? _lastLoggedIn;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _lastLoggedIn = context.read<AuthController>().isLoggedIn;
      unawaited(context.read<FavoriteController>().refresh());
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 180) {
      unawaited(context.read<FavoriteController>().loadMore());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _undoRemove(String vid) async {
    if (!mounted || !context.read<AuthController>().isLoggedIn) return;
    try {
      await context.read<FavoriteController>().restoreFavorite(vid);
      if (mounted) unawaited(context.read<ProfileController>().refresh());
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _removeFavorite(String vid) async {
    try {
      await context.read<FavoriteController>().removeFavorite(vid);
      if (!mounted) return;
      unawaited(context.read<ProfileController>().refresh());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('已取消收藏'),
            action: SnackBarAction(
              label: '撤销',
              textColor: AppColors.primaryLight,
              onPressed: () => _undoRemove(vid),
            ),
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final controller = context.watch<FavoriteController>();

    // 监听全局登录态变化：登录或退出后自动刷新收藏列表
    if (_lastLoggedIn != null && _lastLoggedIn != auth.isLoggedIn) {
      _lastLoggedIn = auth.isLoggedIn;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(controller.refresh());
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: MediaQuery.sizeOf(context).width >= 600 ? 24 : 16,
        toolbarHeight: 64,
        title: SectionHeading(
          '我的收藏',
          icon: Icons.star_rounded,
          count:
              auth.isLoggedIn && !controller.needLogin && !controller.isLoading
                  ? controller.videos.length
                  : null,
        ),
        actions: <Widget>[
          if (auth.isLoggedIn)
            IconButton(
              tooltip: '刷新收藏',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: controller.refresh,
            ),
          const SizedBox(width: 10),
        ],
      ),
      body: _buildBody(context, auth, controller),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AuthController auth,
    FavoriteController controller,
  ) {
    if (!auth.isLoggedIn || controller.needLogin) {
      return StatePlaceholderView(
        icon: Icons.star_rounded,
        title: '登录后查看收藏视频',
        subtitle: '把喜欢的视频留在这里，方便下次再看。',
        actionLabel: '立即登录',
        onAction: () async {
          await context.push('/login');
          if (mounted) unawaited(controller.refresh());
        },
      );
    }

    if (controller.isLoading && controller.videos.isEmpty) {
      return const VideoListSkeleton();
    }

    if (controller.errorMessage != null && controller.videos.isEmpty) {
      return StatePlaceholderView(
        icon: Icons.wifi_off_rounded,
        title: '收藏列表加载失败',
        subtitle: controller.errorMessage!,
        actionLabel: '重试',
        onAction: controller.refresh,
      );
    }

    if (controller.videos.isEmpty) {
      return StatePlaceholderView(
        icon: Icons.star_border_rounded,
        title: '暂无收藏视频',
        subtitle: '在视频详情页点击「收藏」即可同步到这里',
        actionLabel: '去首页逛逛',
        onAction: () => context.go('/home'),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: controller.refresh,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          VideoListSliver(
            itemCount: controller.videos.length,
            itemBuilder: (context, index) {
              final video = controller.videos[index];
              return VideoListCard(
                video: video,
                onTap: () async {
                  await context.push('/video/${video.vid}', extra: video);
                  if (mounted) unawaited(controller.refresh());
                },
                trailing: IconButton(
                  tooltip: '取消收藏',
                  onPressed: () => _removeFavorite(video.vid),
                  icon: Icon(Icons.star_rounded, color: context.accent),
                ),
              );
            },
          ),
          SliverToBoxAdapter(
            child: LoadMoreFooter(
              onLoadMore: () => controller.loadMore(),
              isLoading: controller.isLoadingMore,
              hasMore: controller.hasMore,
              itemCount: controller.videos.length,
            ),
          ),
        ],
      ),
    );
  }
}
