import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/lookup_item.dart';
import '../repositories/lookup_repository.dart';

/// Şehirler (81 il); pasif olanlar da gelir.
class GetCitiesUseCase implements UseCase<List<City>, NoParams> {
  const GetCitiesUseCase(this._repository);
  final LookupRepository _repository;

  @override
  Future<Result<List<City>>> call(NoParams params) => _repository.getCities();
}
