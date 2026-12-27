import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../application/domain/entities/application_status.dart';
import '../repositories/report_repository.dart';

/// Şirketin henüz bakmadığı başvuru sayısı.
class GetNewApplicationCountUseCase implements UseCase<int, String> {
  const GetNewApplicationCountUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Result<int>> call(String companyId) async {
    final result = await _repository.getApplicationCounts({ApplicationStatus.pending}, companyId: companyId);
    return result.when<Result<int>>(
      success: (counts) => Success(counts[ApplicationStatus.pending] ?? 0),
      failure: Error.new,
    );
  }
}
