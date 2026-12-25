import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/router/route_guard.dart';
import 'package:internmeet_mobile/core/session/session.dart';

/// docs/06 §4 route erişim matrisi. `guard` saf fonksiyon olduğu için ekran açmadan test edilir.
void main() {
  const guest = Session.guest();
  const loading = Session.loading();
  Session loggedIn(AppRole role) => Session(role: role, userId: 'u1');

  group('Açılış (splash)', () {
    test('oturum kontrol edilirken splash dışındaki her yer splash\'e döner', () {
      expect(guard(loading, AppRoutes.home).redirectTo, AppRoutes.splash);
      expect(guard(loading, AppRoutes.splash).redirectTo, isNull);
    });

    test('misafir splash\'ten ilan listesine gider (S01 → S06)', () {
      expect(guard(guest, AppRoutes.splash).redirectTo, AppRoutes.postings);
    });

    test('giriş yapmış kullanıcı splash\'ten ana sayfaya gider', () {
      expect(guard(loggedIn(AppRole.student), AppRoutes.splash).redirectTo, AppRoutes.home);
    });
  });

  group('Misafir', () {
    test('ilan ve şirket sayfalarını görebilir', () {
      expect(guard(guest, AppRoutes.postings).redirectTo, isNull);
      expect(guard(guest, '/postings/abc').redirectTo, isNull);
      expect(guard(guest, '/companies/xyz').redirectTo, isNull);
    });

    test('giriş gerektiren sayfaya gidince login\'e yönlenir (T-AUTH-06)', () {
      expect(guard(guest, AppRoutes.home).redirectTo, AppRoutes.login);
      expect(guard(guest, AppRoutes.myApplications).redirectTo, AppRoutes.login);
    });
  });

  test('giriş yapmış kullanıcı login ve şifre sıfırlama sayfasında kalamaz', () {
    expect(guard(loggedIn(AppRole.company), AppRoutes.login).redirectTo, AppRoutes.home);
    expect(guard(loggedIn(AppRole.student), AppRoutes.forgotPassword).redirectTo, AppRoutes.home);
  });

  test('kayıt biter bitmez öğrenci CV\'sine, şirket profiline gider (S03)', () {
    expect(guard(loggedIn(AppRole.student), AppRoutes.register).redirectTo, AppRoutes.cvProfile);
    expect(guard(loggedIn(AppRole.company), AppRoutes.register).redirectTo, AppRoutes.companyProfile);
    expect(guard(loggedIn(AppRole.admin), AppRoutes.register).redirectTo, AppRoutes.home);
  });

  group('Rol bazlı erişim', () {
    test('öğrenci admin sayfasına gidince ana sayfaya atılır ve uyarı gösterilir (T-AUTH-07)', () {
      final r = guard(loggedIn(AppRole.student), AppRoutes.adminUsers);
      expect(r.redirectTo, AppRoutes.home);
      expect(r.denied, isTrue);
    });

    test('öğrenci şirket paneline giremez', () {
      expect(guard(loggedIn(AppRole.student), AppRoutes.companyPostings).denied, isTrue);
    });

    test('şirket öğrenci CV sayfasına giremez', () {
      expect(guard(loggedIn(AppRole.company), AppRoutes.cvProfile).denied, isTrue);
    });

    test('kariyer merkezi şirket onay sayfasına girer, admin sayfasına giremez', () {
      expect(guard(loggedIn(AppRole.careerCenter), AppRoutes.companyApprovals).redirectTo, isNull);
      expect(guard(loggedIn(AppRole.careerCenter), AppRoutes.adminRoles).denied, isTrue);
    });

    test('admin şirket onay ve audit log sayfalarına girer', () {
      expect(guard(loggedIn(AppRole.admin), AppRoutes.companyApprovals).redirectTo, isNull);
      expect(guard(loggedIn(AppRole.admin), AppRoutes.adminAuditLogs).redirectTo, isNull);
    });

    test('her giriş yapmış rol bildirim ve ayarlar sayfasına girer', () {
      for (final role in [AppRole.admin, AppRole.careerCenter, AppRole.company, AppRole.student]) {
        expect(guard(loggedIn(role), AppRoutes.notifications).redirectTo, isNull, reason: role.code);
        expect(guard(loggedIn(role), AppRoutes.settings).redirectTo, isNull, reason: role.code);
      }
    });
  });

  test('rolü olup userId\'si olmayan oturum misafir sayılır', () {
    const broken = Session(role: AppRole.admin);
    expect(guard(broken, AppRoutes.adminUsers).redirectTo, AppRoutes.login);
  });
}
