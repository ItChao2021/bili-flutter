import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';

/// 16:9 视频播放器组件（支持无缝横屏/全屏切换）：
/// - 当接口返回有效 `http/https` 视频流时启用官方 [VideoPlayerController] 播放；
/// - 当处于离线/Mock 预览且视频流为空时，自动降级为封面预览与模拟进度条；
/// - 支持播放/暂停、双击切换播放、点击显隐控制栏、拖拽进度、倍速切换（`0.5x~2.0x`）以及全屏沉浸播放。
class BiliVideoPlayer extends StatefulWidget {
  const BiliVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.coverUrl,
    required this.vid,
    required this.durationSeconds,
    required this.onBack,
    this.title = '',
  });

  final String videoUrl;
  final String coverUrl;
  final String vid;
  final int durationSeconds;
  final VoidCallback onBack;
  final String title;

  @override
  State<BiliVideoPlayer> createState() => _BiliVideoPlayerState();
}

class _BiliVideoPlayerState extends State<BiliVideoPlayer> {
  static const List<double> _speeds = <double>[1.0, 1.25, 1.5, 2.0, 0.5];

  /// 通知内嵌态与全屏页实时同步播放状态（进度、暂停、倍速），避免全屏切换重播。
  final ValueNotifier<int> _stateVersion = ValueNotifier<int>(0);

  VideoPlayerController? _controller;
  Timer? _previewTimer;
  int _speedIndex = 0;
  bool _isInitialized = false;
  bool _isPlaying = true;
  bool _isFullscreen = false;
  double _previewPositionSec = 0;

  double get _currentSpeed => _speeds[_speedIndex];

  bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  void _notifyStateChanged() {
    if (!mounted) return;
    _stateVersion.value++;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_initPlayer());
  }

  @override
  void didUpdateWidget(covariant BiliVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl || oldWidget.vid != widget.vid) {
      _disposePlayer();
      _previewPositionSec = 0;
      _isPlaying = true;
      _notifyStateChanged();
      unawaited(_initPlayer());
    }
  }

  /// 初始化网络视频播放器；若流地址无效或解码失败则平滑降级为模拟预览计时器。
  Future<void> _initPlayer() async {
    if (widget.videoUrl.startsWith('http')) {
      try {
        final controller =
            VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
        _controller = controller;
        await controller.initialize();
        if (!mounted) return;
        await controller.setPlaybackSpeed(_currentSpeed);
        await controller.play();
        controller.addListener(_onPlayerTick);
        _isInitialized = true;
        _isPlaying = true;
        _notifyStateChanged();
        return;
      } catch (_) {
        // 视频流不可解码时降级为模拟预览播放
        await _controller?.dispose();
        _controller = null;
      }
    }

    _startPreviewTimer();
  }

  void _onPlayerTick() {
    _notifyStateChanged();
  }

  void _startPreviewTimer() {
    _previewTimer?.cancel();
    _previewTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isPlaying) return;
      final total = widget.durationSeconds > 0 ? widget.durationSeconds : 300;
      _previewPositionSec =
          (_previewPositionSec + _currentSpeed) % total.toDouble();
      _notifyStateChanged();
    });
  }

  /// 释放播放器与计时器资源，防止切视频或退出页面时内存泄漏。
  void _disposePlayer() {
    _previewTimer?.cancel();
    _previewTimer = null;
    _controller?.removeListener(_onPlayerTick);
    unawaited(_controller?.dispose());
    _controller = null;
    _isInitialized = false;
  }

  @override
  void dispose() {
    _disposePlayer();
    _stateVersion.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    final controller = _controller;
    if (controller != null && _isInitialized) {
      if (controller.value.isPlaying) {
        await controller.pause();
        _isPlaying = false;
      } else {
        await controller.play();
        _isPlaying = true;
      }
      _notifyStateChanged();
      return;
    }
    _isPlaying = !_isPlaying;
    _notifyStateChanged();
  }

  /// 循环切换播放倍速（1.0x -> 1.25x -> 1.5x -> 2.0x -> 0.5x）。
  Future<void> _cycleSpeed() async {
    _speedIndex = (_speedIndex + 1) % _speeds.length;
    final controller = _controller;
    if (controller != null && _isInitialized) {
      await controller.setPlaybackSpeed(_currentSpeed);
    }
    _notifyStateChanged();
  }

  Future<void> _seekToRatio(double ratio) async {
    final clamped = ratio.clamp(0.0, 1.0);
    final controller = _controller;
    if (controller != null && _isInitialized) {
      final target = controller.value.duration * clamped;
      await controller.seekTo(target);
      _notifyStateChanged();
      return;
    }
    final total = widget.durationSeconds > 0 ? widget.durationSeconds : 300;
    _previewPositionSec = total * clamped;
    _notifyStateChanged();
  }

  /// 进入全屏播放：移动端自动切换横屏与沉浸式状态栏，退出时安全恢复原方向与状态栏。
  Future<void> _enterFullscreen() async {
    if (_isFullscreen) return;
    _isFullscreen = true;

    if (_isMobilePlatform) {
      unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
      );
      unawaited(
        SystemChrome.setPreferredOrientations(<DeviceOrientation>[
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]),
      );
    }

    if (!mounted) return;
    try {
      await Navigator.of(context, rootNavigator: true).push<void>(
        PageRouteBuilder<void>(
          opaque: true,
          transitionDuration: const Duration(milliseconds: 200),
          reverseTransitionDuration: const Duration(milliseconds: 180),
          pageBuilder: (routeContext, _, __) {
            return _FullscreenPlayerPage(
              stateVersion: _stateVersion,
              buildPlayerSurface: () => _buildPlayerSurface(
                fullscreen: true,
                onBack: () => Navigator.of(routeContext).pop(),
                onToggleFullscreen: () => Navigator.of(routeContext).pop(),
              ),
            );
          },
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } finally {
      _isFullscreen = false;
      if (_isMobilePlatform) {
        unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
        unawaited(SystemChrome.setPreferredOrientations(<DeviceOrientation>[]));
      }
      _notifyStateChanged();
    }
  }

  Widget _buildPlayerSurface({
    required bool fullscreen,
    required VoidCallback onBack,
    required VoidCallback onToggleFullscreen,
  }) {
    final controller = _controller;
    final hasRealVideo = controller != null && _isInitialized;

    final totalSeconds = hasRealVideo
        ? controller.value.duration.inSeconds
        : (widget.durationSeconds > 0 ? widget.durationSeconds : 300);
    final currentSeconds = hasRealVideo
        ? controller.value.position.inSeconds
        : _previewPositionSec.round();
    final progress = totalSeconds > 0
        ? (currentSeconds / totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    return _PlayerSurface(
      fullscreen: fullscreen,
      title: widget.title,
      vid: widget.vid,
      coverUrl: widget.coverUrl,
      controller: hasRealVideo ? controller : null,
      isPlaying: _isPlaying,
      speed: _currentSpeed,
      currentSeconds: currentSeconds,
      totalSeconds: totalSeconds,
      progress: progress,
      onBack: onBack,
      onTogglePlay: _togglePlay,
      onCycleSpeed: _cycleSpeed,
      onSeek: _seekToRatio,
      onToggleFullscreen: onToggleFullscreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0B0C10),
      child: SafeArea(
        bottom: false,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ValueListenableBuilder<int>(
            valueListenable: _stateVersion,
            builder: (_, __, ___) {
              return _buildPlayerSurface(
                fullscreen: false,
                onBack: widget.onBack,
                onToggleFullscreen: _enterFullscreen,
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 独立全屏播放承载页，监听共享状态并铺满整个屏幕。
class _FullscreenPlayerPage extends StatelessWidget {
  const _FullscreenPlayerPage({
    required this.stateVersion,
    required this.buildPlayerSurface,
  });

  final ValueListenable<int> stateVersion;
  final Widget Function() buildPlayerSurface;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SizedBox.expand(
          child: ValueListenableBuilder<int>(
            valueListenable: stateVersion,
            builder: (_, __, ___) => buildPlayerSurface(),
          ),
        ),
      ),
    );
  }
}

/// 内嵌态与全屏态复用的播放器视图与控制浮层。
class _PlayerSurface extends StatefulWidget {
  const _PlayerSurface({
    required this.fullscreen,
    required this.title,
    required this.vid,
    required this.coverUrl,
    required this.controller,
    required this.isPlaying,
    required this.speed,
    required this.currentSeconds,
    required this.totalSeconds,
    required this.progress,
    required this.onBack,
    required this.onTogglePlay,
    required this.onCycleSpeed,
    required this.onSeek,
    required this.onToggleFullscreen,
  });

  final bool fullscreen;
  final String title;
  final String vid;
  final String coverUrl;
  final VideoPlayerController? controller;
  final bool isPlaying;
  final double speed;
  final int currentSeconds;
  final int totalSeconds;
  final double progress;
  final VoidCallback onBack;
  final VoidCallback onTogglePlay;
  final VoidCallback onCycleSpeed;
  final ValueChanged<double> onSeek;
  final VoidCallback onToggleFullscreen;

  @override
  State<_PlayerSurface> createState() => _PlayerSurfaceState();
}

class _PlayerSurfaceState extends State<_PlayerSurface> {
  bool _showControls = true;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // 背景视频与手势层：单击显隐控制栏，双击播放/暂停，不拦截上方按钮的点击事件
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _showControls = !_showControls),
          onDoubleTap: widget.onTogglePlay,
          child: controller != null
              ? FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                )
              : AppNetworkImage(
                  url: widget.coverUrl,
                  seed: widget.vid,
                  showPlayOverlay: false,
                ),
        ),

        // 控制栏显隐过渡层
        AnimatedOpacity(
          opacity: _showControls ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: IgnorePointer(
            ignoring: !_showControls,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // 上下渐变遮罩，保证白色控制图标与文字清晰可读（不拦截中间手势）
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Colors.black.withOpacity(0.58),
                          Colors.transparent,
                          Colors.black.withOpacity(0.76),
                        ],
                        stops: const <double>[0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),

                // 顶部控制栏：返回、全屏标题、倍速切换
                Positioned(
                  left: 10,
                  right: 10,
                  top: 8,
                  child: Row(
                    children: <Widget>[
                      _OverlayChip(
                        icon: Icons.arrow_back_ios_new_rounded,
                        label: widget.fullscreen ? '退出全屏' : '返回',
                        onTap: widget.onBack,
                      ),
                      if (widget.fullscreen &&
                          widget.title.isNotEmpty) ...<Widget>[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ] else
                        const Spacer(),
                      const SizedBox(width: 8),
                      _OverlayChip(
                        label: '倍速 ${widget.speed}x',
                        onTap: widget.onCycleSpeed,
                      ),
                    ],
                  ),
                ),

                // 中央播放/暂停按钮
                Center(
                  child: InkWell(
                    onTap: widget.onTogglePlay,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: widget.fullscreen ? 62 : 52,
                      height: widget.fullscreen ? 62 : 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.45),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.35),
                        ),
                      ),
                      child: Icon(
                        widget.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: widget.fullscreen ? 36 : 30,
                      ),
                    ),
                  ),
                ),

                // 底部进度条、时间与全屏切换按钮
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 6,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 12,
                          ),
                          activeTrackColor: AppColors.primary,
                          inactiveTrackColor: Colors.white.withOpacity(0.3),
                          thumbColor: Colors.white,
                        ),
                        child: Slider(
                          value: widget.progress,
                          onChanged: widget.onSeek,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: <Widget>[
                            Text(
                              '${Formatters.duration(widget.currentSeconds)} / ${Formatters.duration(widget.totalSeconds)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontFeatures: <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Text(
                              widget.vid,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: widget.fullscreen ? '退出全屏' : '全屏播放',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: Icon(
                                widget.fullscreen
                                    ? Icons.fullscreen_exit_rounded
                                    : Icons.fullscreen_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                              onPressed: widget.onToggleFullscreen,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OverlayChip extends StatelessWidget {
  const _OverlayChip({
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.52),
      shape: StadiumBorder(
        side: BorderSide(color: Colors.white.withOpacity(0.18)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 13, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
