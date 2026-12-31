import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/load_more_footer.dart';
import '../../core/widgets/skeleton_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/video_card.dart';
import '../../data/models/ranking_model.dart';
import 'ranking_controller.dart';

/// 排行榜主界面：对应 `GET /fa/ranking`，包含「最热」「最新」「收藏」三个子榜单。
class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: RankingSort.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('排行榜'),
          bottom: TabBar(
            tabs: RankingSort.values
                .map((sort) => Tab(text: sort.label))
                .toList(),
          ),
        ),
        body: TabBarView(
          children: RankingSort.values
              .map((sort) => _RankingTabView(sort: sort))
              .toList(),
        ),
      ),
    );
  }
}

class _RankingTabView extends StatefulWidget {
  const _RankingTabView({required this.sort});

  final RankingSort sort;

  @override
  State<_RankingTabView> createState() => _RankingTabViewState();
}

class _RankingTabViewState extends State<_RankingTabView>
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
      unawaited(context.read<RankingController>().ensureLoaded(widget.sort));
    });
  }

  /// 监听滚动位置，距离底部不足 180px 时自动触发下一页加载。
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 180) {
      unawaited(context.read<RankingController>().loadMore(widget.sort));
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = context.watch<RankingController>();
    final tabState = controller.stateFor(widget.sort);

    if (tabState.isInitialLoading && tabState.videos.isEmpty) {
      return const VideoListSkeleton();
    }

    if (tabState.errorMessage != null && tabState.videos.isEmpty) {
      return StatePlaceholderView(
        icon: Icons.wifi_off_rounded,
        title: '排行榜加载失败',
        subtitle: tabState.errorMessage!,
        actionLabel: '重试',
        onAction: () => controller.refresh(widget.sort),
      );
    }

    if (tabState.videos.isEmpty) {
      return StatePlaceholderView(
        icon: Icons.local_fire_department_outlined,
        title: '暂无排行数据',
        subtitle: '下拉刷新重新获取最新榜单',
        actionLabel: '刷新',
        onAction: () => controller.refresh(widget.sort),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => controller.refresh(widget.sort),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns =
              Responsive.horizontalListColumns(constraints.maxWidth);
          final isWide = columns > 1;
          final pad = isWide ? 20.0 : 12.0;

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
                          (context, index) {
                            final video = tabState.videos[index];
                            return VideoListCard(
                              video: video,
                              rankIndex: index + 1,
                              onTap: () => context.push(
                                '/video/${video.vid}',
                                extra: video,
                              ),
                            );
                          },
                          childCount: tabState.videos.length,
                        ),
                      )
                    : SliverList.separated(
                        itemCount: tabState.videos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final video = tabState.videos[index];
                          return VideoListCard(
                            video: video,
                            rankIndex: index + 1,
                            onTap: () => context.push(
                              '/video/${video.vid}',
                              extra: video,
                            ),
                          );
                        },
                      ),
              ),
              SliverToBoxAdapter(
                child: LoadMoreFooter(
                  isLoading: tabState.isLoadingMore,
                  hasMore: tabState.hasMore,
                  itemCount: tabState.videos.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
