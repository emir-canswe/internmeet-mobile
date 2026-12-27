import '../../../../core/utils/result.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../posting/domain/entities/posting.dart';
import '../entities/system_count.dart';

abstract interface class ReportRepository {
  /// Yalnızca kariyer merkezi ve yönetici okuyabilir.
  Future<Result<int>> getSystemCount(SystemCount count);

  /// Verilen durumların her birindeki başvuru sayısı. [companyId] verilirse yalnızca o şirketinkiler
  /// (REP-R4); verilmezse sistem geneli.
  Future<Result<Map<ApplicationStatus, int>>> getApplicationCounts(
    Set<ApplicationStatus> statuses, {
    String? companyId,
  });

  /// Sektör id'si → yayındaki ilan sayısı (REP-R2).
  Future<Result<Map<String, int>>> getPublishedCountsBySector(Iterable<String> sectorIds);

  /// En çok başvuru alan ilanlar (REP-R3).
  Future<Result<List<Posting>>> getMostAppliedPostings({required int limit});
}
