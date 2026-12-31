import 'package:flutter/material.dart';

import '../../data/models/video_model.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'app_network_image.dart';

/// 首页双列/多列视频卡片：
/// - 手机端：清晰 16:10 封面 + 播放/评论角标 + 分区与 UP 主；
/// - 电脑端：支持鼠标悬停封面微缩放、边框高亮与柔和阴影抬升。
class VideoGridCard extends StatefulWidget {
  const VideoGridCard({
    super.key,
    required this.video,
    required this.onTap,
  });

  final VideoModel video;
  final VoidCallback onTap;

  @override
  State<VideoGridCard> createState() => _VideoGridCardState();
}

class _VideoGridCardState extends State<VideoGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surface = Theme.of(context).colorScheme.surface;
    final baseBorder = Theme.of(context).dividerColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered ? AppColors.primary.withOpacity(0.55) : baseBorder,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(
                _hovered ? (isDark ? 0.38 : 0.1) : (isDark ? 0.2 : 0.04),
              ),
              blurRadius: _hovered ? 16 : 8,
              offset: Offset(0, _hovered ? 6 : 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      AnimatedScale(
                        scale: _hovered ? 1.04 : 1.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child:
                            AppNetworkImage(url: video.cover, seed: video.vid),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Colors.transparent,
                                Colors.black.withOpacity(0.72),
                              ],
                              stops: const <double>[0.48, 1.0],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 6,
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.play_circle_outline_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              Formatters.count(video.view),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 12,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              Formatters.count(video.reply),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                Formatters.duration(video.duration),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontFeatures: <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          video.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            color: _hovered ? AppColors.primary : null,
                          ),
                        ),
                        Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: Theme.of(context).dividerColor,
                                ),
                              ),
                              child: Text(
                                'UP',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: muted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                video.owner.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.primarySoftDark
                                    : AppColors.primarySoftLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                video.tname,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 通用横向视频卡片：复用于排行榜（支持 Top 1/2/3 奖牌）、收藏夹与视频详情相关推荐，带桌面悬停高亮。
class VideoListCard extends StatefulWidget {
  const VideoListCard({
    super.key,
    required this.video,
    required this.onTap,
    this.rankIndex,
    this.trailing,
  });

  final VideoModel video;
  final VoidCallback onTap;
  final int? rankIndex;
  final Widget? trailing;

  @override
  State<VideoListCard> createState() => _VideoListCardState();
}

class _VideoListCardState extends State<VideoListCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surface = Theme.of(context).colorScheme.surface;
    final baseBorder = Theme.of(context).dividerColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered ? AppColors.primary.withOpacity(0.5) : baseBorder,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(
                _hovered ? (isDark ? 0.34 : 0.08) : (isDark ? 0.16 : 0.03),
              ),
              blurRadius: _hovered ? 12 : 6,
              offset: Offset(0, _hovered ? 4 : 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 138,
                    height: 86,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          AnimatedScale(
                            scale: _hovered ? 1.04 : 1.0,
                            duration: const Duration(milliseconds: 220),
                            child: AppNetworkImage(
                              url: video.cover,
                              seed: video.vid,
                            ),
                          ),
                          if (widget.rankIndex != null)
                            Positioned(
                              left: 6,
                              top: 6,
                              child: _RankBadge(rank: widget.rankIndex!),
                            ),
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.58),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                Formatters.duration(video.duration),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontFeatures: <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: SizedBox(
                      height: 86,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            video.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.32,
                              color: _hovered ? AppColors.primary : null,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'UP · ${video.owner.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: <Widget>[
                                  Text(
                                    '播放 ${Formatters.count(video.view)}',
                                    style:
                                        TextStyle(fontSize: 12, color: muted),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '赞 ${Formatters.count(video.like)}',
                                    style:
                                        TextStyle(fontSize: 12, color: muted),
                                  ),
                                  const Spacer(),
                                  if (widget.trailing != null) widget.trailing!,
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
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

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final (List<Color> colors, Color textColor) = switch (rank) {
      1 => (
          <Color>[AppColors.goldStart, AppColors.goldEnd],
          const Color(0xFF451A03),
        ),
      2 => (
          <Color>[AppColors.silverStart, AppColors.silverEnd],
          const Color(0xFF0F172A),
        ),
      3 => (<Color>[AppColors.bronzeStart, AppColors.bronzeEnd], Colors.white),
      _ => (<Color>[Colors.black87, Colors.black54], Colors.white),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(6),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        'TOP $rank',
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
