import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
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

  /// Bu sayılar okunurken hata olur.
  final failing = <SystemCount>{};

  @override
  Future<Result<int>> getSystemCount(SystemCount count) async =>
      failing.contains(count) ? const Error(NetworkFailure()) : Success(counts[count]!);

  @override
  Future<Result<int>> getNewApplicationCount(String companyId) async => Success(newApplications);
}
