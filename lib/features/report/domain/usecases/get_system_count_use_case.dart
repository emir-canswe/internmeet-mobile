import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/system_count.dart';
import '../repositories/report_repository.dart';

/// Sistem geneli tek bir sayı (FR-REP-01). Kartlar birbirinden bağımsız yüklensin diye sayılar ayrı istenir.
class GetSystemCountUseCase implements UseCase<int, SystemCount> {
  const GetSystemCountUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Result<int>> call(SystemCount count) => _repository.getSystemCount(count);
}
