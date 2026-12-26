import 'dart:async';

import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_item.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_profile.dart';
import 'package:internmeet_mobile/features/student_cv/domain/repositories/cv_repository.dart';
import 'package:internmeet_mobile/features/student_cv/domain/services/cv_completion_calculator.dart';

/// Bellekte çalışan sahte repository; yazılanlar [watchCv] ile ekrana yansır.
class FakeCvRepository implements CvRepository {
  FakeCvRepository([this.cv = const StudentCv()]);

  StudentCv cv;
  Failure? nextFailure;

  /// Son yazmada kaydedilen doluluk bilgisi (CV-R4).
  CvCompletion? savedCompletion;

  final _changes = StreamController<StudentCv>.broadcast();
  var _nextId = 1;

  @override
  Stream<StudentCv> watchCv(String studentId) async* {
    if (nextFailure != null) throw nextFailure!;
    yield cv;
    yield* _changes.stream;
  }

  @override
  Future<Result<StudentCv>> getCv(String studentId) async =>
      nextFailure == null ? Success(cv) : Error(nextFailure!);

  @override
  Future<Result<void>> saveProfile(StudentProfile profile, CvCompletion completion) async =>
      _write(cv.withProfile(profile), completion);

  @override
  Future<Result<void>> saveItem(String studentId, CvItem item, CvCompletion completion) async =>
      _write(cv.withItem(item.isNew ? _withId(item) : item), completion);

  @override
  Future<Result<void>> deleteItem(String studentId, CvItem item, CvCompletion completion) async =>
      _write(cv.withoutItem(item), completion);

  Result<void> _write(StudentCv value, CvCompletion completion) {
    cv = value;
    savedCompletion = completion;
    _changes.add(value);
    return const Success(null);
  }

  CvItem _withId(CvItem item) {
    final id = 'id${_nextId++}';
    return switch (item) {
      Education() => Education(
          id: id,
          schoolName: item.schoolName,
          department: item.department,
          degree: item.degree,
          startDate: item.startDate,
          endDate: item.endDate,
          gpa: item.gpa,
        ),
      Experience() => Experience(
          id: id,
          type: item.type,
          title: item.title,
          organization: item.organization,
          description: item.description,
          startDate: item.startDate,
          endDate: item.endDate,
        ),
      StudentSkill() =>
        StudentSkill(id: item.skillId, skillId: item.skillId, skillName: item.skillName, level: item.level),
      Certificate() => Certificate(
          id: id,
          name: item.name,
          issuer: item.issuer,
          issueDate: item.issueDate,
          credentialUrl: item.credentialUrl,
        ),
      StudentLanguage() => StudentLanguage(id: id, language: item.language, level: item.level),
    };
  }
}

// ---------- Örnek veriler ----------

final sampleProfile = StudentProfile(
  userId: 'u1',
  fullName: 'Ali Veli',
  phone: '05551112233',
  birthDate: DateTime(DateTime.now().year - 21, 1, 15),
  cityId: '06',
  universityId: 'uni_odtu',
  department: 'Bilgisayar Mühendisliği',
  grade: 3,
);

/// CV'si başvuruya hazır öğrenci.
final completeProfile = StudentProfile(
  userId: 'u1',
  fullName: 'Ali Veli',
  phone: '05551112233',
  birthDate: DateTime(2004, 1, 15),
  cityId: '06',
  universityId: 'uni_odtu',
  department: 'Bilgisayar Mühendisliği',
  grade: 3,
  completionRate: 80,
  isCvComplete: true,
);

final sampleEducation = Education(
  id: 'e1',
  schoolName: 'ODTÜ',
  department: 'Bilgisayar Mühendisliği',
  degree: EducationDegree.bachelor,
  startDate: DateTime(2022, 9, 1),
);

final sampleExperience = Experience(
  id: 'x1',
  type: ExperienceType.internship,
  title: 'Mobil Stajyer',
  organization: 'Test A.Ş.',
  startDate: DateTime(2024, 7, 1),
  endDate: DateTime(2024, 9, 1),
);

StudentSkill sampleSkill(String id) =>
    StudentSkill(id: id, skillId: id, skillName: id, level: SkillLevel.intermediate);

final sampleCertificate = Certificate(id: 'c1', name: 'Flutter', issuer: 'Udemy', issueDate: DateTime(2024, 3, 5));

const sampleLanguage = StudentLanguage(id: 'l1', language: 'İngilizce', level: LanguageLevel.b2);
