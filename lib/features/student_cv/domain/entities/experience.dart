part of 'cv_item.dart';

enum ExperienceType implements CodedOption {
  job('job', 'İş'),
  internship('internship', 'Staj'),
  project('project', 'Proje'),
  volunteer('volunteer', 'Gönüllülük');

  const ExperienceType(this.code, this.displayName);

  @override
  final String code;
  @override
  final String displayName;
}

/// İş, staj, proje ya da gönüllülük deneyimi – docs/04 §3.6 (FR-CV-03).
class Experience extends CvItem {
  const Experience({
    super.id = '',
    required this.type,
    required this.title,
    required this.organization,
    this.description,
    required this.startDate,
    this.endDate,
  });

  final ExperienceType type;
  final String title;
  final String organization;
  final String? description;
  final DateTime startDate;

  /// null ise devam ediyor.
  final DateTime? endDate;

  @override
  CvSection get section => CvSection.experience;

  @override
  List<Object?> get props => [id, type, title, organization, description, startDate, endDate];
}
