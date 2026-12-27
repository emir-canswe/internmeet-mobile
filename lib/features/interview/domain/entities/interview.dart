import 'package:equatable/equatable.dart';

import 'interview_info.dart';
import 'interview_result.dart';
import 'interview_status.dart';

/// Bir başvuru için planlanan mülakat – docs/04 §3.15.
class Interview extends Equatable {
  const Interview({
    required this.id,
    required this.applicationId,
    required this.postingTitle,
    required this.companyId,
    required this.companyName,
    required this.studentId,
    required this.studentName,
    required this.info,
    required this.status,
    this.result,
    this.evaluation,
  });

  /// Başvurunun kaçıncı mülakatı olduğu ID'ye yazılır. İki yetkili aynı anda planlarsa ikisi de aynı ID'yi
  /// üretir ve ikincisi reddedilir (INT-R5).
  static String idOf(String applicationId, int sequence) => '${applicationId}_$sequence';

  final String id;
  final String applicationId;
  final String postingTitle;
  final String companyId;
  final String companyName;
  final String studentId;
  final String studentName;
  final InterviewInfo info;
  final InterviewStatus status;

  /// Yalnızca tamamlanmış mülakatta doludur.
  final InterviewResult? result;
  final String? evaluation;

  bool get isScheduled => status == InterviewStatus.scheduled;

  /// Sonuç ancak mülakat saati geldikten sonra girilebilir (INT-R6).
  bool get hasStarted => !info.scheduledAt.isAfter(DateTime.now());

  /// Süresi dolana kadar "Yaklaşan" listesinde kalır; öğrenci görüşme sırasında da linke ulaşabilsin.
  bool get isUpcoming =>
      isScheduled && info.scheduledAt.add(Duration(minutes: info.durationMinutes)).isAfter(DateTime.now());

  @override
  List<Object?> get props => [
        id, applicationId, postingTitle, companyId, companyName, studentId, studentName, //
        info, status, result, evaluation,
      ];
}
