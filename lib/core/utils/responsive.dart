import 'package:flutter/widgets.dart';

/// 响应式布局断点与列数计算工具：
/// 同一套代码自动适配手机竖屏（窄屏）与 macOS / Web 桌面端（宽屏）。
abstract final class Responsive {
  /// 桌面侧边导航栏与宽屏布局切换阈值（840px）
  static const double desktopBreakpoint = 840;

  /// 视频详情页左右双栏切换阈值（920px）
  static const double detailSplitBreakpoint = 920;

  /// 排行/收藏双列网格切换阈值（760px）
  static const double twoColumnListBreakpoint = 760;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static bool isDetailSplit(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= detailSplitBreakpoint;

  /// 根据可用内容宽度计算首页视频网格列数（2 ~ 5 列）。
  static int homeGridColumns(double availableWidth) {
    if (availableWidth >= 1220) return 5;
    if (availableWidth >= 900) return 4;
    if (availableWidth >= 600) return 3;
    return 2;
  }

  /// 根据可用宽度计算横向卡片列表列数（1 或 2 列）。
  static int horizontalListColumns(double availableWidth) {
    return availableWidth >= twoColumnListBreakpoint ? 2 : 1;
  }
}
