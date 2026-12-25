import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/lookup_item.dart';
import '../repositories/lookup_repository.dart';

class SetLookupItemActiveParams {
  const SetLookupItemActiveParams(this.item, {required this.isActive});
  final LookupItem item;
  final bool isActive;
}

/// Kaydı pasifleştirir ya da aktifleştirir; kayıt hiçbir zaman silinmez (SYS-R3).
class SetLookupItemActiveUseCase implements UseCase<void, SetLookupItemActiveParams> {
  const SetLookupItemActiveUseCase(this._repository);
  final LookupRepository _repository;

  @override
  Future<Result<void>> call(SetLookupItemActiveParams params) async {
    // SYS-R5
    if (params.item is City) return const Error(ValidationFailure('Şehirler yalnızca görüntülenebilir.'));
    return _repository.setActive(params.item, isActive: params.isActive);
  }
}
