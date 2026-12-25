part of 'lookup_item.dart';

enum SkillCategory {
  technical('technical', 'Teknik'),
  tool('tool', 'Araç'),
  soft('soft', 'Kişisel');

  const SkillCategory(this.code, this.displayName);

  /// Firestore'daki değer (04 §3.21).
  final String code;
  final String displayName;

  static SkillCategory fromCode(String? code) =>
      values.firstWhere((category) => category.code == code, orElse: () => technical);
}

class Skill extends LookupItem {
  const Skill({required super.id, required super.name, super.isActive, required this.category});

  final SkillCategory category;

  @override
  List<Object?> get props => [...super.props, category];
}
