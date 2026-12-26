import 'package:flutter/material.dart';

import '../../../../core/utils/app_date_format.dart';
import '../../domain/entities/cv_item.dart';
import '../../domain/entities/cv_section.dart';

/// Bölümlerin ve kayıtların ekrandaki metin ve ikonları.
extension CvSectionTexts on CvSection {
  IconData get icon => switch (this) {
        CvSection.personal => Icons.person_outline,
        CvSection.education => Icons.school_outlined,
        CvSection.experience => Icons.work_outline,
        CvSection.skill => Icons.lightbulb_outline,
        CvSection.certificate => Icons.workspace_premium_outlined,
        CvSection.language => Icons.translate,
      };

  String get emptyMessage => switch (this) {
        CvSection.personal => 'Henüz kişisel bilgilerinizi eklemediniz.',
        CvSection.education => 'Henüz eğitim bilgisi eklemediniz.',
        CvSection.experience => 'Henüz deneyim eklemediniz.',
        CvSection.skill => 'Henüz yetenek eklemediniz.',
        CvSection.certificate => 'Henüz sertifika eklemediniz.',
        CvSection.language => 'Henüz yabancı dil eklemediniz.',
      };

  /// S10'un başlığı.
  String formTitle({required bool isNew}) {
    if (this == CvSection.personal) return title;
    final name = switch (this) {
      CvSection.skill => 'Yetenek',
      CvSection.certificate => 'Sertifika',
      CvSection.language => 'Dil',
      _ => title,
    };
    return isNew ? '$name Ekle' : '$name Düzenle';
  }
}

extension CvItemTexts on CvItem {
  String get titleText => switch (this) {
        Education(:final schoolName) => schoolName,
        Experience(:final title) => title,
        StudentSkill(:final skillName) => skillName,
        Certificate(:final name) => name,
        StudentLanguage(:final language) => language,
      };

  /// Başlığın altındaki satırlar.
  List<String> get detailTexts => switch (this) {
        Education(:final degree, :final department, :final startDate, :final endDate, :final gpa) => [
            '${degree.displayName} · $department',
            AppDateFormat.period(startDate, endDate),
            if (gpa != null) 'Ortalama: ${gpaText(gpa)}',
          ],
        Experience(:final type, :final organization, :final startDate, :final endDate, :final description) => [
            '${type.displayName} · $organization',
            AppDateFormat.period(startDate, endDate),
            ?description,
          ],
        StudentSkill(:final level) => [level.displayName],
        Certificate(:final issuer, :final issueDate, :final credentialUrl) => [
            '$issuer · ${AppDateFormat.date(issueDate)}',
            ?credentialUrl,
          ],
        StudentLanguage(:final level) => [level.displayName],
      };
}

String gpaText(double gpa) => gpa.toStringAsFixed(2);

String gradeText(int grade) => grade == 6 ? 'Mezun' : '$grade. sınıf';
