import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/auth_repository.dart';

/// Hesap silme (FR-SET-03, AUTH-R7). Parametre: kullanıcının mevcut şifresi.
class DeleteAccountUseCase implements UseCase<void, String> {
  const DeleteAccountUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(String password) => _repository.deleteAccount(password: password);
}
