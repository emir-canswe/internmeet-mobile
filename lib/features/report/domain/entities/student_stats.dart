import 'package:equatable/equatable.dart';

import '../../../application/domain/entities/application.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../application/domain/services/application_status_policy.dart';

/// Öğrencinin başvuru özeti (FR-REP-04).
class StudentStats extends Equatable {
  const StudentStats({required this.total, required this.ongoing, required this.accepted, required this.rejected});

  factory StudentStats.of(List<Application> applications) {
    int count(bool Function(ApplicationStatus status) test) =>
        applications.where((application) => test(application.status)).length;
    return StudentStats(
      total: applications.length,
      ongoing: count((status) => !ApplicationStatusPolicy.isFinal(status)),
      accepted: count((status) => status == ApplicationStatus.accepted),
      rejected: count((status) => status == ApplicationStatus.rejected),
    );
  }

  /// Geri çekilenler dahil.
  final int total;

  /// Henüz sonuçlanmamış başvurular.
  final int ongoing;
  final int accepted;
  final int rejected;

  @override
  List<Object?> get props => [total, ongoing, accepted, rejected];
}
