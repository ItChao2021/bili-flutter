import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/video_card.dart';
import '../../../data/models/video_model.dart';
import '../home_controller.dart';

/// 搜索已加载的各频道内容，关闭后保留当前频道及滚动位置。
class VideoSearchButton extends StatelessWidget {
  const VideoSearchButton({super.key});

  Future<void> _open(BuildContext context) async {
    final video = await showDialog<VideoModel>(
      context: context,
      builder: (_) => const _VideoSearch(),
    );
    if (context.mounted && video != null) {
      await context.push('/video/${video.vid}', extra: video);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _open(context),
      style: TextButton.styleFrom(
        foregroundColor: context.mutedText,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      icon: const Icon(Icons.search_rounded, size: 20),
      label: const FittedBox(fit: BoxFit.scaleDown, child: Text('搜索视频')),
    );
  }
}

class _VideoSearch extends StatefulWidget {
  const _VideoSearch();

  @override
  State<_VideoSearch> createState() => _VideoSearchState();
}

class _VideoSearchState extends State<_VideoSearch> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videos = context.watch<HomeController>().search(_input.text);
    final query = _input.text.trim();
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 620,
        height: 570,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 6, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) {
                        if (videos.length == 1) {
                          Navigator.pop(context, videos.first);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: '标题、作者或分区',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _input.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: '清空搜索',
                                onPressed: () => setState(_input.clear),
                                icon:
                                    const Icon(Icons.cancel_rounded, size: 18),
                              ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭搜索',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                key: ValueKey(query),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: videos.isEmpty ? 2 : videos.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      child: Text(
                        '已加载的频道内容 · ${videos.length} 个视频',
                        style:
                            TextStyle(color: context.mutedText, fontSize: 13),
                      ),
                    );
                  }
                  if (videos.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child:
                          Text('没有匹配的视频，试试其他关键词', textAlign: TextAlign.center),
                    );
                  }
                  final video = videos[index - 1];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: VideoListCard(
                      video: video,
                      onTap: () => Navigator.pop(context, video),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
