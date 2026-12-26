import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/company.dart';
import '../providers/company_providers.dart';
import '../widgets/company_details.dart';

/// S08 – Onaylı şirketin herkese açık sayfası (FR-COMP-05).
class CompanyPublicScreen extends ConsumerWidget {
  const CompanyPublicScreen({super.key, required this.companyId});

  final String companyId;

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
                  // İlan kartları ilan modülüyle (Prompt 10) buraya gelecek; şimdilik yalnızca sayısı gösterilir.
                  if (company.activePostingCount == 0)
                    const EmptyView(message: 'Bu şirketin şu an açık ilanı yok.', icon: Icons.work_outline, compact: true)
                  else
                    Text('${company.activePostingCount} açık ilan var.'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
