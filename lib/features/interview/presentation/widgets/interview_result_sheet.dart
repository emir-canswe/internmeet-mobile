import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/interview_result.dart';
import '../../domain/services/interview_validators.dart';
import '../providers/interview_action_controller.dart';

/// Mülakat sonucu ve değerlendirme (FR-INT-04).
class InterviewResultSheet extends ConsumerStatefulWidget {
  const InterviewResultSheet({super.key, required this.interview, required this.onSaved});

  final Interview interview;

  /// Sonuç kaydedilip sayfa kapandıktan sonra çağrılır.
  final VoidCallback onSaved;

  static Future<void> show(BuildContext context, Interview interview, {required VoidCallback onSaved}) =>
      FormSheet.show(context, InterviewResultSheet(interview: interview, onSaved: onSaved));

  @override
  ConsumerState<InterviewResultSheet> createState() => _InterviewResultSheetState();
}

class _InterviewResultSheetState extends ConsumerState<InterviewResultSheet> {
  final _formKey = GlobalKey<FormState>();
  final _evaluation = TextEditingController();
  InterviewResult? _result;
  String? _error;

  @override
  void dispose() {
    _evaluation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    final failure = await ref
        .read(interviewActionControllerProvider.notifier)
        .recordResult(widget.interview, _result!, evaluation: _evaluation.text);
    if (!mounted) return;
    if (failure != null) {
      setState(() => _error = failure.message);
      return;
    }
    Navigator.of(context).pop();
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(interviewActionControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: FormSheet(
        title: 'Mülakat sonucu',
        description: 'Sonuç başvuruyu kabul ya da reddetmez; kararı Aday Detayı sayfasında verirsiniz.',
        isBusy: isLoading,
        errorMessage: _error,
        children: [
          AppDropdownField<InterviewResult>(
            label: 'Sonuç',
            values: InterviewResult.values,
            labelOf: (result) => result.displayName,
            value: _result,
            requiredMessage: 'Sonucu seçin.',
            enabled: !isLoading,
            onChanged: (result) => _result = result,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Değerlendirme (isteğe bağlı)',
            controller: _evaluation,
            validator: InterviewValidators.evaluation,
            maxLines: 4,
            maxLength: InterviewValidators.maxEvaluationLength,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Sonucu kaydet', isLoading: isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}
