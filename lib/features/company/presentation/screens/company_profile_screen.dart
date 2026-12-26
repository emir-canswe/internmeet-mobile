import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/entities/company.dart';
import '../providers/company_providers.dart';
import '../widgets/company_details.dart';
import '../widgets/company_form.dart';
import '../widgets/company_status_banner.dart';

/// S15 – Şirket Profili: şirket yoksa kayıt formu, varsa durum banner'ı ve bilgiler (FR-COMP-01..04).
class CompanyProfileScreen extends ConsumerWidget {
  const CompanyProfileScreen({super.key, this.isEditing = false});

  /// true ise bilgiler düzenleme formunda açılır.
  final bool isEditing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: isEditing ? 'Şirketi Düzenle' : 'Şirket Profili',
      showNavigation: !isEditing,
      body: AsyncValueView<Company?>(
        value: ref.watch(myCompanyProvider),
        onRetry: () => ref.invalidate(myCompanyProvider),
        data: (company) => company == null || isEditing ? CompanyForm(company: company) : _CompanyView(company),
      ),
    );
  }
}

class _CompanyView extends StatelessWidget {
  const _CompanyView(this.company);

  final Company company;

  @override
  Widget build(BuildContext context) {
    void edit() => context.push(AppRoutes.companyProfileEdit);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              CompanyStatusBanner(company: company, onResubmit: edit),
              CompanyDetails(info: company.info),
              if (!company.isRejected)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: edit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Bilgileri düzenle'),
                ),
              if (company.isApproved)
                TextButton(
                  onPressed: () => context.push(AppRoutes.companyPublicOf(company.id)),
                  child: const Text('Herkese açık sayfayı gör'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
