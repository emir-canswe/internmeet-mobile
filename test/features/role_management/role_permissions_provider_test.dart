import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/constants/permission.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/services/permission_service.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/features/role_management/domain/usecases/watch_role_permissions_use_case.dart';
import 'package:internmeet_mobile/features/role_management/presentation/providers/role_permissions_provider.dart';
import 'package:internmeet_mobile/features/role_management/presentation/providers/role_providers.dart';

import 'fake_role_repository.dart';

void main() {
  Future<PermissionService> serviceFor(FakeRoleRepository repository, Session session) async {
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(session),
      permissionServiceProvider.overrideWith(permissionServiceFromRoles),
      watchRolePermissionsUseCaseProvider.overrideWithValue(WatchRolePermissionsUseCase(repository)),
    ]);
    addTearDown(container.dispose);
    container.listen(permissionServiceProvider, (_, _) {});
    await pumpEventQueue();
    return container.read(permissionServiceProvider);
  }

  const student = Session(role: AppRole.student, userId: 's1');

  test('yetkiler roles koleksiyonundan gelir (ROLE-R1, ROLE-R2)', () async {
    final repository = FakeRoleRepository();
    repository.roles[AppRole.student] = sampleRole(AppRole.student, permissions: {Permission.savedCreate});
    final service = await serviceFor(repository, student);
    expect(service.can(Permission.savedCreate), isTrue);
    expect(service.can(Permission.applicationCreate), isFalse);
  });

  test('roles okunamazsa kod içi varsayılan yetkiler kullanılır (T-ROLE-04, ROLE-R3)', () async {
    final service = await serviceFor(FakeRoleRepository()..readFailure = const NetworkFailure(), student);
    expect(service.can(Permission.applicationCreate), isTrue);
    expect(service.can(Permission.postingCreate), isFalse);
  });

  test('rol tanımı henüz yüklenmemişse de varsayılanlar kullanılır', () async {
    final service = await serviceFor(FakeRoleRepository(const []), student);
    expect(service.can(Permission.applicationCreate), isTrue);
  });

  test('misafir için veritabanı okunmaz', () async {
    final service = await serviceFor(FakeRoleRepository()..readFailure = const PermissionFailure(), const Session.guest());
    expect(service.can(Permission.postingRead), isTrue);
    expect(service.can(Permission.savedCreate), isFalse);
  });
}
