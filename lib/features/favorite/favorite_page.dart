import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/load_more_footer.dart';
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

  Future<void> _removeFavorite(String vid) async {
    try {
      await context.read<FavoriteController>().removeFavorite(vid);
      if (!mounted) return;
      unawaited(context.read<ProfileController>().refresh());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('已取消收藏')));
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
      appBar: AppBar(
        title: Text(
          auth.isLoggedIn && !controller.needLogin
              ? '我的收藏 (${controller.videos.length})'
              : '我的收藏',
        ),
        actions: <Widget>[
          IconButton(
            tooltip: '刷新收藏',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.refresh,
          ),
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
        subtitle: '收藏列表接口需要登录凭证（boarding-pass）',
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns =
              Responsive.horizontalListColumns(constraints.maxWidth);
          final isWide = columns > 1;
          final pad = isWide ? 20.0 : 12.0;

          Widget buildCard(int index) {
            final video = controller.videos[index];
            return VideoListCard(
              video: video,
              onTap: () async {
                await context.push('/video/${video.vid}', extra: video);
                if (mounted) unawaited(controller.refresh());
              },
              trailing: InkWell(
                onTap: () => _removeFavorite(video.vid),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: const Text(
                    '取消收藏',
                    style: TextStyle(fontSize: 11, color: AppColors.primary),
                  ),
                ),
              ),
            );
          }

          return CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, pad, pad, 8),
                sliver: isWide
                    ? SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 108,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, index) => buildCard(index),
                          childCount: controller.videos.length,
                        ),
                      )
                    : SliverList.separated(
                        itemCount: controller.videos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) => buildCard(index),
                      ),
              ),
              SliverToBoxAdapter(
                child: LoadMoreFooter(
                  isLoading: controller.isLoadingMore,
                  hasMore: controller.hasMore,
                  itemCount: controller.videos.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
