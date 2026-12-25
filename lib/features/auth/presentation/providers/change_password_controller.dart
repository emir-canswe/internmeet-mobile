import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/usecases/change_password_use_case.dart';
import 'auth_use_case_providers.dart';

final changePasswordControllerProvider =
    AsyncNotifierProvider.autoDispose<ChangePasswordController, void>(ChangePasswordController.new);

/// Şifre değiştirme formunun durumu: işlem sürerken loading.
class ChangePasswordController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Başarılıysa null döner.
  Future<Failure?> submit({required String current, required String newPassword}) async {
    state = const AsyncLoading();
    final result = await ref.read(changePasswordUseCaseProvider)(
        ChangePasswordParams(current: current, newPassword: newPassword));
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (f) => f);
  }
}
