import '../../../../core/utils/result.dart';
import '../entities/application.dart';
import '../entities/application_detail.dart';
import '../entities/application_draft.dart';
import '../entities/application_status.dart';

abstract interface class ApplicationRepository {
  /// Öğrencinin bütün başvuruları, en yeni üstte.
  Stream<List<Application>> watchOfStudent(String studentId);

  /// Şirkete gelen başvurular, en yeni üstte; [postingId] verilirse yalnızca o ilanınkiler.
  Stream<List<Application>> watchOfCompany(String companyId, {String? postingId, required int limit});

  /// Sistemdeki bütün başvurular, en yeni üstte (FR-CAR-03).
  Stream<List<Application>> watchAll({required int limit});

  Stream<ApplicationDetail> watchDetail(String applicationId);

  Future<Result<bool>> hasApplied({required String studentId, required String postingId});

  /// Başvuru + ilk geçmiş kaydı + ilan sayacı + CV izni + şirkete bildirim birlikte yazılır (DB-03).
  Future<Result<void>> apply(ApplicationDraft draft);

  /// Durum + geçmiş + şirkete bildirim; planlanmış mülakat varsa iptal edilir (§6.4).
  Future<Result<void>> withdraw(Application application);

  /// Durum + geçmiş + öğrenciye bildirim. Kabulde kontenjan da aynı transaction'da kontrol edilir (DB-02).
  Future<Result<void>> changeStatus(
    Application application,
    ApplicationStatus to, {
    required String changedBy,
    String? note,
  });
}
