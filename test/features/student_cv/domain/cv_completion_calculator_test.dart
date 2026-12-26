import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_section.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_profile.dart';
import 'package:internmeet_mobile/features/student_cv/domain/services/cv_completion_calculator.dart';

import '../fake_cv_repository.dart';

void main() {
  CvCompletion calculate(StudentCv cv) => CvCompletionCalculator.calculate(cv);

  final withAbout = StudentProfile(
    userId: 'u1',
    fullName: 'Ali Veli',
    phone: '05551112233',
    birthDate: DateTime(2004),
    cityId: '06',
    universityId: 'uni_odtu',
    department: 'Bilgisayar',
    grade: 3,
    about: 'Mobil geliştirmeyi seviyorum.',
  );

  test('boş CV: %0, başvuruya uygun değil (T-CV-01)', () {
    expect(calculate(const StudentCv()), const CvCompletion(rate: 0, isComplete: false));
    expect(
      CvCompletionCalculator.missingSections(const StudentCv()),
      [CvSection.personal, CvSection.education],
    );
  });

  test('kişisel bilgi + 1 eğitim: %50, uygun (T-CV-02)', () {
    final cv = StudentCv(profile: sampleProfile, items: [sampleEducation]);
    expect(calculate(cv), const CvCompletion(rate: 50, isComplete: true));
    expect(CvCompletionCalculator.missingSections(cv), isEmpty);
  });

  test('bütün bölümler dolu: %100 (T-CV-03)', () {
    final cv = StudentCv(profile: withAbout, items: [
      sampleEducation,
      sampleExperience,
      for (final id in ['a', 'b', 'c']) sampleSkill(id),
      sampleCertificate,
      sampleLanguage,
    ]);
    expect(calculate(cv), const CvCompletion(rate: 100, isComplete: true));
  });

  test('yetenek puanı 3 yetenekle gelir; eğitimsiz CV uygun değildir', () {
    StudentCv cv(int skills) =>
        StudentCv(profile: sampleProfile, items: [for (var i = 0; i < skills; i++) sampleSkill('s$i')]);
    expect(calculate(cv(2)), const CvCompletion(rate: 30, isComplete: false));
    expect(calculate(cv(3)), const CvCompletion(rate: 45, isComplete: false));
  });
}
