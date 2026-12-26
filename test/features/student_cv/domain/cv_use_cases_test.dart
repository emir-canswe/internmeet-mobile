import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_item.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_profile.dart';
import 'package:internmeet_mobile/features/student_cv/domain/services/cv_completion_calculator.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/delete_cv_item_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/save_cv_item_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/save_personal_info_use_case.dart';

import '../fake_cv_repository.dart';

void main() {
  late FakeCvRepository repository;
  setUp(() => repository = FakeCvRepository());

  Failure? failureOf(Result<void> result) => result.when(success: (_) => null, failure: (f) => f);
  Future<Failure?> save(CvItem item) async =>
      failureOf(await SaveCvItemUseCase(repository)(CvItemParams(studentId: 'u1', item: item)));
  Future<Failure?> delete(CvItem item) async =>
      failureOf(await DeleteCvItemUseCase(repository)(CvItemParams(studentId: 'u1', item: item)));

  test('ilk kişisel bilgi kaydında doluluk %30 yazılır (CV-R1, CV-R4)', () async {
    expect(failureOf(await SavePersonalInfoUseCase(repository)(sampleProfile)), isNull);
    expect(repository.cv.profile, sampleProfile);
    expect(repository.savedCompletion, const CvCompletion(rate: 30, isComplete: false));
  });

  test('geçersiz kişisel bilgi kaydedilmez', () async {
    final invalid = StudentProfile(
      userId: 'u1',
      fullName: 'Ali Veli',
      phone: '123',
      birthDate: sampleProfile.birthDate,
      cityId: '06',
      universityId: 'uni_odtu',
      department: 'Bilgisayar',
      grade: 3,
    );
    expect(failureOf(await SavePersonalInfoUseCase(repository)(invalid)), isA<ValidationFailure>());
    expect(repository.cv.profile, isNull);
  });

  test('eğitim eklenince CV uygun olur, silinince yeniden uygun olmaz (T-CV-05)', () async {
    repository.cv = StudentCv(profile: sampleProfile);
    expect(await save(sampleEducation), isNull);
    expect(repository.savedCompletion, const CvCompletion(rate: 50, isComplete: true));

    expect(await delete(repository.cv.items.single), isNull);
    expect(repository.savedCompletion, const CvCompletion(rate: 30, isComplete: false));
  });

  test('iki eğitimden biri silinince CV uygun kalır; düzenleme kaydı çoğaltmaz', () async {
    repository.cv = StudentCv(profile: sampleProfile, items: [sampleEducation]);
    final second = Education(
      schoolName: 'Ankara Lisesi',
      department: 'Sayısal',
      degree: EducationDegree.highSchool,
      startDate: DateTime(2018, 9),
      endDate: DateTime(2022, 6),
    );
    await save(second);
    await save(sampleEducation);
    expect(repository.cv.items, hasLength(2));
    await delete(sampleEducation);
    expect(repository.savedCompletion?.isComplete, isTrue);
  });

  test('kişisel bilgiler olmadan başka bölüm kaydedilemez (CV-R1)', () async {
    expect((await save(sampleLanguage))?.message, 'Önce kişisel bilgilerinizi kaydedin.');
    expect(repository.savedCompletion, isNull);
  });

  test('aynı yetenek ikinci kez eklenemez ama seviyesi değişebilir (CV-R5)', () async {
    repository.cv = StudentCv(profile: sampleProfile, items: [sampleSkill('dart')]);
    const again = StudentSkill(skillId: 'dart', skillName: 'dart', level: SkillLevel.advanced);
    expect((await save(again))?.message, 'Bu yetenek zaten ekli.');

    const edited = StudentSkill(id: 'dart', skillId: 'dart', skillName: 'dart', level: SkillLevel.advanced);
    expect(await save(edited), isNull);
    expect(repository.cv.items, [edited]);
  });

  test('CV okunamazsa hiçbir şey yazılmaz', () async {
    repository
      ..cv = StudentCv(profile: sampleProfile)
      ..nextFailure = const NetworkFailure();
    expect(await save(sampleEducation), isA<NetworkFailure>());
    expect(repository.savedCompletion, isNull);
  });
}
