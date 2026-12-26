import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_cv.dart';
import 'cv_section_card.dart';

/// Şirketin gördüğü salt okunur CV (FR-CV-09); Aday Detayı (S19) ekranında kullanılacak.
/// Boş bölümler gösterilmez. Kendisi kaymaz; kaydırmayı içinde bulunduğu ekran sağlar.
class CvReadonlyView extends StatelessWidget {
  const CvReadonlyView({super.key, required this.cv});

  final StudentCv cv;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (cv.profile != null) CvSectionCard(cv: cv, section: CvSection.personal),
        for (final section in CvSection.itemSections)
          if (cv.itemsOf(section).isNotEmpty) CvSectionCard(cv: cv, section: section),
      ],
    );
  }
}
