import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/audit_action.dart';
import 'package:internmeet_mobile/features/user_management/domain/usecases/change_user_role_use_case.dart';
import 'package:internmeet_mobile/features/user_management/domain/usecases/get_user_by_id_use_case.dart';
import 'package:internmeet_mobile/features/user_management/domain/usecases/search_users_use_case.dart';
import 'package:internmeet_mobile/features/user_management/domain/usecases/set_user_active_use_case.dart';
import 'package:internmeet_mobile/features/user_management/domain/usecases/watch_audit_logs_use_case.dart';
import 'package:internmeet_mobile/features/user_management/presentation/providers/user_management_providers.dart';
import 'package:internmeet_mobile/features/user_management/presentation/screens/user_management_screen.dart';

import '../fake_user_management.dart';

void main() {
  late FakeUserAdminRepository repository;
  late FakeAuditLogRepository auditLogs;
  setUp(() {
    repository = FakeUserAdminRepository([
      sampleUser('a1', AppRole.admin, name: 'Ali Veli'),
      sampleUser('ece', AppRole.student, name: 'Ece Su'),
      sampleUser('can', AppRole.company, name: 'Can Ak'),
    ]);
    auditLogs = FakeAuditLogRepository();
  });

  Future<void> open(
    WidgetTester tester,
    String location, {
    AppRole role = AppRole.admin,
    Size size = const Size(400, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(Session(role: role, userId: 'a1')),
      currentUserProvider.overrideWith((ref) => Stream.value(sampleUser('a1', role, name: 'Ali Veli'))),
      searchUsersUseCaseProvider.overrideWithValue(SearchUsersUseCase(repository)),
      getUserByIdUseCaseProvider.overrideWithValue(GetUserByIdUseCase(repository)),
      changeUserRoleUseCaseProvider.overrideWithValue(ChangeUserRoleUseCase(repository)),
      setUserActiveUseCaseProvider.overrideWithValue(SetUserActiveUseCase(repository)),
      watchAuditLogsUseCaseProvider.overrideWithValue(WatchAuditLogsUseCase(auditLogs)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    container.read(appRouterProvider).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
  Finder inDialog(String label) => find.descendant(of: find.byType(AlertDialog), matching: find.text(label));

  Future<void> pickRole(WidgetTester tester, String role) async {
    await tap(tester, find.byType(DropdownButtonFormField<AppRole>));
    await tester.tap(find.text(role).last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Rolü değiştir'));
  }

  group('S25 Kullanıcı Yönetimi', () {
    testWidgets('e-posta araması ve rol filtresi (FR-ADM-01, USR-R6)', (tester) async {
      await open(tester, AppRoutes.adminUsers);
      expect(find.text('Ece Su'), findsOneWidget);
      expect(find.text('Can Ak'), findsOneWidget);

      await tap(tester, chip('Öğrenci'));
      expect(find.text('Ece Su'), findsOneWidget);
      expect(find.text('Can Ak'), findsNothing);

      await tester.enterText(find.byType(TextField), 'CAN');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Kullanıcı bulunamadı.'), findsOneWidget); // can, öğrenci değil
      await tap(tester, find.text('Filtreleri temizle'));
      expect(find.text('Can Ak'), findsOneWidget);
    });

    testWidgets('rol onayla değişir, kart yerinde güncellenir (FR-ADM-02)', (tester) async {
      await open(tester, AppRoutes.adminUsers);
      await tap(tester, find.text('Ece Su'));
      await pickRole(tester, 'Kariyer Merkezi');
      expect(find.textContaining('şirket bağlantısı'), findsNothing);
      await tester.tap(inDialog('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repository.writes, 0);

      await tap(tester, find.text('Rolü değiştir'));
      await tester.tap(inDialog('Değiştir'));
      await tester.pumpAndSettle();
      expect(repository.users[1].role, AppRole.careerCenter);
      expect(find.text('Rol değiştirildi.'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Kariyer Merkezi'), findsNWidgets(2)); // filtre + kart
    });

    testWidgets('şirket yetkilisinin rolü değişirken uyarılır (USR-R4)', (tester) async {
      await open(tester, AppRoutes.adminUsers);
      await tap(tester, find.text('Can Ak'));
      await pickRole(tester, 'Öğrenci');
      expect(find.textContaining('şirket bağlantısı korunur ancak şirket işlemleri yapamaz'), findsOneWidget);
    });

    testWidgets('hesap pasifleştirilir; hata olursa sayfa açık kalır (FR-ADM-03)', (tester) async {
      await open(tester, AppRoutes.adminUsers);
      await tap(tester, find.text('Ece Su'));
      repository.nextFailure = const NetworkFailure();
      await tap(tester, find.text('Pasifleştir'));
      await tester.tap(inDialog('Pasifleştir'));
      await tester.pumpAndSettle();
      expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
      expect(repository.users[1].isActive, isTrue);

      repository.nextFailure = null;
      await tap(tester, find.text('Pasifleştir'));
      await tester.tap(inDialog('Pasifleştir'));
      await tester.pumpAndSettle();
      expect(repository.users[1].isActive, isFalse);
      expect(find.text('Pasif'), findsOneWidget);
    });

    testWidgets('admin kendi hesabında değişiklik butonlarını görmez (USR-R3)', (tester) async {
      await open(tester, AppRoutes.adminUsers);
      await tap(tester, find.text('Ali Veli'));
      expect(find.textContaining('Bu sizin hesabınız.'), findsOneWidget);
      expect(find.text('Rolü değiştir'), findsNothing);
      expect(find.text('Pasifleştir'), findsNothing);
    });

    testWidgets('kaydırınca sonraki sayfa gelir', (tester) async {
      repository.users.addAll([for (var i = 0; i < 25; i++) sampleUser('ek$i', AppRole.student)]);
      await open(tester, AppRoutes.adminUsers);
      await tester.scrollUntilVisible(find.text('Kullanıcı ek24'), 300,
          scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)));
      expect(find.text('Kullanıcı ek24'), findsOneWidget);
    });

    testWidgets('öğrenci /admin/users\'a erişemez (T-USR-05)', (tester) async {
      await open(tester, AppRoutes.adminUsers, role: AppRole.student);
      expect(find.byType(UserManagementScreen), findsNothing);
      expect(find.text('Bu sayfaya erişim yetkiniz yok.'), findsOneWidget);
    });
  });

  group('S28 İşlem Kayıtları', () {
    testWidgets('kayıt yokken boş görünüm', (tester) async {
      await open(tester, AppRoutes.adminAuditLogs);
      expect(find.text('Kayıt bulunmuyor.'), findsOneWidget);
    });

    testWidgets('işlem, hedef, yapan ve tarih görünür; türe göre filtrelenir (FR-ADM-07)', (tester) async {
      auditLogs.logs.addAll([
        sampleLog(AuditAction.userRoleChanged,
            details: {'userName': 'Ece Su', 'oldRole': 'student', 'newRole': 'career_center'}),
        sampleLog(AuditAction.companyRejected, id: 'l2',
            details: {'companyName': 'Mavi Banka', 'reason': 'Vergi numarası hatalı.'}),
      ]);
      await open(tester, AppRoutes.adminAuditLogs);
      expect(find.text('Ece Su'), findsOneWidget);
      expect(find.text('Öğrenci → Kariyer Merkezi'), findsOneWidget);
      expect(find.textContaining('Yapan: Ali Veli · Admin\n28.12.2026 14:30'), findsNWidgets(2));

      await tap(tester, chip('Şirket reddedildi'));
      expect(find.text('Mavi Banka'), findsOneWidget);
      expect(find.text('Vergi numarası hatalı.'), findsOneWidget);
      expect(find.text('Ece Su'), findsNothing);
    });

    testWidgets('20\'den fazla kayıt "Daha fazla göster" ile uzar (NFR-05)', (tester) async {
      auditLogs.logs.addAll([
        for (var i = 0; i < 22; i++)
          sampleLog(AuditAction.userActivated, id: 'l$i', details: {'userName': 'Kişi $i'}),
      ]);
      await open(tester, AppRoutes.adminAuditLogs, size: const Size(400, 6000));
      expect(find.text('Kişi 21'), findsNothing);
      await tap(tester, find.text('Daha fazla göster'));
      expect(find.text('Kişi 21'), findsOneWidget);
      expect(find.text('Daha fazla göster'), findsNothing);
    });
  });
}
