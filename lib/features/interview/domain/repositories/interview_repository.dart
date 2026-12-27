import '../../../../core/utils/result.dart';
import '../../../application/domain/entities/application.dart';
import '../entities/interview.dart';
import '../entities/interview_info.dart';
import '../entities/interview_result.dart';

/// Bir başvurunun mülakatlarını kim istiyor? Güvenlik kuralı sorguda bunlardan birini görmek ister:
/// şirket kendi [companyId]'sini, öğrenci kendi [studentId]'sini verir.
typedef InterviewFilter = ({String applicationId, String? companyId, String? studentId});

abstract interface class InterviewRepository {
  /// Öğrencinin bütün mülakatları, tarihe göre artan.
  Stream<List<Interview>> watchOfStudent(String studentId);

  /// Bir başvurunun mülakatları, en yeni üstte.
  Stream<List<Interview>> watchOfApplication(InterviewFilter filter);

  Future<Result<List<Interview>>> getOfApplication(InterviewFilter filter);

  Future<Result<Interview>> getById(String interviewId);

  /// Mülakat + öğrenciye bildirim (INT-R4).
  Future<Result<void>> schedule(
    Application application,
    InterviewInfo info, {
    required String interviewId,
    required String createdBy,
  });

  Future<Result<void>> update(Interview interview, InterviewInfo info, {required String changedBy});

  /// Mülakat silinmez, iptal edilir (INT-R8).
  Future<Result<void>> cancel(Interview interview, {required String changedBy});

  Future<Result<void>> recordResult(Interview interview, InterviewResult result, {String? evaluation});
}
