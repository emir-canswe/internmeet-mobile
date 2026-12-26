import 'package:equatable/equatable.dart';

/// Öğrencinin kişisel bilgileri; CV'nin başlığı – docs/04 §3.4 (FR-CV-01).
class StudentProfile extends Equatable {
  const StudentProfile({
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.birthDate,
    required this.cityId,
    required this.universityId,
    required this.department,
    required this.grade,
    this.gpa,
    this.about,
    this.linkedinUrl,
    this.githubUrl,
    this.completionRate = 0,
    this.isCvComplete = false,
  });

  final String userId;
  final String fullName;
  final String phone;
  final DateTime birthDate;
  final String cityId;
  final String universityId;
  final String department;

  /// 1–6; 6 = mezun.
  final int grade;
  final double? gpa;
  final String? about;
  final String? linkedinUrl;
  final String? githubUrl;

  /// Son kayıtta hesaplanan doluluk (CV-R2) ve başvuru uygunluğu (CV-R3). Kaydederken yeniden hesaplanır.
  final int completionRate;
  final bool isCvComplete;

  @override
  List<Object?> get props => [
        userId, fullName, phone, birthDate, cityId, universityId, department, grade, //
        gpa, about, linkedinUrl, githubUrl, completionRate, isCvComplete,
      ];
}
