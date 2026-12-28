import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/permission.dart';
import '../../domain/entities/role_definition.dart';

/// Tanınmayan rolde null döner. Tanınmayan yetki kodları atlanır; uygulama yalnızca bildiği yetkiyi denetler.
RoleDefinition? roleFromFirestore(String id, Map<String, dynamic> data) {
  final role = AppRole.fromCode(id);
  if (role == AppRole.guest) return null;
  return RoleDefinition(
    role: role,
    name: data['name'] as String? ?? role.displayName,
    description: data['description'] as String? ?? '',
    permissions: {
      for (final code in data['permissionIds'] as List? ?? const []) ?Permission.fromId('$code'),
    },
  );
}
