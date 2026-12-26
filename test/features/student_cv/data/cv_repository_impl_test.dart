import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/features/student_cv/data/datasources/cv_remote_data_source.dart';
import 'package:internmeet_mobile/features/student_cv/data/repositories/cv_repository_impl.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_item.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_section.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/services/cv_completion_calculator.dart';
import 'package:mocktail/mocktail.dart';

import '../fake_cv_repository.dart';

class _MockRemote extends Mock implements CvRemoteDataSource {}

void main() {
  const completion = CvCompletion(rate: 50, isComplete: true);
  const completionData = {'completionRate': 50, 'isCvComplete': true};
  const collections = ['educations', 'experiences', 'student_skills', 'certificates', 'student_languages'];

  late _MockRemote remote;
  late CvRepositoryImpl repository;
  setUp(() {
    remote = _MockRemote();
    repository = CvRepositoryImpl(remote);
    when(() => remote.saveProfile(any(), any())).thenAnswer((_) async {});
    when(() => remote.saveItem(any(), any(), any(), any(), completion: any(named: 'completion')))
        .thenAnswer((_) async {});
    when(() => remote.deleteItem(any(), any(), any(), completion: any(named: 'completion')))
        .thenAnswer((_) async {});
  });

  /// Kaydedilen alanları yakalar; okununca aynı kaydın geri geldiğini göstermek için kullanılır.
  Future<Map<String, Object?>> savedData(CvItem item, String collection, String? id) async {
    await repository.saveItem('u1', item, completion);
    return verify(() => remote.saveItem('u1', collection, any(that: equals(id)), captureAny(), completion: completionData))
        .captured
        .single as Map<String, Object?>;
  }

  test('her bölüm kendi koleksiyonuna yazılır ve aynı bilgilerle geri okunur (04 §3.5–3.9)', () async {
    final items = [sampleEducation, sampleExperience, sampleSkill('dart'), sampleCertificate, sampleLanguage];
    when(() => remote.fetchProfile('u1')).thenAnswer((_) async => null);
    for (final (index, item) in items.indexed) {
      final data = await savedData(item, collections[index], item.id);
      when(() => remote.fetchItems('u1', collections[index])).thenAnswer((_) async => [(id: item.id, data: data)]);
    }
    final cv = (await repository.getCv('u1')).when(success: (cv) => cv, failure: (f) => fail(f.message));
    expect(cv, StudentCv(items: items));
  });

  test('yeni kayıtta ID null, yetenekte skillId verilir (CV-R5)', () async {
    await savedData(const StudentLanguage(language: 'Almanca', level: LanguageLevel.a1), 'student_languages', null);
    await savedData(
      const StudentSkill(skillId: 'git', skillName: 'Git', level: SkillLevel.beginner),
      'student_skills',
      'git',
    );
  });

  test('profil doluluk bilgisiyle yazılır; visibleToCompanyIds\'e dokunulmaz (CV-R4, CV-R6)', () async {
    await repository.saveProfile(sampleProfile, completion);
    final data = verify(() => remote.saveProfile('u1', captureAny())).captured.single as Map<String, Object?>;
    expect(data.keys, unorderedEquals([
      'userId', 'fullName', 'phone', 'birthDate', 'cityId', 'universityId', 'department', 'grade', //
      'gpa', 'about', 'linkedinUrl', 'githubUrl', 'completionRate', 'isCvComplete',
    ]));
    expect(data['birthDate'], isA<Timestamp>());
    expect(data['completionRate'], 50);
  });

  test('silme de doluluk bilgisini yazar (CV-R4)', () async {
    await repository.deleteItem('u1', sampleEducation, completion);
    verify(() => remote.deleteItem('u1', 'educations', 'e1', completion: completionData)).called(1);
  });

  test('canlı CV: bütün parçalar gelince yayınlanır, en yeni eğitim üsttedir, hata Failure olur', () async {
    final profile = StreamController<Map<String, dynamic>?>();
    final items = {for (final name in collections) name: StreamController<List<CvDocument>>()};
    when(() => remote.watchProfile('u1')).thenAnswer((_) => profile.stream);
    for (final name in collections) {
      when(() => remote.watchItems('u1', name)).thenAnswer((_) => items[name]!.stream);
    }
    final received = <StudentCv>[];
    final errors = <Object>[];
    final subscription = repository.watchCv('u1').listen(received.add, onError: errors.add);

    profile.add(null);
    for (final name in collections.skip(1)) {
      items[name]!.add([]);
    }
    await pumpEventQueue();
    expect(received, isEmpty);

    Map<String, dynamic> education(int year) => {
          'schoolName': 'Okul $year',
          'department': 'Bölüm',
          'degree': 'bachelor',
          'startDate': Timestamp.fromDate(DateTime(year)),
          'endDate': null,
        };
    items['educations']!.add([(id: 'a', data: education(2018)), (id: 'b', data: education(2022))]);
    await pumpEventQueue();
    expect(received.single.profile, isNull);
    expect(received.single.itemsOf(CvSection.education).map((item) => item.id), ['b', 'a']);

    profile.addError(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'));
    await pumpEventQueue();
    expect(errors.single, isA<NetworkFailure>());

    await subscription.cancel();
    expect(profile.hasListener, isFalse);
    expect(items.values.any((controller) => controller.hasListener), isFalse);
  });

  test('yetkisiz okuma PermissionFailure döner (T-CV-07\'nin uygulama tarafı)', () async {
    when(() => remote.fetchProfile(any()))
        .thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'));
    when(() => remote.fetchItems(any(), any())).thenAnswer((_) async => []);
    expect((await repository.getCv('u2')).when(success: (_) => null, failure: (f) => f), isA<PermissionFailure>());
  });
}
