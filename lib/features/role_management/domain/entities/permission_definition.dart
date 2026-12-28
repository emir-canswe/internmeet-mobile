import 'package:equatable/equatable.dart';

import '../../../../core/constants/permission.dart';

/// `permissions` koleksiyonundaki bir yetkinin açıklaması – docs/04 §3.3.
class PermissionDefinition extends Equatable {
  const PermissionDefinition({required this.permission, required this.description});

  final Permission permission;
  final String description;

  @override
  List<Object?> get props => [permission, description];
}
