import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/application.dart';

/// Başvuru kartı. Öğrenci ilanı ve şirketi (S11), şirket adayı (S18) görür.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard.forStudent({super.key, required this.application, required this.onTap})
      : _forStudent = true;

  const ApplicationCard.forCompany({super.key, required this.application, required this.onTap})
      : _forStudent = false;

  final Application application;
  final VoidCallback onTap;
  final bool _forStudent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final lines = _forStudent
        ? [application.companyName]
        : [if (application.studentUniversity.isNotEmpty) application.studentUniversity, application.postingTitle];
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
            children: [
              Text(
                _forStudent ? application.postingTitle : application.studentName,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              for (final line in lines) Text(line, style: text.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(status: application.status.code),
                  if (application.createdAt case final date?)
                    Text('Başvuru: ${AppDateFormat.date(date)}', style: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
