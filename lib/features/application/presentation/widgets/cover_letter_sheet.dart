import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../../student_cv/domain/entities/student_profile.dart';
import '../../domain/services/application_validators.dart';
import '../providers/application_action_controller.dart';

/// Başvuru onayı ve isteğe bağlı ön yazı (FR-APP-01).
class CoverLetterSheet extends ConsumerStatefulWidget {
  const CoverLetterSheet({super.key, required this.posting, required this.profile});

  final Posting posting;
  final StudentProfile profile;

  static Future<void> show(BuildContext context, Posting posting, StudentProfile profile) =>
      FormSheet.show(context, CoverLetterSheet(posting: posting, profile: profile));

  @override
  ConsumerState<CoverLetterSheet> createState() => _CoverLetterSheetState();
}

class _CoverLetterSheetState extends ConsumerState<CoverLetterSheet> {
  final _formKey = GlobalKey<FormState>();
  final _coverLetter = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _coverLetter.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    final failure = await ref
        .read(applicationActionControllerProvider.notifier)
        .apply(widget.posting, widget.profile, coverLetter: _coverLetter.text);
    if (!mounted) return;
    if (failure != null) {
      setState(() => _error = failure.message);
      return;
    }
    showAppSnackBar(context, 'Başvurunuz gönderildi.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(applicationActionControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: FormSheet(
        title: 'Başvuru',
        description: '${widget.posting.companyName} – ${widget.posting.info.title}\n'
            'Başvurunca bu şirket CV\'nizi görebilir.',
        isBusy: isLoading,
        errorMessage: _error,
        children: [
          AppTextField(
            label: 'Ön yazı (isteğe bağlı)',
            hint: 'Bu stajı neden istiyorsunuz?',
            controller: _coverLetter,
            validator: ApplicationValidators.coverLetter,
            maxLines: 5,
            maxLength: ApplicationValidators.maxCoverLetterLength,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Başvuruyu gönder', icon: Icons.send, isLoading: isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}
