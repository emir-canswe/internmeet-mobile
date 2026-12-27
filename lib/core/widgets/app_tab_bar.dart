import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Kart içinde duran, seçili sekmesi mavi dolgulu sekme çubuğu.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.labels, this.controller, this.isScrollable = false});

  final List<String> labels;

  /// Verilmezse üstteki [DefaultTabController] kullanılır.
  final TabController? controller;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const radius = BorderRadius.all(Radius.circular(AppSpacing.controlRadius));
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, AppSpacing.xs),
      child: Material(
        color: theme.cardTheme.color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: TabBar(
            controller: controller,
            isScrollable: isScrollable,
            tabAlignment: isScrollable ? TabAlignment.start : null,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(10)),
            splashBorderRadius: BorderRadius.circular(10),
            labelColor: scheme.onPrimary,
            unselectedLabelColor: scheme.onSurfaceVariant,
            labelStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            unselectedLabelStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            labelPadding: EdgeInsets.symmetric(horizontal: isScrollable ? AppSpacing.lg : AppSpacing.xs),
            tabs: [for (final label in labels) Tab(text: label, height: 40)],
          ),
        ),
      ),
    );
  }
}
