import '../../../../core/utils/list_page.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../entities/user_filter.dart';
import '../repositories/user_admin_repository.dart';

/// Kullanıcı listesinin bir sayfası: e-posta araması ve rol filtresi (FR-ADM-01, USR-R6).
class SearchUsersUseCase {
  const SearchUsersUseCase(this._repository);
  final UserAdminRepository _repository;

  Future<Result<ListPage<AppUser>>> call(UserFilter filter, {Object? cursor}) =>
      _repository.search(filter, cursor: cursor);
}
