import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/responsive.dart';

/// 列表底部自动分页状态提示组件（加载中 / 继续下滑 / 已经到底）。
class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({
    super.key,
    required this.isLoading,
    required this.hasMore,
    this.itemCount = 0,
    required this.onLoadMore,
  });

  final bool isLoading;
  final bool hasMore;
  final int itemCount;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final subtle = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSubtle
        : AppColors.lightTextSubtle;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 8),
            Text(
              '正在加载更多...',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            '— 已经到底啦 · 共 $itemCount 条 —',
            style: TextStyle(fontSize: 12, color: subtle),
          ),
        ),
      );
    }

    if (Responsive.isDesktop(context)) {
      return Center(
        child: TextButton.icon(
          onPressed: onLoadMore,
          icon: const Icon(Icons.expand_more_rounded),
          label: const Text('加载更多'),
          style: TextButton.styleFrom(foregroundColor: context.mutedText),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: Text(
          '下滑自动加载下一页',
          style: TextStyle(fontSize: 12, color: subtle),
        ),
      ),
    );
  }
}
