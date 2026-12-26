import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_status.dart';
import '../../domain/services/application_validators.dart';
import '../providers/application_action_controller.dart';

/// Başvuruyu reddetme; gerekçe zorunludur (§6.2).
class RejectionSheet extends ConsumerStatefulWidget {
  const RejectionSheet({super.key, required this.application});

  final Application application;

  static Future<void> show(BuildContext context, Application application) =>
      FormSheet.show(context, RejectionSheet(application: application));

  @override
  ConsumerState<RejectionSheet> createState() => _RejectionSheetState();
}

class _RejectionSheetState extends ConsumerState<RejectionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    final failure = await ref
        .read(applicationActionControllerProvider.notifier)
        .changeStatus(widget.application, ApplicationStatus.rejected, note: _note.text);
    if (!mounted) return;
    if (failure != null) {
      setState(() => _error = failure.message);
      return;
    }
    showAppSnackBar(context, 'Başvuru reddedildi.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(applicationActionControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: FormSheet(
        title: 'Başvuruyu reddet',
        description: 'Bu işlem geri alınamaz. Öğrenci yazdığınız gerekçeyi görecek.',
        isBusy: isLoading,
        errorMessage: _error,
        children: [
          AppTextField(
            label: 'Gerekçe',
            controller: _note,
            validator: ApplicationValidators.rejectionNote,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Reddet', isLoading: isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}
