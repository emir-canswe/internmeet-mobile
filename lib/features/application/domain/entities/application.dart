import 'package:equatable/equatable.dart';

import 'application_status.dart';

/// Öğrencinin bir ilana başvurusu – docs/04 §3.13.
class Application extends Equatable {
  const Application({
    required this.id,
    required this.postingId,
    required this.postingTitle,
    required this.companyId,
    required this.companyName,
    required this.studentId,
    required this.studentName,
    required this.studentUniversity,
    required this.status,
    this.coverLetter,
    this.createdAt,
  });

  /// Başvurunun ID'si yalnızca burada üretilir (APP-R3). Aynı öğrenci ve ilan hep aynı ID'yi verdiği için
  /// ikinci başvuru veritabanında da mümkün değildir (FR-APP-02).
  static String idOf(String postingId, String studentId) => '${postingId}_$studentId';

  final String id;
  final String postingId;
  final String postingTitle;
  final String companyId;
  final String companyName;
  final String studentId;
  final String studentName;
  final String studentUniversity;
  final ApplicationStatus status;

  /// Ön yazı; isteğe bağlı.
  final String? coverLetter;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
        id, postingId, postingTitle, companyId, companyName, studentId, studentName, //
        studentUniversity, status, coverLetter, createdAt,
      ];
}
