import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/user_change_actor.dart';
import '../../domain/usecases/change_user_role_use_case.dart';
import '../../domain/usecases/set_user_active_use_case.dart';
import 'user_list_controller.dart';
import 'user_management_providers.dart';

final userActionControllerProvider =
    AsyncNotifierProvider.autoDispose<UserActionController, void>(UserActionController.new);

/// Rol değiştirme ve pasifleştirme; işlem sürerken loading. Metotlar başarılıysa null döner.
class UserActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> changeRole(AppUser user, AppRole newRole) =>
      _run(() => ref.read(changeUserRoleUseCaseProvider)(
          ChangeUserRoleParams(userId: user.uid, newRole: newRole, actor: _actor)));

  Future<Failure?> setActive(AppUser user, {required bool isActive}) =>
      _run(() => ref.read(setUserActiveUseCaseProvider)(
          SetUserActiveParams(userId: user.uid, isActive: isActive, actor: _actor)));

  UserChangeActor get _actor {
    final session = ref.read(sessionProvider);
    return UserChangeActor(id: session.userId!, role: session.role);
  }

  Future<Failure?> _run(Future<Result<AppUser>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (!ref.mounted) return null;
    state = const AsyncData(null);
    return result.when(
      success: (user) {
        ref.read(userListControllerProvider.notifier).replace(user);
        return null;
      },
      failure: (failure) => failure,
    );
  }
}
