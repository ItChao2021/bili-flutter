import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/video_card.dart';
import '../../data/models/video_model.dart';
import '../../data/repositories/video_repository.dart';
import '../favorite/favorite_controller.dart';
import '../profile/profile_controller.dart';
import 'video_detail_controller.dart';
import 'widgets/bili_video_player.dart';

/// 视频详情页面（响应式）：
/// - 手机窄屏（< 920px）：顶部 16:9 播放器 + 下方简介与相关推荐；
/// - 电脑宽屏（>= 920px）：左侧播放器与简介 + 右侧常驻 UP 主与相关推荐双栏布局。
class VideoDetailPage extends StatelessWidget {
  const VideoDetailPage({
    super.key,
    required this.vid,
    this.initialVideo,
  });

  final String vid;
  final VideoModel? initialVideo;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<VideoDetailController>(
      key: ValueKey<String>(vid),
      create: (context) => VideoDetailController(
        repository: context.read<VideoRepository>(),
        vid: vid,
        initialVideo: initialVideo,
      )..load(),
      child: const _VideoDetailView(),
    );
  }
}

class _VideoDetailView extends StatefulWidget {
  const _VideoDetailView();

  @override
  State<_VideoDetailView> createState() => _VideoDetailViewState();
}

class _VideoDetailViewState extends State<_VideoDetailView> {
  bool _expandDesc = false;

  void _navigateBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  /// 处理点赞/取消点赞，未登录时拦截并跳转登录页，成功后同步个人中心计数。
  Future<void> _onToggleLike() async {
    final controller = context.read<VideoDetailController>();
    try {
      final liked = await controller.toggleLike();
      if (!mounted) return;
      _showToast(liked ? '点赞成功' : '已取消点赞');
      unawaited(context.read<ProfileController>().refresh());
    } on NeedLoginException catch (e) {
      if (!mounted) return;
      _showToast(e.message);
      await context.push('/login');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showToast(e.message);
    }
  }

  /// 处理收藏/取消收藏，未登录时拦截并跳转登录页，成功后同步收藏页与个人中心。
  Future<void> _onToggleFavorite() async {
    final controller = context.read<VideoDetailController>();
    try {
      final favorited = await controller.toggleFavorite();
      if (!mounted) return;
      _showToast(favorited ? '已添加到收藏列表' : '已取消收藏');
      unawaited(context.read<FavoriteController>().refresh());
      unawaited(context.read<ProfileController>().refresh());
    } on NeedLoginException catch (e) {
      if (!mounted) return;
      _showToast(e.message);
      await context.push('/login');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showToast(e.message);
    }
  }

  /// 调用系统剪贴板复制视频标题与 VID 作为本地分享能力。
  Future<void> _onShare(VideoModel video) async {
    await Clipboard.setData(
      ClipboardData(text: '${video.title} (${video.vid})'),
    );
    if (!mounted) return;
    _showToast('已复制视频信息到剪贴板');
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VideoDetailController>();
    final video = controller.video;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final subtle =
        isDark ? AppColors.darkTextSubtle : AppColors.lightTextSubtle;
    final isSplit = Responsive.isDetailSplit(context);

    final player = BiliVideoPlayer(
      videoUrl: video?.url ?? '',
      coverUrl: video?.cover ?? '',
      vid: controller.vid,
      title: video?.title ?? '',
      durationSeconds: video?.duration ?? 0,
      onBack: _navigateBack,
    );

    if (isSplit) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: false,
          leading: IconButton(
            tooltip: '返回',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: _navigateBack,
          ),
          title: Text(
            video?.title ?? controller.vid,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          actions: <Widget>[
            if (video != null)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '分区：${video.tname}',
                    style: TextStyle(fontSize: 12, color: subtle),
                  ),
                ),
              ),
          ],
        ),
        body: _buildDesktopSplitBody(
          context,
          controller,
          video,
          player,
          muted,
          subtle,
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: <Widget>[
          player,
          Container(
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '视频简介',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    SizedBox(
                      width: 24,
                      height: 2.5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                    ),
                  ],
                ),
                if (video != null)
                  Text(
                    '分区：${video.tname}',
                    style: TextStyle(fontSize: 12, color: subtle),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildMobileBody(context, controller, video, muted, subtle),
          ),
        ],
      ),
    );
  }

  /// 桌面端左右双栏：左侧 65% 放圆角播放器与简介操作栏，右侧固定 360px 放 UP 主与相关推荐。
  Widget _buildDesktopSplitBody(
    BuildContext context,
    VideoDetailController controller,
    VideoModel? video,
    Widget player,
    Color muted,
    Color subtle,
  ) {
    if (controller.isLoading && video == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (controller.errorMessage != null && video == null) {
      return StatePlaceholderView(
        icon: Icons.error_outline_rounded,
        title: '视频详情加载失败',
        subtitle: controller.errorMessage!,
        actionLabel: '重新加载',
        onAction: controller.load,
      );
    }
    if (video == null) return const SizedBox.shrink();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1360),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: player,
                      ),
                      const SizedBox(height: 14),
                      _buildInfoAndActionCard(
                        context,
                        controller,
                        video,
                        muted,
                        subtle,
                        alwaysShowDesc: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              SizedBox(
                width: 360,
                child: ListView(
                  children: <Widget>[
                    _buildOwnerCard(context, video, muted),
                    const SizedBox(height: 14),
                    if (controller.relatedVideos.isNotEmpty) ...<Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Padding(
                            padding: EdgeInsets.only(left: 2, bottom: 10),
                            child: Text(
                              '相关推荐',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              '${controller.relatedVideos.length} 个视频',
                              style: TextStyle(fontSize: 12, color: subtle),
                            ),
                          ),
                        ],
                      ),
                      ...controller.relatedVideos.map(
                        (related) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: VideoListCard(
                            video: related,
                            onTap: () => context.pushReplacement(
                              '/video/${related.vid}',
                              extra: related,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileBody(
    BuildContext context,
    VideoDetailController controller,
    VideoModel? video,
    Color muted,
    Color subtle,
  ) {
    if (controller.isLoading && video == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (controller.errorMessage != null && video == null) {
      return StatePlaceholderView(
        icon: Icons.error_outline_rounded,
        title: '视频详情加载失败',
        subtitle: controller.errorMessage!,
        actionLabel: '重新加载',
        onAction: controller.load,
      );
    }

    if (video == null) {
      return const SizedBox.shrink();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: <Widget>[
          _buildOwnerCard(context, video, muted),
          const SizedBox(height: 10),
          _buildInfoAndActionCard(context, controller, video, muted, subtle),
          const SizedBox(height: 16),
          if (controller.relatedVideos.isNotEmpty) ...<Widget>[
            const Padding(
              padding: EdgeInsets.only(left: 2, bottom: 8),
              child: Text(
                '相关推荐',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            ...controller.relatedVideos.map(
              (related) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VideoListCard(
                  video: related,
                  onTap: () => context.pushReplacement(
                    '/video/${related.vid}',
                    extra: related,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOwnerCard(BuildContext context, VideoModel video, Color muted) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            AppAvatar(
              url: video.owner.face,
              fallbackText: video.owner.name.isNotEmpty
                  ? video.owner.name.substring(0, 1)
                  : 'U',
              radius: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    video.owner.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${Formatters.count(video.owner.fans)} 粉丝',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).inputDecorationTheme.fillColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text('UP主', style: TextStyle(fontSize: 12, color: muted)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoAndActionCard(
    BuildContext context,
    VideoDetailController controller,
    VideoModel video,
    Color muted,
    Color subtle, {
    bool alwaysShowDesc = false,
  }) {
    final showDesc = alwaysShowDesc || _expandDesc;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InkWell(
              onTap: alwaysShowDesc
                  ? null
                  : () => setState(() => _expandDesc = !_expandDesc),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      video.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (!alwaysShowDesc) ...<Widget>[
                    const SizedBox(width: 8),
                    Icon(
                      _expandDesc
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: muted,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: <Widget>[
                Text(
                  '播放 ${Formatters.count(video.view)}',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                Text(
                  '评论 ${Formatters.count(video.reply)}',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                Text(
                  Formatters.date(video.pubdate),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
            if (showDesc && video.desc.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Text(
                video.desc,
                style: TextStyle(fontSize: 13, color: muted, height: 1.5),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                _ActionItem(
                  icon: controller.isLike
                      ? Icons.thumb_up_rounded
                      : Icons.thumb_up_outlined,
                  label: Formatters.count(video.like),
                  active: controller.isLike,
                  onTap: _onToggleLike,
                ),
                _ActionItem(
                  icon: controller.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  label: Formatters.count(video.favorite),
                  active: controller.isFavorite,
                  onTap: _onToggleFavorite,
                ),
                _ActionItem(
                  icon: Icons.monetization_on_outlined,
                  label: Formatters.count(video.coin),
                  active: false,
                  mutedColor: subtle,
                ),
                _ActionItem(
                  icon: Icons.share_outlined,
                  label: Formatters.count(video.share),
                  active: false,
                  onTap: () => _onShare(video),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.active,
    this.onTap,
    this.mutedColor,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;
  final Color? mutedColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = mutedColor ??
        (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final color = active ? AppColors.primary : defaultColor;
    final activeBg =
        isDark ? AppColors.primarySoftDark : AppColors.primarySoftLight;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: active ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: <Widget>[
                  Icon(icon, size: 22, color: color),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
