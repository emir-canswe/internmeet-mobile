import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/lookup_item.dart';
import '../repositories/lookup_repository.dart';

/// Üniversiteler; pasif olanlar da gelir.
class GetUniversitiesUseCase implements UseCase<List<University>, NoParams> {
  const GetUniversitiesUseCase(this._repository);
  final LookupRepository _repository;

  @override
  Future<Result<List<University>>> call(NoParams params) => _repository.getUniversities();
}
