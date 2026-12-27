import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Uygulamadaki bütün kartların ortak görünümü: açık temada yumuşak gölgeli beyaz, koyu temada çerçeveli.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.cardRadius));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          if (isLight)
            BoxShadow(color: scheme.primary.withValues(alpha: 0.07), blurRadius: 20, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: theme.cardTheme.color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: isLight ? 0.55 : 1)),
        ),
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}
