import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../application/domain/entities/application_status.dart';
import '../entities/acceptance_rate.dart';
import '../repositories/report_repository.dart';

/// Sistem geneli kabul oranı (FR-REP-01, REP-R1).
class GetAcceptanceRateUseCase implements UseCase<AcceptanceRate, NoParams> {
  const GetAcceptanceRateUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Result<AcceptanceRate>> call(NoParams params) async {
    final result =
        await _repository.getApplicationCounts({ApplicationStatus.accepted, ApplicationStatus.rejected});
    return result.when<Result<AcceptanceRate>>(
      success: (counts) => Success(AcceptanceRate(
        accepted: counts[ApplicationStatus.accepted] ?? 0,
        rejected: counts[ApplicationStatus.rejected] ?? 0,
      )),
      failure: Error.new,
    );
  }
}
