import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/permission.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../user_management/domain/entities/user_change_actor.dart';
import '../../domain/entities/role_definition.dart';
import '../../domain/usecases/update_role_permission_use_case.dart';
import 'role_providers.dart';

final roleActionControllerProvider =
    NotifierProvider.autoDispose<RoleActionController, bool>(RoleActionController.new);

/// Yetki verme ve kaldırma. Durum, işlem sürerken true'dur; o sırada tablo kilitlenir.
class RoleActionController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Başarılıysa null döner.
  Future<Failure?> setPermission(RoleDefinition role, Permission permission, {required bool isGranted}) async {
    final session = ref.read(sessionProvider);
    state = true;
    final result = await ref.read(updateRolePermissionUseCaseProvider)(UpdateRolePermissionParams(
      role: role,
      permission: permission,
      isGranted: isGranted,
      actor: UserChangeActor(id: session.userId!, role: session.role),
    ));
    if (ref.mounted) state = false;
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}
