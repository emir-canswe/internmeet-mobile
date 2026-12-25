import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/usecases/sign_in_use_case.dart';
import 'auth_use_case_providers.dart';

final signInControllerProvider =
    AsyncNotifierProvider.autoDispose<SignInController, void>(SignInController.new);

/// Giriş formunun durumu: işlem sürerken loading.
class SignInController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Başarılıysa null döner; yönlendirmeyi oturumu dinleyen router yapar.
  Future<Failure?> submit({required String email, required String password}) async {
    state = const AsyncLoading();
    final result = await ref.read(signInUseCaseProvider)(SignInParams(email: email, password: password));
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (f) => f);
  }
}
