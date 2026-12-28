import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/constants/permission.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/services/permission_service.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/role_management/domain/usecases/update_role_permission_use_case.dart';
import 'package:internmeet_mobile/features/role_management/domain/usecases/watch_permissions_use_case.dart';
import 'package:internmeet_mobile/features/role_management/domain/usecases/watch_role_permissions_use_case.dart';
import 'package:internmeet_mobile/features/role_management/domain/usecases/watch_roles_use_case.dart';
import 'package:internmeet_mobile/features/role_management/presentation/providers/role_permissions_provider.dart';
import 'package:internmeet_mobile/features/role_management/presentation/providers/role_providers.dart';

import 'fake_role_repository.dart';

void main() {
  late FakeRoleRepository repository;
  setUp(() => repository = FakeRoleRepository());

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 1100)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(const Session(role: AppRole.admin, userId: 'a1')),
      currentUserProvider.overrideWith((ref) => Stream.value(const AppUser(
          uid: 'a1', email: 'a@test.com', fullName: 'Ali Veli', role: AppRole.admin, isActive: true))),
      permissionServiceProvider.overrideWith(permissionServiceFromRoles),
      watchRolesUseCaseProvider.overrideWithValue(WatchRolesUseCase(repository)),
      watchRolePermissionsUseCaseProvider.overrideWithValue(WatchRolePermissionsUseCase(repository)),
      watchPermissionsUseCaseProvider.overrideWithValue(WatchPermissionsUseCase(repository)),
      updateRolePermissionUseCaseProvider.overrideWithValue(UpdateRolePermissionUseCase(repository)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    container.read(appRouterProvider).go(AppRoutes.adminRoles);
    await tester.pumpAndSettle();
  }

  Finder box(String label) => find.byWidgetPredicate((widget) => widget is Checkbox && widget.semanticLabel == label);
  Checkbox checkbox(WidgetTester tester, String label) => tester.widget(box(label));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('öğrencinin kaydetme yetkisi kaldırılır ve geri verilir (FR-ADM-04)', (tester) async {
    await open(tester);
    expect(checkbox(tester, 'Kayıtlı ilan: Ekle').value, isTrue);
    expect(checkbox(tester, 'İlan: Ekle').value, isFalse);

    await tap(tester, box('Kayıtlı ilan: Ekle'));
    expect(repository.roles[AppRole.student]!.permissions, isNot(contains(Permission.savedCreate)));
    expect(checkbox(tester, 'Kayıtlı ilan: Ekle').value, isFalse);
    expect(find.text('Yetki kaldırıldı.'), findsOneWidget);

    await tap(tester, box('Kayıtlı ilan: Ekle'));
    expect(checkbox(tester, 'Kayıtlı ilan: Ekle').value, isTrue);
  });

  testWidgets('admin rolünde kilitli yetkilere dokunulamaz (ROLE-R4)', (tester) async {
    await open(tester);
    await tap(tester, find.descendant(of: find.byType(TabBar), matching: find.text('Admin')));
    expect(checkbox(tester, 'Rol: Düzenle').onChanged, isNull);
    expect(checkbox(tester, 'Kullanıcı: Düzenle').onChanged, isNull);
    expect(checkbox(tester, 'Rapor: Gör').onChanged, isNotNull);
  });

  testWidgets('admin kendi rolünden bir yetkiyi kaldırınca sekme kaybolur (ROLE-R2)', (tester) async {
    await open(tester);
    Finder reports() => find.descendant(of: find.byType(NavigationBar), matching: find.text('Raporlar'));
    expect(reports(), findsOneWidget);
    await tap(tester, find.descendant(of: find.byType(TabBar), matching: find.text('Admin')));
    await tap(tester, box('Rapor: Gör'));
    expect(reports(), findsNothing);
  });

  testWidgets('kayıt hatası gösterilir, kutu eski halinde kalır', (tester) async {
    repository.writeFailure = const NetworkFailure();
    await open(tester);
    await tap(tester, box('Kayıtlı ilan: Ekle'));
    expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
    expect(checkbox(tester, 'Kayıtlı ilan: Ekle').value, isTrue);
  });

  testWidgets('rol tanımları yüklenmemişse açıklama görünür', (tester) async {
    repository.roles.clear();
    await open(tester);
    expect(find.text('Bu rolün tanımı henüz yüklenmemiş.'), findsOneWidget);
  });

  testWidgets('küçük ekranda taşma olmaz (NFR-04)', (tester) async {
    await open(tester, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    expect(box('CV: Ekle'), findsOneWidget);
  });
}
