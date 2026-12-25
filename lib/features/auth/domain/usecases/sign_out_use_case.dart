import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/auth_repository.dart';

/// Çıkış (FR-AUTH-06).
class SignOutUseCase implements UseCase<void, NoParams> {
  const SignOutUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.signOut();
}
