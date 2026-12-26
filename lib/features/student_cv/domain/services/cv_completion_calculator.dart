import 'package:equatable/equatable.dart';

import '../entities/cv_section.dart';
import '../entities/student_cv.dart';

/// Hesabın sonucu: doluluk yüzdesi ve başvuruya uygunluk.
class CvCompletion extends Equatable {
  const CvCompletion({required this.rate, required this.isComplete});

  /// 0–100.
  final int rate;
  final bool isComplete;

  @override
  List<Object?> get props => [rate, isComplete];
}

/// CV doluluk oranını ve başvuruya uygunluğu hesaplar (CV-R2, CV-R3). Saf Dart'tır; veritabanı bilmez.
class CvCompletionCalculator {
  const CvCompletionCalculator._();

  static CvCompletion calculate(StudentCv cv) {
    int points(CvSection section, {required int atLeast, required int worth}) =>
        cv.itemsOf(section).length >= atLeast ? worth : 0;

    // Kişisel bilgiler zorunlu alanları dolmadan kaydedilemez; profil varsa bu bölüm tamamdır.
    final hasProfile = cv.profile != null;
    final hasAbout = (cv.profile?.about ?? '').trim().isNotEmpty;
    final hasEducation = cv.itemsOf(CvSection.education).isNotEmpty;

    return CvCompletion(
      rate: (hasProfile ? 30 : 0) +
          (hasAbout ? 5 : 0) +
          points(CvSection.education, atLeast: 1, worth: 20) +
          points(CvSection.experience, atLeast: 1, worth: 15) +
          points(CvSection.skill, atLeast: 3, worth: 15) +
          points(CvSection.language, atLeast: 1, worth: 10) +
          points(CvSection.certificate, atLeast: 1, worth: 5),
      isComplete: hasProfile && hasEducation,
    );
  }

  /// Başvuru için eksik olan zorunlu bölümler; ekrandaki uyarıda gösterilir (FR-CV-08).
  static List<CvSection> missingSections(StudentCv cv) => [
        if (cv.profile == null) CvSection.personal,
        if (cv.itemsOf(CvSection.education).isEmpty) CvSection.education,
      ];
}
