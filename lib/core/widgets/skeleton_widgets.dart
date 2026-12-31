import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'video_card.dart';

/// 呼吸式骨架屏色块：用于频道切换、榜单首屏等加载过渡态。
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  final double height;
  final double? width;
  final BorderRadius borderRadius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkInput
        : AppColors.lightBorder;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 0.95).animate(_controller),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: widget.borderRadius,
        ),
      ),
    );
  }
}

/// 首页网格骨架屏占位组件（按可用宽度自适应 2~5 列）。
class HomeGridSkeleton extends StatelessWidget {
  const HomeGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final layout = HomeGridLayout(
          constraints.maxWidth,
          MediaQuery.textScalerOf(context),
        );
        return GridView.builder(
          padding: EdgeInsets.symmetric(
            horizontal: layout.inset,
            vertical: layout.spacing,
          ),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: layout.columns * 2,
          gridDelegate: layout.delegate,
          itemBuilder: (_, __) => const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: HomeGridLayout.coverRatio,
                child: SkeletonBox(height: double.infinity),
              ),
              SizedBox(height: 10),
              SkeletonBox(height: 14),
              SizedBox(height: 6),
              SkeletonBox(height: 14, width: 110),
              SizedBox(height: 10),
              SkeletonBox(height: 12, width: 72),
            ],
          ),
        );
      },
    );
  }
}

/// 排行榜与收藏页横向列表骨架屏占位组件。
class VideoListSkeleton extends StatelessWidget {
  const VideoListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        VideoListSliver(
          itemCount: 8,
          itemBuilder: (_, __) => const Row(
            children: [
              Expanded(
                flex: 41,
                child: AspectRatio(
                  aspectRatio: HomeGridLayout.coverRatio,
                  child: SkeletonBox(height: double.infinity),
                ),
              ),
              Expanded(
                flex: 59,
                child: Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(height: 14),
                      SizedBox(height: 6),
                      SkeletonBox(height: 14, width: 130),
                      SizedBox(height: 14),
                      SkeletonBox(height: 12, width: 90),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
