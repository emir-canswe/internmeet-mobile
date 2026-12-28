import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/permission.dart';

/// `roles` koleksiyonundaki bir rol ve yetkileri – docs/04 §3.2.
class RoleDefinition extends Equatable {
  const RoleDefinition({required this.role, required this.name, required this.description, required this.permissions});

  final AppRole role;
  final String name;
  final String description;
  final Set<Permission> permissions;

  /// Kaldırılırsa kimse rol ve kullanıcı yönetemez, sistem kilitlenir; admin'de hep açık kalır (ROLE-R4).
  static const _adminLocked = {Permission.roleUpdate, Permission.userUpdate};

  static bool isLocked(AppRole role, Permission permission) =>
      role == AppRole.admin && _adminLocked.contains(permission);

  @override
  List<Object?> get props => [role, name, description, permissions];
}
