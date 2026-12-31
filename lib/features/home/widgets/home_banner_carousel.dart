import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/widgets/app_network_image.dart';
import '../../../data/models/banner_model.dart';

/// 推荐页轮播 Banner 组件：
/// - 手机窄屏（< 820px）：自动轮播 PageView；
/// - 电脑宽屏（>= 820px）：左主图 + 右侧双推荐分栏展示，避免横幅过宽变形。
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

  static const List<List<Color>> _gradients = <List<Color>>[
    <Color>[Color(0xFFFB7299), Color(0xFFF43F5E), Color(0xFFFB923C)],
    <Color>[Color(0xFF2563EB), Color(0xFF4F46E5), Color(0xFF06B6D4)],
    <Color>[Color(0xFF7C3AED), Color(0xFFC026D3), Color(0xFFFB7299)],
  ];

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
        if (constraints.maxWidth >= 820 && widget.banners.length >= 2) {
          final mainBanner = widget.banners.first;
          final sideBanners = widget.banners.skip(1).take(2).toList();
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 196,
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: 7,
                    child: _buildBannerCard(mainBanner, 0, isLarge: true),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: List<Widget>.generate(sideBanners.length, (i) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                            child: _buildBannerCard(
                              sideBanners[i],
                              i + 1,
                              isLarge: false,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          height: 154,
          child: Stack(
            children: <Widget>[
              PageView.builder(
                controller: _pageController,
                itemCount: widget.banners.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _buildBannerCard(
                      widget.banners[index],
                      index,
                      isLarge: true,
                    ),
                  );
                },
              ),
              Positioned(
                left: 28,
                bottom: 12,
                child: Row(
                  children:
                      List<Widget>.generate(widget.banners.length, (index) {
                    final active = index == _currentIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.only(right: 5),
                      width: active ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.white
                            : Colors.white.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBannerCard(
    BannerModel banner,
    int colorIndex, {
    required bool isLarge,
  }) {
    final colors = _gradients[colorIndex % _gradients.length];
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => widget.onBannerTap(banner),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.first.withOpacity(0.24),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned(
                right: -24,
                top: -24,
                child: Container(
                  width: isLarge ? 132 : 84,
                  height: isLarge ? 132 : 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.14),
                  ),
                ),
              ),
              if (banner.cover.isNotEmpty)
                AppNetworkImage(
                  url: banner.cover,
                  seed: banner.id,
                  showPlayOverlay: false,
                ),
              if (banner.cover.isNotEmpty)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.32),
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(isLarge ? 18 : 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                        ),
                      ),
                      child: Text(
                        banner.isVideo ? '推荐专题' : '官方通知',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          banner.title,
                          maxLines: isLarge ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isLarge ? 16 : 13,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        if (isLarge && banner.subtitle.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            banner.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.88),
                              fontSize: 12,
                            ),
                          ),
                        ],
                        if (isLarge) const SizedBox(height: 10),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
