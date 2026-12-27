import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting.dart';
import 'package:internmeet_mobile/features/report/domain/entities/system_count.dart';
import 'package:internmeet_mobile/features/report/domain/repositories/report_repository.dart';

class FakeReportRepository implements ReportRepository {
  final counts = {
    SystemCount.users: 48,
    SystemCount.students: 40,
    SystemCount.companies: 6,
    SystemCount.pendingCompanies: 2,
    SystemCount.publishedPostings: 9,
    SystemCount.applications: 31,
  };
  int newApplications = 4;

  /// Durumlara göre başvuru sayıları; `pending` için [newApplications] kullanılır.
  final statusCounts = <ApplicationStatus, int>{};
  final sectorCounts = <String, int>{};
  final postings = <Posting>[];

  /// Başvuru sayısı istenen şirketler; sistem geneli istekte null eklenir.
  final requestedCompanies = <String?>[];

  /// Bu sayılar okunurken hata olur.
  final failing = <SystemCount>{};
  Failure? sectorFailure;

  @override
  Future<Result<int>> getSystemCount(SystemCount count) async =>
      failing.contains(count) ? const Error(NetworkFailure()) : Success(counts[count]!);

  @override
  Future<Result<Map<ApplicationStatus, int>>> getApplicationCounts(
    Set<ApplicationStatus> statuses, {
    String? companyId,
  }) async {
    requestedCompanies.add(companyId);
    return Success({
      for (final status in statuses)
        status: status == ApplicationStatus.pending ? newApplications : statusCounts[status] ?? 0,
    });
  }

  @override
  Future<Result<Map<String, int>>> getPublishedCountsBySector(Iterable<String> sectorIds) async =>
      sectorFailure == null
          ? Success({for (final id in sectorIds) id: sectorCounts[id] ?? 0})
          : Error(sectorFailure!);

  @override
  Future<Result<List<Posting>>> getMostAppliedPostings({required int limit}) async =>
      Success(postings.take(limit).toList());
}
