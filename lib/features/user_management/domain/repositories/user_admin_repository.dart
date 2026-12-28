import '../../../../core/constants/app_role.dart';
import '../../../../core/utils/list_page.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../entities/user_change_actor.dart';
import '../entities/user_filter.dart';

/// Admin'in kullanıcılar üzerindeki işlemleri – docs/modules/user-management.md.
abstract interface class UserAdminRepository {
  /// [cursor]: önceki sayfadan gelen `nextCursor`; ilk sayfada null (USR-R6).
  Future<Result<ListPage<AppUser>>> search(UserFilter filter, {Object? cursor});

  Future<Result<AppUser>> getById(String userId);

  /// Son admin kontrolü için (USR-R5).
  Future<Result<int>> countActiveAdmins();

  /// Rol ve işlem kaydı aynı anda yazılır (USR-R1).
  Future<Result<void>> changeRole(AppUser user, AppRole newRole, UserChangeActor actor);

  /// Hesap durumu ve işlem kaydı aynı anda yazılır (USR-R2).
  Future<Result<void>> setActive(AppUser user, {required bool isActive, required UserChangeActor actor});
}
