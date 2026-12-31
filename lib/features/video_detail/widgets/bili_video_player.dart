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
    this.showBack = true,
    this.title = '',
  });

  final String videoUrl;
  final String coverUrl;
  final String vid;
  final int durationSeconds;
  final VoidCallback onBack;
  final bool showBack;
  final String title;

  @override
  State<BiliVideoPlayer> createState() => _BiliVideoPlayerState();
}

class _BiliVideoPlayerState extends State<BiliVideoPlayer> {
  /// 通知内嵌态与全屏页实时同步播放状态（进度、暂停、倍速），避免全屏切换重播。
  final ValueNotifier<int> _stateVersion = ValueNotifier<int>(0);

  VideoPlayerController? _controller;
  Timer? _previewTimer;
  double _currentSpeed = 1;
  bool _failed = false;
  bool _isInitialized = false;
  bool _isPlaying = true;
  bool _isFullscreen = false;
  double _previewPositionSec = 0;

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

  // 无视频源时明确标注预览。真实网络播放失败时保留重试入口。
  Future<void> _initPlayer() async {
    _failed = false;
    if (widget.videoUrl.isEmpty) {
      _startPreviewTimer();
      return;
    }
    final uri = Uri.tryParse(widget.videoUrl);
    if (uri == null || !['https', 'http'].contains(uri.scheme)) {
      _failed = true;
      _notifyStateChanged();
      return;
    }
    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;
    _notifyStateChanged();
    try {
      await controller.initialize();
      if (_controller != controller) return;
      await controller.setPlaybackSpeed(_currentSpeed);
      if (_controller != controller) return;
      await controller.play();
      if (_controller != controller) return;
      controller.addListener(_onPlayerTick);
      _isInitialized = true;
      _onPlayerTick();
    } catch (_) {
      if (_controller != controller) return;
      _failed = true;
      _disposePlayer();
      _notifyStateChanged();
    }
  }

  void _onPlayerTick() {
    final value = _controller?.value;
    if (value == null) return;
    _failed = value.hasError;
    _isPlaying = value.isPlaying;
    _notifyStateChanged();
  }

  void _retry() {
    _disposePlayer();
    unawaited(_initPlayer());
  }

  void _startPreviewTimer() {
    _previewTimer?.cancel();
    _previewTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isPlaying) return;
      final total = widget.durationSeconds > 0 ? widget.durationSeconds : 300;
      _previewPositionSec =
          (_previewPositionSec + _currentSpeed).clamp(0.0, total.toDouble());
      if (_previewPositionSec >= total) _isPlaying = false;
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
    if (_previewPositionSec >=
        (widget.durationSeconds > 0 ? widget.durationSeconds : 300)) {
      _previewPositionSec = 0;
    }
    _isPlaying = !_isPlaying;
    _notifyStateChanged();
  }

  Future<void> _setSpeed(double speed) async {
    final controller = _controller;
    if (controller != null && _isInitialized) {
      try {
        await controller.setPlaybackSpeed(speed);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('当前视频不支持此倍速')),
          );
        }
        return;
      }
      if (_controller != controller) return;
    }
    _currentSpeed = speed;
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
      showBack: fullscreen || widget.showBack,
      preview: widget.videoUrl.isEmpty,
      failed: _failed,
      onRetry: _retry,
      onSpeed: _setSpeed,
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
    required this.showBack,
    required this.preview,
    required this.failed,
    required this.onRetry,
    required this.onSpeed,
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
  final bool showBack;
  final bool preview;
  final bool failed;
  final VoidCallback onRetry;
  final ValueChanged<double> onSpeed;
  final ValueChanged<double> onSeek;
  final VoidCallback onToggleFullscreen;

  @override
  State<_PlayerSurface> createState() => _PlayerSurfaceState();
}

class _PlayerSurfaceState extends State<_PlayerSurface> {
  final _focus = FocusNode(debugLabel: '视频播放器');
  Timer? _hideTimer;
  bool _visible = true;
  bool _menuOpen = false;
  double? _drag;

  bool get _ready =>
      !widget.failed && (widget.preview || widget.controller != null);

  @override
  void initState() {
    super.initState();
    _scheduleHide();
  }

  @override
  void didUpdateWidget(_PlayerSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.vid != oldWidget.vid ||
        oldWidget.isPlaying != widget.isPlaying ||
        widget.failed != oldWidget.failed ||
        widget.controller != oldWidget.controller) {
      _visible = true;
      _scheduleHide();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (!_ready || !widget.isPlaying || _menuOpen || _drag != null) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && !MediaQuery.accessibleNavigationOf(context)) {
        setState(() => _visible = false);
      }
    });
  }

  void _reveal() {
    if (!_visible) setState(() => _visible = true);
    _scheduleHide();
  }

  void _toggle() {
    _reveal();
    if (_ready) widget.onTogglePlay();
  }

  void _skip(int seconds) {
    if (!_ready || widget.totalSeconds <= 0) return;
    _reveal();
    widget.onSeek((widget.currentSeconds + seconds) / widget.totalSeconds);
  }

  String _speedLabel(double speed) =>
      '${speed.toString().replaceFirst(RegExp(r'\.0$'), '')}×';

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final position = _drag == null
        ? widget.currentSeconds
        : (_drag! * widget.totalSeconds).round();
    final time =
        '${Formatters.duration(position)} / ${Formatters.duration(widget.totalSeconds)}';
    final buffering = controller?.value.isBuffering ?? false;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
            _toggle,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _skip(-10),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _skip(10),
        const SingleActivator(LogicalKeyboardKey.keyF, includeRepeats: false):
            widget.onToggleFullscreen,
        if (widget.fullscreen)
          const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
      },
      child: Focus(
        autofocus: true,
        focusNode: _focus,
        child: MouseRegion(
          onHover: (_) => _reveal(),
          child: Listener(
            onPointerDown: (_) => _focus.requestFocus(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (!_visible) {
                      _reveal();
                    } else if (_ready && widget.isPlaying) {
                      setState(() => _visible = false);
                    }
                  },
                  onDoubleTap: _toggle,
                  child: controller != null && !widget.failed
                      ? FittedBox(
                          fit: BoxFit.contain,
                          child: SizedBox.fromSize(
                            size: controller.value.size,
                            child: VideoPlayer(controller),
                          ),
                        )
                      : AppNetworkImage(
                          url: widget.coverUrl,
                          seed: widget.vid,
                          showPlayOverlay: false,
                        ),
                ),
                if (widget.preview)
                  const Positioned(
                    top: 12,
                    right: 12,
                    child: IgnorePointer(
                      child: _PlayerBadge(
                        label: '封面预览',
                        icon: Icons.image_outlined,
                      ),
                    ),
                  ),
                if (!_ready || buffering)
                  Center(
                    child: widget.failed
                        ? FilledButton.icon(
                            onPressed: widget.onRetry,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('播放失败，重试'),
                          )
                        : const CircularProgressIndicator(
                            color: Colors.white,
                            semanticsLabel: '正在加载视频',
                          ),
                  ),
                AnimatedOpacity(
                  opacity: _visible ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: IgnorePointer(
                    ignoring: !_visible,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0x42000000),
                                  Colors.transparent,
                                  Color(0xD9000000),
                                ],
                                stops: [
                                  0,
                                  .48,
                                  1,
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (widget.showBack)
                          Positioned(
                            left: 4,
                            top: 2,
                            right: widget.preview ? 110 : 8,
                            child: Row(
                              children: [
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.black38,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    minimumSize: const Size(0, 34),
                                  ),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 14,
                                  ),
                                  label: Text(
                                    widget.fullscreen ? '退出全屏' : '返回',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: widget.onBack,
                                ),
                                if (widget.fullscreen)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 12),
                                      child: Text(
                                        widget.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        if (_ready &&
                            !buffering &&
                            !widget.isPlaying &&
                            _drag == null)
                          Center(
                            child: IconButton.filled(
                              tooltip: '播放',
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black54,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 38,
                              ),
                              onPressed: _toggle,
                            ),
                          ),
                        if (_drag != null)
                          Center(
                            child: _PlayerBadge(
                              label: time,
                              icon: Icons.schedule_rounded,
                            ),
                          ),
                        if (_ready)
                          Positioned(
                            left: 8,
                            right: 8,
                            bottom: 0,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: _drag == null ? 3 : 5,
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6,
                                    ),
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 14,
                                    ),
                                    activeTrackColor: AppColors.primary,
                                    inactiveTrackColor: Colors.white30,
                                    thumbColor: Colors.white,
                                  ),
                                  child: Slider(
                                    value: _drag ?? widget.progress,
                                    semanticFormatterCallback: (r) =>
                                        Formatters.duration(
                                      (widget.totalSeconds * r).round(),
                                    ),
                                    onChangeStart: (v) {
                                      _hideTimer?.cancel();
                                      setState(() => _drag = v);
                                    },
                                    onChanged: (v) => setState(() => _drag = v),
                                    onChangeEnd: (v) {
                                      setState(() => _drag = null);
                                      widget.onSeek(v);
                                      _scheduleHide();
                                    },
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: widget.isPlaying ? '暂停' : '播放视频',
                                      color: Colors.white,
                                      icon: Icon(
                                        widget.isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                      ),
                                      onPressed: _toggle,
                                    ),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            time,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontFeatures: [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<double>(
                                      tooltip: '播放速度',
                                      initialValue: widget.speed,
                                      onOpened: () {
                                        _menuOpen = true;
                                        _hideTimer?.cancel();
                                      },
                                      onCanceled: () {
                                        _menuOpen = false;
                                        _reveal();
                                      },
                                      onSelected: (v) {
                                        _menuOpen = false;
                                        widget.onSpeed(v);
                                        _reveal();
                                      },
                                      itemBuilder: (_) => [
                                        for (final speed in [
                                          2.0,
                                          1.5,
                                          1.25,
                                          1.0,
                                          .75,
                                          .5,
                                        ])
                                          CheckedPopupMenuItem(
                                            value: speed,
                                            checked: speed == widget.speed,
                                            child: Text(_speedLabel(speed)),
                                          ),
                                      ],
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 12,
                                        ),
                                        child: Text(
                                          '倍速 ${_speedLabel(widget.speed)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip:
                                          widget.fullscreen ? '退出全屏' : '全屏播放',
                                      color: Colors.white,
                                      icon: Icon(
                                        widget.fullscreen
                                            ? Icons.fullscreen_exit_rounded
                                            : Icons.fullscreen_rounded,
                                      ),
                                      onPressed: widget.onToggleFullscreen,
                                    ),
                                  ],
                                ),
                              ],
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
      ),
    );
  }
}

class _PlayerBadge extends StatelessWidget {
  const _PlayerBadge({required this.label, required this.icon});
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(width: 5),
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
    );
  }
}
