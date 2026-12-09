import 'package:flutter/material.dart';

import '../theme/status_colors.dart';

/// Durum etiketi – docs/05 §2.2. Durum → (etiket, renk) eşlemesi yalnızca burada tutulur.
/// Renk körlüğü için durum her zaman metinle de yazılır.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  /// Firestore'daki durum kodu: pending, reviewing, interview, accepted, approved,
  /// rejected, withdrawn, closed, published, draft.
  final String status;

  static const Map<String, String> labels = {
    'pending': 'Beklemede',
    'reviewing': 'İnceleniyor',
    'interview': 'Mülakat',
    'accepted': 'Kabul Edildi',
    'approved': 'Onaylı',
    'rejected': 'Reddedildi',
    'withdrawn': 'Geri Çekildi',
    'closed': 'Kapalı',
    'published': 'Yayında',
    'draft': 'Taslak',
  };

  static String labelOf(String status) => labels[status] ?? status;

  static Color colorOf(String status, StatusColors c) {
    switch (status) {
      case 'pending':
        return c.pending;
      case 'reviewing':
        return c.reviewing;
      case 'interview':
        return c.interview;
      case 'accepted':
      case 'approved':
      case 'published':
        return c.success;
      case 'rejected':
        return c.danger;
      case 'draft':
        return c.draft;
      case 'withdrawn':
      case 'closed':
      default:
        return c.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<StatusColors>() ?? StatusColors.light;
    final color = colorOf(status, colors);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        labelOf(status),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
