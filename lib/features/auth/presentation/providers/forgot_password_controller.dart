import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import 'auth_use_case_providers.dart';

final forgotPasswordControllerProvider =
    AsyncNotifierProvider.autoDispose<ForgotPasswordController, void>(ForgotPasswordController.new);

/// Şifre sıfırlama formunun durumu: işlem sürerken loading.
class ForgotPasswordController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> submit(String email) async {
    state = const AsyncLoading();
    final result = await ref.read(sendPasswordResetUseCaseProvider)(email);
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (f) => f);
  }
}
