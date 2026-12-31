import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// 频道标题，计数与标题分开排版，窄屏优先保留标题。
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, required this.icon, this.count});

  final String title;
  final IconData icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 26, color: context.accent),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 10),
          Text(
            '$count',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: context.mutedText,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

class ChannelTabs extends StatelessWidget implements PreferredSizeWidget {
  const ChannelTabs({super.key, required this.labels, this.inset = 0});
  final List<String> labels;
  final double inset;

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.titleSmall!;
    return Align(
      alignment: Alignment.centerLeft,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        padding: EdgeInsets.only(left: inset, right: inset),
        indicator: BoxDecoration(
          color: context.accentSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding:
            const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        labelPadding: const EdgeInsets.symmetric(horizontal: 15),
        labelColor: context.accent,
        labelStyle: label.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            label.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
        tabs: [for (final text in labels) Tab(text: text)],
      ),
    );
  }
}
