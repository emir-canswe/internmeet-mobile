import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/info_row.dart';
import '../../domain/entities/company_info.dart';
import 'company_header.dart';

/// Şirket bilgileri kartı. Herkese açık sayfada vergi no ve adres gösterilmez ([showPrivate] = false).
class CompanyDetails extends StatelessWidget {
  const CompanyDetails({super.key, required this.info, this.showPrivate = true});

  final CompanyInfo info;
  final bool showPrivate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CompanyHeader(info: info),
            const SizedBox(height: AppSpacing.lg),
            if (showPrivate) InfoRow('Vergi no', info.taxNumber),
            InfoRow('Çalışan sayısı', info.employeeCount),
            if (info.website case final website?) InfoRow('Web sitesi', website),
            if (showPrivate) InfoRow('Adres', info.address),
            const SizedBox(height: AppSpacing.md),
            Text(info.description, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
