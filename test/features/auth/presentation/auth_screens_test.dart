import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:internmeet_mobile/features/auth/domain/usecases/change_password_use_case.dart';
import 'package:internmeet_mobile/features/auth/domain/usecases/delete_account_use_case.dart';
import 'package:internmeet_mobile/features/auth/domain/usecases/send_password_reset_use_case.dart';
import 'package:internmeet_mobile/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:internmeet_mobile/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:internmeet_mobile/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:internmeet_mobile/features/auth/domain/usecases/watch_current_user_use_case.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/auth_use_case_providers.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';

/// Firebase'siz sahte repository: ekranlar gerçek router ve gerçek provider'larla çalışır.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository([this._user]);

  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _user;
  Failure? nextFailure;

  /// Giriş yapan hesabın veritabanındaki rolü.
  AppRole nextLogin = AppRole.student;
  final calls = <String>[];

  void _setUser(AppUser? user) => _changes.add(_user = user);

  @override
  Stream<AppUser?> watchCurrentUser() async* {
    yield _user;
    yield* _changes.stream;
  }

  Result<T>? _fail<T>() => nextFailure == null ? null : Error(nextFailure!);

  @override
  Future<Result<AppUser>> signIn({required String email, required String password}) async {
    calls.add('signIn $email $password');
    if (_fail<AppUser>() case final failure?) return failure;
    _setUser(user(nextLogin));
    return Success(_user!);
  }

  @override
  Future<Result<AppUser>> signUp(
      {required String fullName, required String email, required String password, required AppRole role}) async {
    calls.add('signUp $fullName $email ${role.code}');
    if (_fail<AppUser>() case final failure?) return failure;
    _setUser(user(role));
    return Success(_user!);
  }

  @override
  Future<Result<void>> signOut() async {
    _setUser(null);
    return const Success(null);
  }

  @override
  Future<Result<void>> sendPasswordReset(String email) async {
    calls.add('reset $email');
    return _fail<void>() ?? const Success(null);
  }

  @override
  Future<Result<void>> changePassword({required String current, required String newPassword}) async {
    calls.add('changePassword $current $newPassword');
    return _fail<void>() ?? const Success(null);
  }

  @override
  Future<Result<void>> deleteAccount({required String password}) async {
    calls.add('deleteAccount $password');
    if (_fail<void>() case final failure?) return failure;
    _setUser(null);
    await Future<void>.delayed(const Duration(milliseconds: 500)); // Auth hesabının silinmesi
    return const Success(null);
  }

  static AppUser user(AppRole role) =>
      AppUser(uid: 'u1', email: 'ali@test.com', fullName: 'Ali Veli', role: role, isActive: true);
}

void main() {
  late _FakeAuthRepository repository;
  late GoRouter router;

  Future<void> open(WidgetTester tester, String location, {AppRole? loggedInAs}) async {
    repository = _FakeAuthRepository(loggedInAs == null ? null : _FakeAuthRepository.user(loggedInAs));
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWith(sessionFromAuth),
      signInUseCaseProvider.overrideWithValue(SignInUseCase(repository)),
      signUpUseCaseProvider.overrideWithValue(SignUpUseCase(repository)),
      signOutUseCaseProvider.overrideWithValue(SignOutUseCase(repository)),
      sendPasswordResetUseCaseProvider.overrideWithValue(SendPasswordResetUseCase(repository)),
      changePasswordUseCaseProvider.overrideWithValue(ChangePasswordUseCase(repository)),
      deleteAccountUseCaseProvider.overrideWithValue(DeleteAccountUseCase(repository)),
      watchCurrentUserUseCaseProvider.overrideWithValue(WatchCurrentUserUseCase(repository)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    await tester.pumpAndSettle();
    router = container.read(appRouterProvider)..go(location);
    await tester.pumpAndSettle();
  }

  String path() => router.routerDelegate.currentConfiguration.uri.path;

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder button(String label) => find.widgetWithText(FilledButton, label);

  group('Şirket girişi (S02)', () {
    testWidgets('şirket hesabı giriş yapınca şirket ana sayfası açılır', (tester) async {
      await open(tester, AppRoutes.login);
      await tapVisible(tester, find.text('Şirket'));
      expect(find.text('Şirket girişi'), findsOneWidget);
      repository.nextLogin = AppRole.company;
      await tester.enterText(field('Şirket yetkilisinin e-postası'), 'ik@test.com');
      await tester.enterText(field('Şifre'), 'sifre123');
      await tapVisible(tester, button('Giriş Yap'));
      expect(path(), AppRoutes.home);
      expect(find.text('Şirketim'), findsOneWidget); // şirket menüsü
    });

    testWidgets('"Şirketini kaydet" kayıt ekranını şirket seçili açar', (tester) async {
      await open(tester, AppRoutes.login);
      await tapVisible(tester, find.text('Şirket'));
      await tapVisible(tester, find.text('Şirketini kaydet'));
      expect(path(), AppRoutes.register);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.business_outlined), findsNothing); // "Şirketim" kartı seçili simgeye döndü
    });
  });

  group('Yönlendirme', () {
    testWidgets('misafir /home\'a gidince girişe yönlenir (T-AUTH-06)', (tester) async {
      await open(tester, AppRoutes.home);
      expect(path(), AppRoutes.login);
      expect(find.text('Tekrar hoş geldin'), findsOneWidget);
    });

    testWidgets('öğrenci /admin/users\'a gidince ana sayfaya döner, uyarı görür (T-AUTH-07)', (tester) async {
      await open(tester, AppRoutes.adminUsers, loggedInAs: AppRole.student);
      expect(path(), AppRoutes.home);
      expect(find.text('Bu sayfaya erişim yetkiniz yok.'), findsOneWidget);
    });
  });

  group('Giriş', () {
    testWidgets('boş form gönderilince alan hataları görünür (T-AUTH-08)', (tester) async {
      await open(tester, AppRoutes.login);
      await tapVisible(tester, button('Giriş Yap'));
      expect(find.text('Geçerli bir e-posta adresi girin.'), findsOneWidget);
      expect(find.text('Şifrenizi girin.'), findsOneWidget);
      expect(repository.calls, isEmpty);
    });

    testWidgets('doğru bilgilerle ana sayfa açılır', (tester) async {
      await open(tester, AppRoutes.login);
      await tester.enterText(field('E-posta'), 'ali@test.com');
      await tester.enterText(field('Şifre'), 'abcdefg1');
      await tapVisible(tester, button('Giriş Yap'));
      expect(repository.calls, ['signIn ali@test.com abcdefg1']);
      expect(path(), AppRoutes.home);
    });

    testWidgets('hata mesajı gösterilir, ekranda kalınır', (tester) async {
      await open(tester, AppRoutes.login);
      repository.nextFailure = const AuthFailure('E-posta veya şifre hatalı.');
      await tester.enterText(field('E-posta'), 'ali@test.com');
      await tester.enterText(field('Şifre'), 'yanlis');
      await tapVisible(tester, button('Giriş Yap'));
      expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
      expect(path(), AppRoutes.login);
    });
  });

  group('Kayıt', () {
    Future<void> fill(WidgetTester tester, {String repeat = 'abcdefg1'}) async {
      await tester.enterText(field('Ad soyad'), 'Ali Veli');
      await tester.enterText(field('E-posta'), 'ali@test.com');
      await tester.enterText(field('Şifre'), 'abcdefg1');
      await tester.enterText(field('Şifre tekrar'), repeat);
    }

    testWidgets('boş form: rol ve onay dahil bütün hatalar görünür', (tester) async {
      await open(tester, AppRoutes.register);
      await tapVisible(tester, button('Kayıt Ol'));
      for (final message in [
        'Hesap türünü seçin.',
        'Ad soyad 2-60 karakter olmalıdır.',
        'Geçerli bir e-posta adresi girin.',
        'Şifre en az 8 karakter, harf ve rakam içermelidir.',
        'Devam etmek için onay vermelisiniz.',
      ]) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
      expect(repository.calls, isEmpty);
    });

    testWidgets('şifreler farklıysa kayıt gönderilmez', (tester) async {
      await open(tester, AppRoutes.register);
      await fill(tester, repeat: 'abcdefg2');
      await tapVisible(tester, button('Kayıt Ol'));
      expect(find.text('Şifreler eşleşmiyor.'), findsOneWidget);
      expect(repository.calls, isEmpty);
    });

    for (final (card, role, target) in [
      ('Öğrenciyim', 'student', AppRoutes.cvProfile),
      ('Şirketim', 'company', AppRoutes.companyProfile),
    ]) {
      testWidgets('"$card" ile kayıt → $target', (tester) async {
        await open(tester, AppRoutes.register);
        await tapVisible(tester, find.text(card));
        await fill(tester);
        await tapVisible(tester, find.byType(Checkbox));
        await tapVisible(tester, button('Kayıt Ol'));
        expect(repository.calls, ['signUp Ali Veli ali@test.com $role']);
        expect(path(), target);
      });
    }
  });

  testWidgets('şifre sıfırlama: gönderince sonuç görünür, girişe dönülür', (tester) async {
    await open(tester, AppRoutes.login);
    await tapVisible(tester, find.text('Şifremi unuttum'));
    expect(path(), AppRoutes.forgotPassword);
    await tester.enterText(field('E-posta'), 'ali@test.com');
    await tapVisible(tester, button('Bağlantı Gönder'));
    expect(repository.calls, ['reset ali@test.com']);
    expect(find.text('Sıfırlama bağlantısı e-postanıza gönderildi'), findsOneWidget);
    await tapVisible(tester, button('Girişe Dön'));
    expect(path(), AppRoutes.login);
  });

  testWidgets('telefonun geri tuşu kayıttan girişe, girişten ilanlara döner', (tester) async {
    await open(tester, AppRoutes.register);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(path(), AppRoutes.login);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(path(), AppRoutes.postings);
  });

  testWidgets('ayarlardan çıkış yapınca giriş ekranı açılır (FR-AUTH-06)', (tester) async {
    await open(tester, AppRoutes.home, loggedInAs: AppRole.company);
    await tapVisible(tester, find.byTooltip('Ayarlar'));
    expect(find.text('Ali Veli'), findsOneWidget);
    expect(find.text('Şirket Yetkilisi'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Çıkış yap'));
    await tapVisible(tester, button('Çıkış yap'));
    expect(path(), AppRoutes.login);
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(path(), AppRoutes.login);
  });

  group('Ayarlar', () {
    testWidgets('tema seçilince uygulamanın teması değişir (FR-SET-01)', (tester) async {
      await open(tester, AppRoutes.settings, loggedInAs: AppRole.student);
      ThemeMode? mode() => tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
      expect(mode(), ThemeMode.light);
      await tapVisible(tester, find.text('Koyu'));
      expect(mode(), ThemeMode.dark);
      await tapVisible(tester, find.text('Sistem'));
      expect(mode(), ThemeMode.system);
    });

    testWidgets('şifre değiştirme: boş form, hatalı şifre, başarı (FR-SET-02)', (tester) async {
      await open(tester, AppRoutes.settings, loggedInAs: AppRole.student);
      await tapVisible(tester, find.text('Şifre değiştir'));
      await tapVisible(tester, button('Şifreyi Değiştir'));
      expect(find.text('Şifrenizi girin.'), findsOneWidget);
      expect(find.text('Şifre en az 8 karakter, harf ve rakam içermelidir.'), findsOneWidget);
      expect(repository.calls, isEmpty);

      await tester.enterText(field('Mevcut şifre'), 'eski1234');
      await tester.enterText(field('Yeni şifre'), 'yeni1234');
      await tester.enterText(field('Yeni şifre tekrar'), 'yeni1234');
      repository.nextFailure = const AuthFailure('Mevcut şifreniz hatalı.');
      await tapVisible(tester, button('Şifreyi Değiştir'));
      expect(find.text('Mevcut şifreniz hatalı.'), findsOneWidget);

      repository.nextFailure = null;
      await tapVisible(tester, button('Şifreyi Değiştir'));
      expect(repository.calls.last, 'changePassword eski1234 yeni1234');
      expect(find.text('Şifreniz değiştirildi.'), findsOneWidget);
      expect(button('Şifreyi Değiştir'), findsNothing);
    });

    testWidgets('hesap silme onaysız çalışmaz; silince girişe dönülür (T-AUTH-11, FR-SET-03)', (tester) async {
      await open(tester, AppRoutes.settings, loggedInAs: AppRole.company);
      await tapVisible(tester, find.text('Hesabı sil'));
      await tester.enterText(field('Mevcut şifre'), 'eski1234');
      await tapVisible(tester, button('Hesabımı Sil'));
      await tapVisible(tester, find.text('Vazgeç'));
      expect(repository.calls, isEmpty);

      await tapVisible(tester, button('Hesabımı Sil'));
      await tapVisible(tester, button('Hesabı sil'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(repository.calls, ['deleteAccount eski1234']);
      expect(path(), AppRoutes.login);
      expect(find.text('Hesabınız silindi.'), findsOneWidget);
      expect(find.text('Hesabı sil'), findsNothing);
    });

    testWidgets('admin ve kariyer merkezi hesabını buradan silemez', (tester) async {
      for (final role in [AppRole.admin, AppRole.careerCenter]) {
        await open(tester, AppRoutes.settings, loggedInAs: role);
        expect(find.text('Şifre değiştir'), findsOneWidget);
        expect(find.text('Hesabı sil'), findsNothing, reason: role.code);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  // NFR-04: dar telefon + büyük yazı ve tablet. Taşma olursa Flutter testi kendiliğinden başarısız olur.
  for (final (name, size, scale) in [
    ('360 dp telefon, büyük yazı', const Size(360, 640), 1.5),
    ('tablet', const Size(1024, 768), 1.0),
  ]) {
    testWidgets('ekranlar taşmıyor: $name', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, AppRoutes.login);
      for (final route in [AppRoutes.register, AppRoutes.forgotPassword, AppRoutes.login]) {
        rootScaffoldMessengerKey.currentState!.clearSnackBars(); // önceki ekranın mesajı butonu örtmesin
        router.go(route);
        await tester.pumpAndSettle();
        await tapVisible(tester, find.byType(FilledButton)); // hata mesajlarıyla birlikte
        expect(tester.takeException(), isNull, reason: route);
      }

      await open(tester, AppRoutes.settings, loggedInAs: AppRole.student);
      for (final (tile, submit) in [('Şifre değiştir', 'Şifreyi Değiştir'), ('Hesabı sil', 'Hesabımı Sil')]) {
        await tapVisible(tester, find.text(tile));
        await tapVisible(tester, button(submit));
        expect(tester.takeException(), isNull, reason: tile);
        await tapVisible(tester, find.byTooltip('Kapat'));
      }
    });
  }
}
