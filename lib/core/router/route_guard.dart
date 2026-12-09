import '../session/session.dart';
import 'app_routes.dart';

/// Yönlendirme kararının sonucu.
class GuardResult {
  const GuardResult(this.redirectTo, {this.denied = false});

  /// null ise kullanıcı istediği sayfada kalır.
  final String? redirectTo;

  /// true ise kullanıcı yetkisiz bir sayfaya gitmeye çalıştı (mesaj gösterilir).
  final bool denied;

  static const stay = GuardResult(null);
}

/// go_router redirect mantığı – docs/06 §4. Saf fonksiyon: Flutter'a bağımlı değil, birim test edilebilir.
GuardResult guard(Session session, String location) {
  // Oturum kontrol edilirken Splash'te bekle.
  if (session.isLoading) {
    return location == AppRoutes.splash ? GuardResult.stay : const GuardResult(AppRoutes.splash);
  }

  // Splash: giriş yapmışsa ana sayfa, değilse misafir ilan listesi (docs/05 §7 S01).
  if (location == AppRoutes.splash) {
    return GuardResult(session.isLoggedIn ? AppRoutes.home : AppRoutes.postings);
  }

  final access = accessFor(location);
  switch (access) {
    case null:
    case PublicAccess():
      return GuardResult.stay;
    case GuestOnlyAccess():
      return session.isLoggedIn ? const GuardResult(AppRoutes.home) : GuardResult.stay;
    case RoleAccess(:final roles):
      if (!session.isLoggedIn) return const GuardResult(AppRoutes.login);
      if (roles.contains(session.role)) return GuardResult.stay;
      return const GuardResult(AppRoutes.home, denied: true);
  }
}
