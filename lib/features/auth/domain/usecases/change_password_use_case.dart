import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/auth_repository.dart';

class ChangePasswordParams {
  const ChangePasswordParams({required this.current, required this.newPassword});
  final String current;
  final String newPassword;
}

/// Mevcut şifre doğrulanarak şifre değiştirme (FR-SET-02).
class ChangePasswordUseCase implements UseCase<void, ChangePasswordParams> {
  const ChangePasswordUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(ChangePasswordParams params) =>
      _repository.changePassword(current: params.current, newPassword: params.newPassword);
}
