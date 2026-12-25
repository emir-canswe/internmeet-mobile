import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignInParams {
  const SignInParams({required this.email, required this.password});
  final String email;
  final String password;
}

/// E-posta ve şifreyle giriş (FR-AUTH-03).
class SignInUseCase implements UseCase<AppUser, SignInParams> {
  const SignInUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AppUser>> call(SignInParams params) =>
      _repository.signIn(email: params.email, password: params.password);
}
