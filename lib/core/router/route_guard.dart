import '../constants/app_role.dart';
import '../constants/permission.dart';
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
/// [can]: rolün yetkileri (ROLE-R2); verilmezse yalnızca rol denetlenir.
GuardResult guard(Session session, String location, {bool Function(Permission permission)? can}) {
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
      if (!session.isLoggedIn) return GuardResult.stay;
      return GuardResult(location == AppRoutes.register ? _firstStepAfterRegister(session.role) : AppRoutes.home);
    case RoleAccess(:final roles):
      if (!session.isLoggedIn) return const GuardResult(AppRoutes.login);
      final permission = permissionFor(location);
      final isPermitted = permission == null || can == null || can(permission);
      if (roles.contains(session.role) && isPermitted) return GuardResult.stay;
      return const GuardResult(AppRoutes.home, denied: true);
  }
}

/// Kayıt biter bitmez oturum açılır ve kullanıcı hâlâ /register'dadır: ilk iş olarak
/// öğrenci CV'sine, şirket kendi profiline yönlenir (docs/05 §7 S03).
String _firstStepAfterRegister(AppRole role) => switch (role) {
      AppRole.student => AppRoutes.cvProfile,
      AppRole.company => AppRoutes.companyProfile,
      _ => AppRoutes.home,
    };
