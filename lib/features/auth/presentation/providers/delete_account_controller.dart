import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import 'auth_use_case_providers.dart';

final deleteAccountControllerProvider =
    AsyncNotifierProvider.autoDispose<DeleteAccountController, void>(DeleteAccountController.new);

/// Hesap silme formunun durumu: işlem sürerken loading.
class DeleteAccountController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Başarılıysa null döner. İşlem sırasında oturum kapandığı için ekran kapanmış olabilir.
  Future<Failure?> submit(String password) async {
    state = const AsyncLoading();
    final result = await ref.read(deleteAccountUseCaseProvider)(password);
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (f) => f);
  }
}
