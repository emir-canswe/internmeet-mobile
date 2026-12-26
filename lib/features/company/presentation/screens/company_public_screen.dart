import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/entities/company.dart';
import '../providers/company_providers.dart';
import '../widgets/company_details.dart';

/// S08 – Onaylı şirketin herkese açık sayfası (FR-COMP-05).
class CompanyPublicScreen extends ConsumerWidget {
  const CompanyPublicScreen({super.key, required this.companyId, required this.postings});

  final String companyId;

  /// Şirketin açık ilanları. İlan modülünden gelir ve router'da verilir; böylece şirket modülü
  /// ilan modülüne bağımlı olmaz (Dependency Inversion).
  final Widget postings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: 'Şirket',
      showNavigation: false,
      body: AsyncValueView<Company>(
        value: ref.watch(companyByIdProvider(companyId)),
        onRetry: () => ref.invalidate(companyByIdProvider(companyId)),
        data: (company) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CompanyDetails(info: company.info, showPrivate: false),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Açık ilanlar',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  postings,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
