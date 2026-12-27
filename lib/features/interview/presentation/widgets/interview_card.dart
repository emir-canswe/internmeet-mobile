import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/interview.dart';

/// Mülakat bilgisi. Link dokununca panoya kopyalanır.
class InterviewCard extends StatelessWidget {
  const InterviewCard({super.key, required this.interview, this.showPosting = false, this.showResult = false, this.onTap});

  final Interview interview;

  /// İlan ve şirket adı; başvuru detayında zaten yukarıda yazdığı için gizlenir.
  final bool showPosting;

  /// Sonuç ve değerlendirme; yalnızca şirkete gösterilir.
  final bool showResult;
  final VoidCallback? onTap;

  Future<void> _copyLink(BuildContext context, String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (context.mounted) showAppSnackBar(context, 'Link kopyalandı.');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final info = interview.info;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    AppDateFormat.dateTime(info.scheduledAt),
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  StatusChip(status: interview.status.code),
                ],
              ),
              if (showPosting) ...[
                Text(interview.postingTitle, style: text.bodyLarge),
                _IconLine(Icons.business_outlined, interview.companyName),
              ],
              _IconLine(Icons.schedule, '${info.durationMinutes} dakika · ${info.type.displayName}'),
              if (info.meetingLink case final link?)
                InkWell(
                  onTap: () => _copyLink(context, link),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: _IconLine(Icons.copy, link, color: scheme.primary, semanticLabel: 'Linki kopyala'),
                  ),
                ),
              if (info.location case final location?) _IconLine(Icons.place_outlined, location),
              if (info.note case final note?) _IconLine(Icons.notes, note),
              if (showResult && interview.result != null) ...[
                const Divider(),
                Text('Sonuç: ${interview.result!.displayName}',
                    style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                if (interview.evaluation case final evaluation?) Text(evaluation, style: text.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine(this.icon, this.label, {this.color, this.semanticLabel});

  final IconData icon;
  final String label;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Icon(icon, size: 18, color: color ?? theme.colorScheme.onSurfaceVariant, semanticLabel: semanticLabel),
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: color))),
      ],
    );
  }
}
