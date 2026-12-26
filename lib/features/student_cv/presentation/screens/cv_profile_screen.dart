import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/cv_item.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_cv.dart';
import '../providers/cv_form_controller.dart';
import '../providers/cv_providers.dart';
import '../widgets/completion_progress.dart';
import '../widgets/cv_section_card.dart';
import '../widgets/cv_texts.dart';

/// S09 – Öğrencinin CV'si: doluluk oranı ve bölüm kartları (FR-CV-01..07).
class CvProfileScreen extends ConsumerWidget {
  const CvProfileScreen({super.key});

  void _add(BuildContext context, StudentCv cv, CvSection section) {
    if (section != CvSection.personal && cv.profile == null) {
      showAppSnackBar(context, 'Önce kişisel bilgilerinizi kaydedin.', isError: true); // CV-R1
      return;
    }
    context.push(AppRoutes.cvSectionOf(section.path));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, CvItem item) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Kaydı sil',
      message: '"${item.titleText}" CV\'nizden silinsin mi?',
      confirmLabel: 'Sil',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final failure = await ref.read(cvFormControllerProvider.notifier).deleteItem(item);
    if (!context.mounted) return;
    showAppSnackBar(context, failure?.message ?? 'Kayıt silindi.', isError: failure != null);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(cvFormControllerProvider).isLoading;
    return AppScaffold(
      title: 'CV Profili',
      body: AsyncValueView<StudentCv>(
        value: ref.watch(myCvProvider),
        onRetry: () => ref.invalidate(myCvProvider),
        data: (cv) => Column(
          children: [
            if (isBusy) const LinearProgressIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.md,
                      children: [
                        CompletionProgress(cv: cv),
                        for (final section in CvSection.values)
                          CvSectionCard(
                            cv: cv,
                            section: section,
                            onAdd: isBusy ? null : () => _add(context, cv, section),
                            onEdit: isBusy
                                ? null
                                : (item) => context.push(AppRoutes.cvSectionOf(section.path, id: item.id)),
                            onDelete: isBusy ? null : (item) => _delete(context, ref, item),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
