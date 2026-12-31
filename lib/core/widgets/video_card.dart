import 'package:flutter/material.dart';

import '../../data/models/video_model.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import 'app_network_image.dart';

/// 首页视频卡片，封面独立裁切，悬停时放大并突出标题。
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (value) => setState(() => _hovered = value),
        borderRadius: BorderRadius.circular(13),
        hoverColor: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: HomeGridLayout.coverRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _hovered ? 1.045 : 1,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: AppNetworkImage(
                        url: video.cover,
                        seed: video.vid,
                        showPlayOverlay: false,
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xC0000010)],
                          stops: [0.52, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 7,
                      left: 8,
                      right: 8,
                      child: DefaultTextStyle.merge(
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.play_circle_outline_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(Formatters.count(video.view)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 58),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child:
                                    Text(Formatters.duration(video.duration)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              video.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: HomeGridLayout.titleSize,
                fontWeight: FontWeight.w600,
                height: HomeGridLayout.titleHeight,
                color: _hovered
                    ? (isDark ? AppColors.primaryLight : AppColors.primaryInk)
                    : null,
              ),
            ),
            const Spacer(),
            DefaultTextStyle.merge(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: HomeGridLayout.bylineSize,
                height: 1.4,
                color: muted,
              ),
              child: Row(
                children: [
                  Icon(Icons.person_outline_rounded, size: 16, color: muted),
                  const SizedBox(width: 3),
                  Expanded(flex: 2, child: Text(video.owner.name)),
                  if (MediaQuery.sizeOf(context).width >= 600 &&
                      video.tname.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(video.tname),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 排行和收藏共用的自适应列表。每行按文字实际高度排版。
class VideoListSliver extends StatelessWidget {
  const VideoListSliver({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = Responsive.horizontalListColumns(width);
        final inset = ((width - 1320) / 2)
            .clamp(width >= 600 ? 24.0 : 16.0, double.infinity);
        return SliverPadding(
          padding: EdgeInsets.fromLTRB(inset, 16, inset, 8),
          sliver: SliverList.separated(
            itemCount: (itemCount / columns).ceil(),
            separatorBuilder: (_, __) => const SizedBox(height: 20),
            itemBuilder: (context, row) {
              final index = row * columns;
              if (columns == 1) return itemBuilder(context, index);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: itemBuilder(context, index)),
                  const SizedBox(width: 28),
                  Expanded(
                    child: index + 1 < itemCount
                        ? itemBuilder(context, index + 1)
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// 排行、收藏和相关推荐共用的横向视频卡片。
class VideoListCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final muted = context.mutedText;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        hoverColor: context.accentSurface,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth * 0.41).clamp(92.0, 192.0);
            final info = TextStyle(fontSize: 12, height: 1.35, color: muted);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: width,
                  child: AspectRatio(
                    aspectRatio: HomeGridLayout.coverRatio,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AppNetworkImage(
                            url: video.cover,
                            seed: video.vid,
                            showPlayOverlay: false,
                          ),
                          if (rankIndex != null)
                            Positioned(
                              left: 6,
                              top: 6,
                              child: _RankBadge(rank: rankIndex!),
                            ),
                          Positioned(
                            right: 6,
                            bottom: 5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.68),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                Formatters.duration(video.duration),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  height: 1.12,
                                  fontFeatures: [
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
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: width / HomeGridLayout.coverRatio,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          video.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: width > 155 ? 16 : 14.5,
                            fontWeight: FontWeight.w600,
                            height: 1.34,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    video.owner.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: info,
                                  ),
                                  const SizedBox(height: 3),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.play_circle_outline_rounded,
                                          size: 14,
                                          color: muted,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          Formatters.count(video.view),
                                          style: info,
                                          semanticsLabel:
                                              '播放 ${Formatters.count(video.view)}',
                                        ),
                                        const SizedBox(width: 12),
                                        Icon(
                                          Icons.thumb_up_outlined,
                                          size: 13,
                                          color: muted,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          Formatters.count(video.like),
                                          style: info,
                                          semanticsLabel:
                                              '点赞 ${Formatters.count(video.like)}',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (trailing != null) trailing!,
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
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
    final color = switch (rank) {
      1 => AppColors.primaryInk,
      2 => const Color(0xFFC24F19),
      3 => const Color(0xFF986110),
      _ => const Color(0xC51D2033),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (rank <= 3) ...[
            const Icon(
              Icons.emoji_events_rounded,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 3),
          ],
          Text(
            rank.toString().padLeft(2, '0'),
            semanticsLabel: '第 $rank 名',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.15,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
