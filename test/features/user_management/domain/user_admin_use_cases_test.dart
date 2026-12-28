import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_change_actor.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_filter.dart';
import 'package:internmeet_mobile/features/user_management/domain/usecases/change_user_role_use_case.dart';
import 'package:internmeet_mobile/features/user_management/domain/usecases/set_user_active_use_case.dart';

import '../fake_user_management.dart';

void main() {
  const actor = UserChangeActor(id: 'a1', role: AppRole.admin);
  late FakeUserAdminRepository repository;
  setUp(() => repository = FakeUserAdminRepository([
        sampleUser('a1', AppRole.admin),
        sampleUser('s1', AppRole.student),
      ]));

  Future<Result<AppUser>> changeRole(String userId, AppRole role, {UserChangeActor by = actor}) =>
      ChangeUserRoleUseCase(repository)(ChangeUserRoleParams(userId: userId, newRole: role, actor: by));
  Future<Result<AppUser>> setActive(String userId, bool isActive, {UserChangeActor by = actor}) =>
      SetUserActiveUseCase(repository)(SetUserActiveParams(userId: userId, isActive: isActive, actor: by));
  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (failure) => failure);

  test('rol değişir, kullanıcının yeni hali döner (USR-R1)', () async {
    final result = await changeRole('s1', AppRole.careerCenter);
    expect(result.when(success: (user) => user.role, failure: (_) => null), AppRole.careerCenter);
    expect(repository.users.last.role, AppRole.careerCenter);
  });

  test('admin kendi rolünü ve hesap durumunu değiştiremez (T-USR-01, USR-R3)', () async {
    expect(failureOf(await changeRole('a1', AppRole.student)), isA<ValidationFailure>());
    expect(failureOf(await setActive('a1', false)), isA<ValidationFailure>());
    expect(repository.writes, 0);
  });

  group('Son admin (T-USR-02, USR-R5)', () {
    // İşlemi yapan admin bu arada pasifleştirilmiş olabilir; geriye tek aktif admin a1 kalmıştır.
    const other = UserChangeActor(id: 'a2', role: AppRole.admin);

    test('rolü değiştirilemez, pasifleştirilemez', () async {
      expect(failureOf(await changeRole('a1', AppRole.student, by: other)), isA<ValidationFailure>());
      expect(failureOf(await setActive('a1', false, by: other)), isA<ValidationFailure>());
      expect(repository.writes, 0);
    });

    test('ikinci aktif admin varsa değiştirilebilir; pasif admin sayılmaz', () async {
      repository.users.add(sampleUser('a2', AppRole.admin, isActive: false));
      expect(failureOf(await changeRole('a1', AppRole.student, by: other)), isA<ValidationFailure>());
      repository.users.last = sampleUser('a2', AppRole.admin);
      expect(failureOf(await changeRole('a1', AppRole.student, by: other)), isNull);
    });

    test('admin sayısı okunamazsa işlem yapılmaz', () async {
      repository.nextFailure = const NetworkFailure();
      expect(failureOf(await changeRole('a1', AppRole.student, by: other)), isA<NetworkFailure>());
      expect(repository.writes, 0);
    });
  });

  test('zaten istenen durumdaysa ikinci kayıt yazılmaz', () async {
    expect(failureOf(await changeRole('s1', AppRole.student)), isNull);
    expect(failureOf(await setActive('s1', true)), isNull);
    expect(repository.writes, 0);
  });

  test('misafir rolü atanamaz; pasif hesap yeniden açılabilir', () async {
    expect(failureOf(await changeRole('s1', AppRole.guest)), isA<ValidationFailure>());
    await setActive('s1', false);
    expect(repository.users.last.isActive, isFalse);
    await setActive('s1', true);
    expect(repository.users.last.isActive, isTrue);
  });

  test('arama metni kayıtlı e-postalar gibi küçük harfe çevrilir (USR-R6)', () {
    final filter = const UserFilter(role: AppRole.student).withEmailPrefix('  Ali@ ');
    expect(filter.emailPrefix, 'ali@');
    expect(filter.role, AppRole.student);
    expect(filter.withRole(null).role, isNull);
  });
}
