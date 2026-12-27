import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../application/domain/entities/application_status.dart';
import '../repositories/report_repository.dart';

/// Şirkete gelen başvuruların durumlara dağılımı (FR-REP-03, REP-R4).
class GetCompanyStatusDistributionUseCase implements UseCase<Map<ApplicationStatus, int>, String> {
  const GetCompanyStatusDistributionUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Result<Map<ApplicationStatus, int>>> call(String companyId) =>
      _repository.getApplicationCounts(ApplicationStatus.values.toSet(), companyId: companyId);
}
