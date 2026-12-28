import '../../../../core/constants/permission.dart';
import '../../domain/entities/permission_definition.dart';

/// Uygulamanın tanımadığı yetkide null döner.
PermissionDefinition? permissionFromFirestore(String id, Map<String, dynamic> data) {
  final permission = Permission.fromId(id);
  if (permission == null) return null;
  return PermissionDefinition(permission: permission, description: data['description'] as String? ?? '');
}
