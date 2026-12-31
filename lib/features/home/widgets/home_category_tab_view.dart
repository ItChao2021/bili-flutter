import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/load_more_footer.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/video_card.dart';
import '../../../data/models/banner_model.dart';
import '../home_controller.dart';
import 'home_banner_carousel.dart';

/// Keep-alive feed view for a single Home category tab with pull-to-refresh
/// and automatic infinite scroll loading near the bottom.
class HomeCategoryTabView extends StatefulWidget {
  const HomeCategoryTabView({
    super.key,
    required this.categoryName,
  });

  final String categoryName;

  @override
  State<HomeCategoryTabView> createState() => _HomeCategoryTabViewState();
}

class _HomeCategoryTabViewState extends State<HomeCategoryTabView>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context
            .read<HomeController>()
            .ensureCategoryLoaded(widget.categoryName),
      );
    });
  }

  /// Triggers automatic pagination when the viewport nears the bottom edge.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Prefetch 180 logical pixels before reaching maxScrollExtent for seamless scrolling.
    if (position.pixels >= position.maxScrollExtent - 180) {
      unawaited(context.read<HomeController>().loadMore(widget.categoryName));
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _handleBannerTap(BannerModel banner) async {
    if (banner.isVideo && banner.url.isNotEmpty) {
      unawaited(context.push('/video/${banner.url}'));
      return;
    }
    if (banner.url.startsWith('http')) {
      final uri = Uri.tryParse(banner.url);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }
    if (mounted) {
      unawaited(context.push('/notice'));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = context.watch<HomeController>();
    final feed = controller.feedFor(widget.categoryName);
    final isRecommend = widget.categoryName == HomeController.recommendCategory;

    if (feed.isInitialLoading && feed.videos.isEmpty) {
      return const SingleChildScrollView(child: HomeGridSkeleton());
    }

    if (feed.errorMessage != null && feed.videos.isEmpty) {
      return StatePlaceholderView(
        icon: Icons.wifi_off_rounded,
        title: '加载失败',
        subtitle: feed.errorMessage!,
        actionLabel: '重新加载',
        onAction: () => controller.refreshCategory(widget.categoryName),
      );
    }

    if (feed.videos.isEmpty) {
      return StatePlaceholderView(
        icon: Icons.movie_filter_outlined,
        title: '暂无视频内容',
        subtitle: '下拉刷新重试或切换其他频道看看',
        actionLabel: '刷新',
        onAction: () => controller.refreshCategory(widget.categoryName),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => controller.refreshCategory(widget.categoryName),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = Responsive.homeGridColumns(constraints.maxWidth);
          final isWide = columns > 2;
          final hPad = isWide ? 20.0 : 12.0;
          final spacing = isWide ? 14.0 : 10.0;

          return CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              if (isRecommend && controller.banners.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: isWide ? 18 : 12,
                      bottom: isWide ? 6 : 4,
                    ),
                    child: HomeBannerCarousel(
                      banners: controller.banners,
                      onBannerTap: _handleBannerTap,
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 4),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    childAspectRatio: isWide ? 0.92 : 0.86,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final video = feed.videos[index];
                      return VideoGridCard(
                        video: video,
                        onTap: () =>
                            context.push('/video/${video.vid}', extra: video),
                      );
                    },
                    childCount: feed.videos.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: LoadMoreFooter(
                  isLoading: feed.isLoadingMore,
                  hasMore: feed.hasMore,
                  itemCount: feed.videos.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
