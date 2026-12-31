import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/widgets/app_network_image.dart';
import '../../../data/models/banner_model.dart';

/// 推荐页轮播 Banner 组件：
/// - 窄屏：自动轮播 PageView；
/// - 宽屏：左主图 + 右侧双推荐分栏展示，避免横幅过宽变形。
class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({
    super.key,
    required this.banners,
    required this.onBannerTap,
  });

  final List<BannerModel> banners;
  final ValueChanged<BannerModel> onBannerTap;

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  /// Starts a periodic timer to advance banners every 4 seconds.
  void _startAutoPlay() {
    _timer?.cancel();
    if (widget.banners.length <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentIndex + 1) % widget.banners.length;
      unawaited(
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  @override
  void didUpdateWidget(covariant HomeBannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != widget.banners.length) {
      if (_currentIndex >= widget.banners.length) _currentIndex = 0;
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final wide = width >= 800 && widget.banners.length >= 2;
        final height = wide
            ? (width * 0.23).clamp(224.0, 288.0)
            : (width * 0.5).clamp(172.0, 260.0);
        final extra =
            (scale - 1).clamp(0, double.infinity) * (wide ? 160 : 104);
        return SizedBox(
          height: height + extra,
          child: wide
              ? Row(
                  children: [
                    Expanded(
                      flex: widget.banners.length == 2 ? 1 : 2,
                      child: _card(0, large: true),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: _card(
                              1,
                              large: widget.banners.length == 2,
                              compact: widget.banners.length > 2,
                            ),
                          ),
                          if (widget.banners.length >= 3) ...[
                            const SizedBox(height: 12),
                            Expanded(child: _card(2, compact: true)),
                          ],
                        ],
                      ),
                    ),
                  ],
                )
              : PageView.builder(
                  controller: _pageController,
                  itemCount: widget.banners.length,
                  onPageChanged: (index) => _currentIndex = index,
                  itemBuilder: (_, index) => _card(index),
                ),
        );
      },
    );
  }

  Widget _card(int index, {bool large = false, bool compact = false}) {
    final banner = widget.banners[index];
    final padding = large
        ? 24.0
        : compact
            ? 14.0
            : 16.0;
    final count = widget.banners.length;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            url: banner.cover,
            seed: banner.id,
            showPlayOverlay: false,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x540A0A20),
                  Color(0x100A0A20),
                  Color(0xE0090A22),
                ],
                stops: [0, 0.32, 1],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white,
                      size: compact ? 16 : 19,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '推荐专题',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 11 : 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!large && !compact && count > 1)
                      Text.rich(
                        TextSpan(
                          text: (index + 1).toString().padLeft(2, '0'),
                          children: [
                            TextSpan(
                              text: ' / ${count.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  banner.title,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: large
                        ? 22
                        : compact
                            ? 14
                            : 17,
                    height: 1.32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!compact && banner.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    banner.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.87),
                      fontSize: large ? 14 : 12,
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(onTap: () => widget.onBannerTap(banner)),
          ),
        ],
      ),
    );
  }
}
