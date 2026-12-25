import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/usecases/sign_up_use_case.dart';
import 'auth_use_case_providers.dart';

final signUpControllerProvider =
    AsyncNotifierProvider.autoDispose<SignUpController, void>(SignUpController.new);

/// Kayıt formunun durumu: işlem sürerken loading.
class SignUpController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Başarılıysa null döner; yönlendirmeyi oturumu dinleyen router yapar.
  Future<Failure?> submit(SignUpParams params) async {
    state = const AsyncLoading();
    final result = await ref.read(signUpUseCaseProvider)(params);
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (f) => f);
  }
}
