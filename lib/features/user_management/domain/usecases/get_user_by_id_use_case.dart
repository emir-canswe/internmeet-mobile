import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../repositories/user_admin_repository.dart';

/// Tek kullanıcı; işlem kaydında işlemi yapanın adını göstermek için (FR-ADM-07).
class GetUserByIdUseCase implements UseCase<AppUser, String> {
  const GetUserByIdUseCase(this._repository);
  final UserAdminRepository _repository;

  @override
  Future<Result<AppUser>> call(String userId) => _repository.getById(userId);
}
