import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/status_history_entry.dart';

/// Durum geçmişi zaman çizelgesi (FR-APP-09).
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.history});

  final List<StatusHistoryEntry> history;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, entry) in history.indexed)
          _TimelineRow(entry: entry, isLast: index == history.length - 1),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.entry, required this.isLast});

  final StatusHistoryEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = StatusChip.colorOf(entry.toStatus.code, Theme.of(context).extension<StatusColors>()!);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Column(
            children: [
              const SizedBox(height: AppSpacing.xs),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (!isLast) Expanded(child: VerticalDivider(width: 2, thickness: 2, color: scheme.outlineVariant)),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // İlk kayıt başvurunun kendisidir.
                    entry.fromStatus == null ? 'Başvuru yapıldı' : entry.toStatus.displayName,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    [
                      if (entry.changedAt case final date?) AppDateFormat.dateTime(date),
                      entry.changedByRole.displayName,
                    ].join(' · '),
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  if (entry.note case final note? when note.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(note, style: text.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
