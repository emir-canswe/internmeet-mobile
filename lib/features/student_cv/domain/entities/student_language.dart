part of 'cv_item.dart';

enum LanguageLevel implements CodedOption {
  a1('A1', 'A1'),
  a2('A2', 'A2'),
  b1('B1', 'B1'),
  b2('B2', 'B2'),
  c1('C1', 'C1'),
  c2('C2', 'C2'),
  native('native', 'Ana dil');

  const LanguageLevel(this.code, this.displayName);

  @override
  final String code;
  @override
  final String displayName;
}

/// Yabancı dil ve seviyesi – docs/04 §3.9 (FR-CV-06).
class StudentLanguage extends CvItem {
  const StudentLanguage({super.id = '', required this.language, required this.level});

  final String language;
  final LanguageLevel level;

  @override
  CvSection get section => CvSection.language;

  @override
  List<Object?> get props => [id, language, level];
}
