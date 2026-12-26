import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/company_info.dart';

/// Şirketin baş harfi, adı, sektörü ve şehri.
class CompanyHeader extends StatelessWidget {
  const CompanyHeader({super.key, required this.info});

  final CompanyInfo info;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: scheme.primary,
          child: Text(
            info.name.isEmpty ? '?' : info.name.characters.first.toUpperCase(),
            style: text.titleLarge?.copyWith(color: scheme.onPrimary),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(info.name, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                '${info.sectorName} · ${info.cityName}',
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
