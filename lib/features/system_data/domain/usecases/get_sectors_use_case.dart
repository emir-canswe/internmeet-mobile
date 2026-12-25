import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/lookup_item.dart';
import '../repositories/lookup_repository.dart';

/// Sektörler; pasif olanlar da gelir.
class GetSectorsUseCase implements UseCase<List<Sector>, NoParams> {
  const GetSectorsUseCase(this._repository);
  final LookupRepository _repository;

  @override
  Future<Result<List<Sector>>> call(NoParams params) => _repository.getSectors();
}
