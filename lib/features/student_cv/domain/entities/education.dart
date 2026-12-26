part of 'cv_item.dart';

enum EducationDegree implements CodedOption {
  highSchool('high_school', 'Lise'),
  associate('associate', 'Ön lisans'),
  bachelor('bachelor', 'Lisans'),
  master('master', 'Yüksek lisans');

  const EducationDegree(this.code, this.displayName);

  @override
  final String code;
  @override
  final String displayName;
}

/// Eğitim kaydı – docs/04 §3.5 (FR-CV-02).
class Education extends CvItem {
  const Education({
    super.id = '',
    required this.schoolName,
    required this.department,
    required this.degree,
    required this.startDate,
    this.endDate,
    this.gpa,
  });

  final String schoolName;
  final String department;
  final EducationDegree degree;
  final DateTime startDate;

  /// null ise devam ediyor.
  final DateTime? endDate;
  final double? gpa;

  @override
  CvSection get section => CvSection.education;

  @override
  List<Object?> get props => [id, schoolName, department, degree, startDate, endDate, gpa];
}
