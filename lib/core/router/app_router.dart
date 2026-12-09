import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../session/session.dart';
import 'app_routes.dart';
import 'placeholder_screen.dart';
import 'route_guard.dart';

/// Yetkisiz erişim mesajını router dışından göstermek için.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Uygulama router'ı. Oturum değişince ([sessionProvider]) redirect yeniden çalışır.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final result = guard(ref.read(sessionProvider), state.matchedLocation);
      if (result.denied) _showDeniedMessage();
      return result.redirectTo;
    },
    errorBuilder: (context, state) => const PlaceholderScreen(title: 'Sayfa bulunamadı', showNavigation: false),
    routes: [
      for (final entry in _screens.entries)
        GoRoute(
          path: entry.key,
          builder: (context, state) => PlaceholderScreen(
            title: entry.value.title,
            showNavigation: entry.value.showNavigation,
          ),
        ),
    ],
  );
});

void _showDeniedMessage() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    rootScaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Bu sayfaya erişim yetkiniz yok.')));
  });
}

class _ScreenInfo {
  const _ScreenInfo(this.title, {this.showNavigation = true});
  final String title;
  final bool showNavigation;
}

/// Ekran listesi – docs/05 §6. Modüller yazıldıkça PlaceholderScreen yerine gerçek ekranlar gelecek.
const _screens = <String, _ScreenInfo>{
  AppRoutes.splash: _ScreenInfo('InternMeet', showNavigation: false), // S01
  AppRoutes.login: _ScreenInfo('Giriş', showNavigation: false), // S02
  AppRoutes.register: _ScreenInfo('Kayıt', showNavigation: false), // S03
  AppRoutes.forgotPassword: _ScreenInfo('Şifremi Unuttum', showNavigation: false), // S04
  AppRoutes.home: _ScreenInfo('Ana Sayfa'), // S05
  AppRoutes.postings: _ScreenInfo('İlanlar'), // S06
  AppRoutes.postingDetail: _ScreenInfo('İlan Detayı', showNavigation: false), // S07
  AppRoutes.companyPublic: _ScreenInfo('Şirket', showNavigation: false), // S08
  AppRoutes.cvProfile: _ScreenInfo('CV Profili'), // S09
  AppRoutes.cvSection: _ScreenInfo('CV Bölümü', showNavigation: false), // S10
  AppRoutes.myApplications: _ScreenInfo('Başvurularım'), // S11
  AppRoutes.applicationDetail: _ScreenInfo('Başvuru Detayı', showNavigation: false), // S12
  AppRoutes.savedPostings: _ScreenInfo('Kayıtlı İlanlar'), // S13
  AppRoutes.myInterviews: _ScreenInfo('Mülakatlarım'), // S14
  AppRoutes.companyProfile: _ScreenInfo('Şirket Profili'), // S15
  AppRoutes.companyPostings: _ScreenInfo('İlanlarım'), // S16
  AppRoutes.postingNew: _ScreenInfo('Yeni İlan', showNavigation: false), // S17
  AppRoutes.postingEdit: _ScreenInfo('İlanı Düzenle', showNavigation: false), // S17
  AppRoutes.companyApplications: _ScreenInfo('Gelen Başvurular'), // S18
  AppRoutes.applicantDetail: _ScreenInfo('Aday Detayı', showNavigation: false), // S19
  AppRoutes.interviewNew: _ScreenInfo('Mülakat Planla', showNavigation: false), // S20
  AppRoutes.interviewEdit: _ScreenInfo('Mülakatı Düzenle', showNavigation: false), // S20
  AppRoutes.companyApprovals: _ScreenInfo('Şirket Onayları'), // S21
  AppRoutes.reports: _ScreenInfo('Raporlar'), // S22
  AppRoutes.notifications: _ScreenInfo('Bildirimler'), // S23
  AppRoutes.settings: _ScreenInfo('Ayarlar', showNavigation: false), // S24
  AppRoutes.adminUsers: _ScreenInfo('Kullanıcı Yönetimi'), // S25
  AppRoutes.adminRoles: _ScreenInfo('Rol ve Yetkiler'), // S26
  AppRoutes.adminLookups: _ScreenInfo('Sabit Veriler'), // S27
  AppRoutes.adminAuditLogs: _ScreenInfo('İşlem Kayıtları'), // S28
};
