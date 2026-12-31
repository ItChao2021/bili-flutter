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
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/video_card.dart';
import '../../data/models/video_model.dart';
import '../../data/repositories/video_repository.dart';
import '../auth/auth_controller.dart';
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
  bool _acting = false;
  bool _inLogin = false;
  Future<void> _signIn() async {
    setState(() => _inLogin = true);
    try {
      await context.push('/login');
    } finally {
      if (mounted) setState(() => _inLogin = false);
    }
  }

  final _playerKey = GlobalKey();

  void _navigateBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  // 登录前的意图始终是添加。登录后先读取账号状态，避免反向取消已有记录。
  Future<void> _interact({required bool favorite}) async {
    final controller = context.read<VideoDetailController>();
    if (_acting || controller.isLoading) return;
    final label = favorite ? '收藏' : '点赞';
    setState(() => _acting = true);
    try {
      if (!context.read<AuthController>().isLoggedIn) {
        _showToast('登录后将继续$label');
        await _signIn();
        if (!mounted || !context.read<AuthController>().isLoggedIn) return;
        await controller.load();
        if (!mounted) return;
        if (controller.errorMessage != null) {
          _showToast(controller.errorMessage!);
          return;
        }
        if (favorite ? controller.isFavorite : controller.isLike) {
          _showToast('已$label');
          return;
        }
      }
      if (controller.detail == null) {
        _showToast('视频信息加载失败，请刷新后重试');
        return;
      }
      final active = favorite
          ? await controller.toggleFavorite()
          : await controller.toggleLike();
      if (!mounted) return;
      _showToast(active ? '已$label' : '已取消$label');
      if (favorite) unawaited(context.read<FavoriteController>().refresh());
      unawaited(context.read<ProfileController>().refresh());
    } on NeedLoginException catch (e) {
      if (!mounted) return;
      _showToast(e.message);
      await _signIn();
      if (mounted) await controller.load();
    } on ApiException catch (e) {
      if (mounted) _showToast(e.message);
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _copyVideo(VideoModel video) async {
    try {
      await Clipboard.setData(
        ClipboardData(text: '${video.title} (${video.vid})'),
      );
      if (mounted) _showToast('已复制标题和视频编号');
    } catch (_) {
      if (mounted) _showToast('复制失败，请检查剪贴板权限');
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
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
      key: _playerKey,
      showBack: !isSplit,
      suspended: _inLogin,
      videoUrl: video?.url ?? '',
      coverUrl: video?.cover ?? '',
      vid: controller.vid,
      title: video?.title ?? '',
      durationSeconds: video?.duration ?? 0,
      onBack: _navigateBack,
    );

    if (isSplit) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          centerTitle: false,
          leading: IconButton(
            tooltip: '返回',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: _navigateBack,
          ),
          titleTextStyle: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
          actions: [
            IconButton(
              tooltip: '播放快捷键',
              icon: const Icon(Icons.keyboard_outlined),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('播放快捷键'),
                  content: const Text(
                    '空格　播放或暂停\n← / →　后退或前进 10 秒\nF　切换全屏\nEsc　退出全屏',
                    style: TextStyle(height: 2),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('知道了'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          title: const SectionHeading(
            '视频详情',
            icon: Icons.play_circle_fill_rounded,
          ),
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
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: Colors.black,
            child: SizedBox(
              width: double.infinity,
              child: Align(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.62,
                  ),
                  child: player,
                ),
              ),
            ),
          ),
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
              const SizedBox(width: 26),
              SizedBox(
                width: 360,
                child: ListView(
                  children: <Widget>[
                    Material(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildOwnerCard(context, video, muted),
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (controller.relatedVideos.isNotEmpty) ...<Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Padding(
                            padding: EdgeInsets.only(left: 2, bottom: 10),
                            child: Text(
                              '相关推荐',
                              style: TextStyle(
                                fontSize: 17,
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
                          padding: const EdgeInsets.only(bottom: 18),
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: <Widget>[
          _buildOwnerCard(context, video, muted),
          const SizedBox(height: 16),
          _buildInfoAndActionCard(context, controller, video, muted, subtle),
          const SizedBox(height: 8),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          const SizedBox(height: 18),
          if (controller.relatedVideos.isNotEmpty) ...<Widget>[
            const Padding(
              padding: EdgeInsets.only(left: 2, bottom: 8),
              child: Text(
                '相关推荐',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
            ...controller.relatedVideos.map(
              (related) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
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
    return Row(
      children: <Widget>[
        AppAvatar(
          url: video.owner.face,
          fallbackText: video.owner.name.isNotEmpty
              ? video.owner.name.characters.first
              : 'U',
          radius: 22,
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
        if (video.tname.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxWidth: 102),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: context.accentSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              video.tname,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.accent,
              ),
            ),
          ),
      ],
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
    final authenticated = context.watch<AuthController>().isLoggedIn;
    final liked = authenticated && controller.isLike;
    final saved = authenticated && controller.isFavorite;
    final showDesc = alwaysShowDesc || _expandDesc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          onTap: alwaysShowDesc || video.desc.isEmpty
              ? null
              : () => setState(() => _expandDesc = !_expandDesc),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  video.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.42,
                  ),
                ),
              ),
              if (!alwaysShowDesc && video.desc.isNotEmpty) ...<Widget>[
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
            if (showDesc || video.desc.isEmpty) ...[
              Text(
                '投币 ${Formatters.count(video.coin)}',
                style: TextStyle(fontSize: 12, color: subtle),
              ),
              Text(
                '分享 ${Formatters.count(video.share)}',
                style: TextStyle(fontSize: 12, color: subtle),
              ),
            ],
            Text(
              Formatters.date(video.pubdate),
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),
        if (showDesc && video.desc.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          const SizedBox(height: 10),
          Text(
            video.desc,
            style: TextStyle(fontSize: 14, color: muted, height: 1.65),
          ),
        ],
        const SizedBox(height: 12),
        Divider(height: 1, color: Theme.of(context).dividerColor),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            _ActionItem(
              icon: liked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
              hint: liked ? '取消点赞' : '点赞',
              label: '${liked ? "已赞" : "点赞"} ${Formatters.count(video.like)}',
              active: liked,
              onTap: _acting || controller.isLoading
                  ? null
                  : () => _interact(favorite: false),
            ),
            _ActionItem(
              icon: saved ? Icons.star_rounded : Icons.star_border_rounded,
              hint: saved ? '取消收藏' : '收藏',
              label:
                  '${saved ? "已收藏" : "收藏"} ${Formatters.count(video.favorite)}',
              active: saved,
              onTap: _acting || controller.isLoading
                  ? null
                  : () => _interact(favorite: true),
            ),
            _ActionItem(
              icon: Icons.copy_rounded,
              hint: '复制标题和视频编号',
              label: '复制信息',
              active: false,
              onTap: () => _copyVideo(video),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.hint,
    required this.active,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? context.accent : context.mutedText;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Tooltip(
          message: hint,
          child: Material(
            color: active
                ? context.accentSurface
                : Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth >= 146;
                    return Flex(
                      direction: wide ? Axis.horizontal : Axis.vertical,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 22, color: color),
                        SizedBox(width: wide ? 8 : 0, height: wide ? 0 : 4),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth - (wide ? 30 : 0),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: wide ? 14 : 12,
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
