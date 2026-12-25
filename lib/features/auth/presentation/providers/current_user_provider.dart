import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/session/session.dart';
import '../../domain/entities/app_user.dart';
import 'auth_use_case_providers.dart';

/// Giriş yapmış kullanıcı; oturum yoksa null. Bütün modüller kullanıcıyı buradan okur.
final currentUserProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(watchCurrentUserUseCaseProvider)(),
);

/// Kullanıcıyı core'un anladığı [Session]'a çevirir. `main.dart` bunu [sessionProvider]'a bağlar;
/// oturum değişince router kendiliğinden yönlendirir.
Session sessionFromAuth(Ref ref) => switch (ref.watch(currentUserProvider)) {
      AsyncData(value: final user?) => Session(role: user.role, userId: user.uid),
      AsyncData() || AsyncError() => const Session.guest(),
      _ => const Session.loading(),
    };
