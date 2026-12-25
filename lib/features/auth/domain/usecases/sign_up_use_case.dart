import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignUpParams {
  const SignUpParams({
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
  });
  final String fullName;
  final String email;
  final String password;
  final AppRole role;
}

/// Yeni hesap açma (FR-AUTH-01).
class SignUpUseCase implements UseCase<AppUser, SignUpParams> {
  const SignUpUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AppUser>> call(SignUpParams params) async {
    // AUTH-R1: yalnızca öğrenci ve şirket kendi kendine kayıt olabilir (sunucuda da kontrol edilir: DB-07).
    if (!AppRole.selfRegisterable.contains(params.role)) {
      return const Error(ValidationFailure('Hesap türünü seçin.'));
    }
    return _repository.signUp(
      fullName: params.fullName,
      email: params.email,
      password: params.password,
      role: params.role,
    );
  }
}
