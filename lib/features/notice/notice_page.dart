import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/load_more_footer.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/banner_model.dart';
import 'notice_controller.dart';

/// 通知中心页面（只读）：顶部展示置顶 Banner 通知，下方为支持下拉刷新与触底分页的通知列表。
class NoticePage extends StatefulWidget {
  const NoticePage({super.key});

  @override
  State<NoticePage> createState() => _NoticePageState();
}

class _NoticePageState extends State<NoticePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<NoticeController>().refresh());
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 180) {
      unawaited(context.read<NoticeController>().loadMore());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// 点击包含外部链接的通知条目时调用系统浏览器打开。
  Future<void> _openNotice(BannerModel notice) async {
    if (!notice.url.startsWith('http')) return;
    final uri = Uri.tryParse(notice.url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NoticeController>();

    return Scaffold(
      appBar: AppBar(title: const Text('通知中心')),
      body: _buildBody(context, controller),
    );
  }

  Widget _buildBody(BuildContext context, NoticeController controller) {
    if (controller.isLoading && controller.notices.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (controller.errorMessage != null && controller.notices.isEmpty) {
      return StatePlaceholderView(
        icon: Icons.notifications_off_outlined,
        title: '通知加载失败',
        subtitle: controller.errorMessage!,
        actionLabel: '重试',
        onAction: controller.refresh,
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final subtle =
        isDark ? AppColors.darkTextSubtle : AppColors.lightTextSubtle;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: controller.refresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: <Widget>[
              if (controller.bannerNotices.isNotEmpty) ...<Widget>[
                _TopBannerCard(
                  notice: controller.bannerNotices.first,
                  onTap: () => _openNotice(controller.bannerNotices.first),
                ),
                const SizedBox(height: 12),
              ],
              ...controller.notices.map(
                (notice) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _openNotice(notice),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    notice.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (notice.createTime.isNotEmpty) ...<Widget>[
                                  const SizedBox(width: 8),
                                  Text(
                                    notice.createTime.length >= 10
                                        ? notice.createTime.substring(5)
                                        : notice.createTime,
                                    style:
                                        TextStyle(fontSize: 11, color: subtle),
                                  ),
                                ],
                              ],
                            ),
                            if (notice.subtitle.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 6),
                              Text(
                                notice.subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: muted,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              LoadMoreFooter(
                isLoading: controller.isLoadingMore,
                hasMore: controller.hasMore,
                itemCount: controller.notices.length,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBannerCard extends StatelessWidget {
  const _TopBannerCard({
    required this.notice,
    required this.onTap,
  });

  final BannerModel notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFFB7299), Color(0xFF9333EA)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '置顶通知',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  notice.createTime,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              notice.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (notice.subtitle.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                notice.subtitle,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
