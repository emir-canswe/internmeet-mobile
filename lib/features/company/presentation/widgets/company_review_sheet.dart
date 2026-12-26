import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/company_status.dart';
import '../../domain/services/company_validators.dart';
import '../providers/company_approval_controller.dart';
import 'company_details.dart';
import 'company_status_banner.dart';

/// S21 – Şirketin bütün bilgileri; bekleyen şirkette Onayla / Reddet (FR-CAR-02).
class CompanyReviewSheet extends ConsumerStatefulWidget {
  const CompanyReviewSheet({super.key, required this.company});

  final Company company;

  static Future<void> show(BuildContext context, Company company) =>
      FormSheet.show(context, CompanyReviewSheet(company: company));

  @override
  ConsumerState<CompanyReviewSheet> createState() => _CompanyReviewSheetState();
}

class _CompanyReviewSheetState extends ConsumerState<CompanyReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  /// "Reddet"e basılınca gerekçe alanı açılır.
  bool _isRejecting = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit(Future<Failure?> Function(CompanyApprovalController) action, String success) async {
    setState(() => _error = null);
    final failure = await action(ref.read(companyApprovalControllerProvider.notifier));
    if (!mounted) return;
    if (failure != null) {
      setState(() => _error = failure.message);
      return;
    }
    showAppSnackBar(context, success);
    Navigator.of(context).pop();
  }

  void _approve() => _submit((controller) => controller.approve(widget.company), 'Şirket onaylandı.');

  void _reject() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _submit((controller) => controller.reject(widget.company, _reason.text), 'Şirket reddedildi.');
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    final isLoading = ref.watch(companyApprovalControllerProvider).isLoading;
    final dangerStyle = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      foregroundColor: Theme.of(context).colorScheme.error,
      side: BorderSide(color: Theme.of(context).colorScheme.error),
    );
    return Form(
      key: _formKey,
      child: FormSheet(
        title: 'Şirket bilgileri',
        isBusy: isLoading,
        errorMessage: _error,
        children: [
          if (company.isRejected) ...[
            CompanyStatusBanner(company: company),
            const SizedBox(height: AppSpacing.lg),
          ],
          CompanyDetails(info: company.info),
          if (company.status == CompanyStatus.pending) ...[
            const SizedBox(height: AppSpacing.xl),
            if (_isRejecting) ...[
              AppTextField(
                label: 'Red gerekçesi',
                helperText: 'Şirket yetkilisi bu metni görecek.',
                controller: _reason,
                validator: CompanyValidators.rejectionReason,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                enabled: !isLoading,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Reddi gönder', isLoading: isLoading, onPressed: _reject),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: isLoading ? null : () => setState(() => _isRejecting = false),
                child: const Text('Vazgeç'),
              ),
            ] else ...[
              AppButton(label: 'Onayla', icon: Icons.check, isLoading: isLoading, onPressed: _approve),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                style: dangerStyle,
                onPressed: isLoading ? null : () => setState(() => _isRejecting = true),
                child: const Text('Reddet'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
