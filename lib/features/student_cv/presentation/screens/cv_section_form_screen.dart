import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/cv_item.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_cv.dart';
import '../providers/cv_providers.dart';
import '../widgets/cv_texts.dart';
import '../widgets/forms/certificate_form.dart';
import '../widgets/forms/education_form.dart';
import '../widgets/forms/experience_form.dart';
import '../widgets/forms/language_form.dart';
import '../widgets/forms/personal_info_form.dart';
import '../widgets/forms/skill_form.dart';

/// S10 – CV bölüm formu; [section]'a göre ilgili formu açar (FR-CV-01..06).
class CvSectionFormScreen extends ConsumerWidget {
  const CvSectionFormScreen({super.key, required this.section, this.itemId});

  final CvSection section;

  /// Düzenlenen kaydın ID'si; yeni kayıtta null.
  final String? itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: section.formTitle(isNew: itemId == null),
      showNavigation: false,
      body: AsyncValueView<StudentCv>(
        value: ref.watch(myCvProvider),
        onRetry: () => ref.invalidate(myCvProvider),
        data: _buildForm,
      ),
    );
  }

  Widget _buildForm(StudentCv cv) {
    final item = cv.itemsOf(section).where((item) => item.id == itemId).firstOrNull;
    if (itemId != null && item == null) return const EmptyView(message: 'Kayıt bulunamadı.');
    return switch (section) {
      CvSection.personal => PersonalInfoForm(profile: cv.profile),
      CvSection.education => EducationForm(item: item as Education?),
      CvSection.experience => ExperienceForm(item: item as Experience?),
      CvSection.skill => SkillForm(item: item as StudentSkill?),
      CvSection.certificate => CertificateForm(item: item as Certificate?),
      CvSection.language => LanguageForm(item: item as StudentLanguage?),
    };
  }
}
