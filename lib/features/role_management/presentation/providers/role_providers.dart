import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/permission.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/role_definition.dart';
import '../../domain/usecases/update_role_permission_use_case.dart';
import '../../domain/usecases/watch_permissions_use_case.dart';
import '../../domain/usecases/watch_role_permissions_use_case.dart';
import '../../domain/usecases/watch_roles_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final watchRolesUseCaseProvider = Provider<WatchRolesUseCase>((ref) => sl());
final watchRolePermissionsUseCaseProvider = Provider<WatchRolePermissionsUseCase>((ref) => sl());
final watchPermissionsUseCaseProvider = Provider<WatchPermissionsUseCase>((ref) => sl());
final updateRolePermissionUseCaseProvider = Provider<UpdateRolePermissionUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

/// S26'daki roller, canlı.
final rolesProvider = StreamProvider.autoDispose<List<RoleDefinition>>(
    (ref) => ref.watch(watchRolesUseCaseProvider)(),
    retry: _noRetry);

/// Yetki → açıklama. Okunamazsa tablo yine çalışır, yalnızca açıklama görünmez.
final permissionDescriptionsProvider = StreamProvider.autoDispose<Map<Permission, String>>(
    (ref) => ref
        .watch(watchPermissionsUseCaseProvider)()
        .map((items) => {for (final item in items) item.permission: item.description}),
    retry: _noRetry);
