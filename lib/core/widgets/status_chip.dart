import 'package:flutter/material.dart';

import '../constants/status_labels.dart';
import '../theme/status_colors.dart';

/// Durum etiketi – docs/05 §2.2. Durum → (etiket, renk) eşlemesi yalnızca burada tutulur.
/// Renk körlüğü için durum her zaman metinle de yazılır.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  /// Firestore'daki durum kodu: pending, reviewing, interview, accepted, approved,
  /// rejected, withdrawn, closed, published, draft, scheduled, completed, cancelled.
  /// Hesap durumu `isActive` alanından gelir: active, inactive.
  final String status;

  static const Map<String, String> labels = StatusLabels.labels;

  static String labelOf(String status) => StatusLabels.of(status);

  static Color colorOf(String status, StatusColors c) {
    switch (status) {
      case 'pending':
        return c.pending;
      case 'reviewing':
      case 'scheduled':
        return c.reviewing;
      case 'interview':
        return c.interview;
      case 'accepted':
      case 'approved':
      case 'published':
      case 'completed':
      case 'active':
        return c.success;
      case 'rejected':
        return c.danger;
      case 'draft':
        return c.draft;
      case 'withdrawn':
      case 'closed':
      case 'cancelled':
      case 'inactive':
      default:
        return c.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<StatusColors>() ?? StatusColors.light;
    final color = colorOf(status, colors);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          Flexible(
            child: Text(
              labelOf(status),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
