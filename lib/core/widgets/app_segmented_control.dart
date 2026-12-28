import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

typedef Segment<T> = ({T value, String label, IconData icon});

/// Yan yana 2–3 seçenekten birini seçtirir; seçili olan mavi dolgulu (ör. giriş türü, görünüm).
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({super.key, required this.segments, required this.selected, required this.onChanged});

  final List<Segment<T>> segments;
  final T selected;

  /// null ise seçim kilitlidir.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            for (final segment in segments)
              Expanded(child: _segment(context, segment, isSelected: segment.value == selected)),
          ],
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, Segment<T> segment, {required bool isSelected}) {
    final scheme = Theme.of(context).colorScheme;
    final color = isSelected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final radius = BorderRadius.circular(10);
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        borderRadius: radius,
        onTap: onChanged == null ? null : () => onChanged!(segment.value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
          decoration: BoxDecoration(color: isSelected ? scheme.primary : Colors.transparent, borderRadius: radius),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Icon(segment.icon, size: 20, color: color),
              Flexible(
                child: Text(
                  segment.label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: color, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
