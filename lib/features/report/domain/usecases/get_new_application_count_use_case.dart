import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/report_repository.dart';

/// Şirketin henüz bakmadığı başvuru sayısı.
class GetNewApplicationCountUseCase implements UseCase<int, String> {
  const GetNewApplicationCountUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Result<int>> call(String companyId) => _repository.getNewApplicationCount(companyId);
}
