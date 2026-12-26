import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../domain/entities/cv_item.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_profile.dart';

/// Firestore dokümanı ↔ entity dönüşümleri – docs/04 §3.4–3.9.

StudentProfile profileFromFirestore(String uid, Map<String, dynamic> data) => StudentProfile(
      userId: uid,
      fullName: data['fullName'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      birthDate: _date(data['birthDate']),
      cityId: data['cityId'] as String? ?? '',
      universityId: data['universityId'] as String? ?? '',
      department: data['department'] as String? ?? '',
      grade: (data['grade'] as num?)?.toInt() ?? 1,
      gpa: (data['gpa'] as num?)?.toDouble(),
      about: data['about'] as String?,
      linkedinUrl: data['linkedinUrl'] as String?,
      githubUrl: data['githubUrl'] as String?,
      completionRate: (data['completionRate'] as num?)?.toInt() ?? 0,
      isCvComplete: data['isCvComplete'] as bool? ?? false,
    );

/// `visibleToCompanyIds` bilerek yazılmaz; onu yalnızca başvuru modülü değiştirir (CV-R6).
Map<String, Object?> profileToFirestore(StudentProfile profile) => {
      'userId': profile.userId,
      'fullName': profile.fullName.trim(),
      'phone': profile.phone,
      'birthDate': Timestamp.fromDate(profile.birthDate),
      'cityId': profile.cityId,
      'universityId': profile.universityId,
      'department': profile.department.trim(),
      'grade': profile.grade,
      'gpa': profile.gpa,
      'about': profile.about,
      'linkedinUrl': profile.linkedinUrl,
      'githubUrl': profile.githubUrl,
    };

/// Bölümün `student_profiles/{uid}` altındaki koleksiyonu – docs/04 §2.
String cvCollectionOf(CvSection section) => switch (section) {
      CvSection.personal => throw ArgumentError('Kişisel bilgiler alt koleksiyon değildir.'),
      CvSection.education => FirestoreCollections.educations,
      CvSection.experience => FirestoreCollections.experiences,
      CvSection.skill => FirestoreCollections.studentSkills,
      CvSection.certificate => FirestoreCollections.certificates,
      CvSection.language => FirestoreCollections.studentLanguages,
    };

CvItem cvItemFromFirestore(CvSection section, String id, Map<String, dynamic> data) {
  String text(String field) => data[field] as String? ?? '';
  return switch (section) {
    CvSection.personal => throw ArgumentError('Kişisel bilgiler liste kaydı değildir.'),
    CvSection.education => Education(
        id: id,
        schoolName: text('schoolName'),
        department: text('department'),
        degree: _option(EducationDegree.values, data['degree']),
        startDate: _date(data['startDate']),
        endDate: _optionalDate(data['endDate']),
        gpa: (data['gpa'] as num?)?.toDouble(),
      ),
    CvSection.experience => Experience(
        id: id,
        type: _option(ExperienceType.values, data['type']),
        title: text('title'),
        organization: text('organization'),
        description: data['description'] as String?,
        startDate: _date(data['startDate']),
        endDate: _optionalDate(data['endDate']),
      ),
    CvSection.skill => StudentSkill(
        id: id,
        skillId: id,
        skillName: text('skillName'),
        level: _option(SkillLevel.values, data['level']),
      ),
    CvSection.certificate => Certificate(
        id: id,
        name: text('name'),
        issuer: text('issuer'),
        issueDate: _date(data['issueDate']),
        credentialUrl: data['credentialUrl'] as String?,
      ),
    CvSection.language => StudentLanguage(
        id: id,
        language: text('language'),
        level: _option(LanguageLevel.values, data['level']),
      ),
  };
}

Map<String, Object?> cvItemToFirestore(CvItem item) => switch (item) {
      Education() => {
          'schoolName': item.schoolName.trim(),
          'department': item.department.trim(),
          'degree': item.degree.code,
          'startDate': Timestamp.fromDate(item.startDate),
          'endDate': _optionalTimestamp(item.endDate),
          'gpa': item.gpa,
        },
      Experience() => {
          'type': item.type.code,
          'title': item.title.trim(),
          'organization': item.organization.trim(),
          'description': item.description,
          'startDate': Timestamp.fromDate(item.startDate),
          'endDate': _optionalTimestamp(item.endDate),
        },
      StudentSkill() => {'skillId': item.skillId, 'skillName': item.skillName, 'level': item.level.code},
      Certificate() => {
          'name': item.name.trim(),
          'issuer': item.issuer.trim(),
          'issueDate': Timestamp.fromDate(item.issueDate),
          'credentialUrl': item.credentialUrl,
        },
      StudentLanguage() => {'language': item.language.trim(), 'level': item.level.code},
    };

DateTime _date(Object? value) => (value! as Timestamp).toDate();
DateTime? _optionalDate(Object? value) => (value as Timestamp?)?.toDate();
Timestamp? _optionalTimestamp(DateTime? value) => value == null ? null : Timestamp.fromDate(value);

/// Kod tanınmazsa ilk seçenek kullanılır.
T _option<T extends CodedOption>(List<T> values, Object? code) =>
    values.firstWhere((option) => option.code == code, orElse: () => values.first);
