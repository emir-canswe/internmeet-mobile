part of 'cv_item.dart';

enum SkillLevel implements CodedOption {
  beginner('beginner', 'Başlangıç'),
  intermediate('intermediate', 'Orta'),
  advanced('advanced', 'İleri');

  const SkillLevel(this.code, this.displayName);

  @override
  final String code;
  @override
  final String displayName;
}

/// Öğrencinin yeteneği ve seviyesi – docs/04 §3.7 (FR-CV-04).
/// Kaydedilince ID'si [skillId] olur; bu yüzden aynı yetenek iki kez tutulamaz (CV-R5).
class StudentSkill extends CvItem {
  const StudentSkill({super.id = '', required this.skillId, required this.skillName, required this.level});

  final String skillId;
  final String skillName;
  final SkillLevel level;

  @override
  CvSection get section => CvSection.skill;

  @override
  List<Object?> get props => [id, skillId, skillName, level];
}
