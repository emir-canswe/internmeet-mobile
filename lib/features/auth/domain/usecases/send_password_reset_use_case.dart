import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/auth_repository.dart';

/// Şifre sıfırlama e-postası gönderme (FR-AUTH-04). Parametre: e-posta adresi.
class SendPasswordResetUseCase implements UseCase<void, String> {
  const SendPasswordResetUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(String params) => _repository.sendPasswordReset(params);
}
