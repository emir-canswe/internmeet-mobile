import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/permission.dart';
import '../services/permission_service.dart';

/// Kullanıcının yetkisi yoksa [child]'ı göstermez – docs/06 §5.
/// Yalnızca kullanıcı deneyimi içindir; güvenlik Firestore Security Rules ile sağlanır.
class RoleGate extends ConsumerWidget {
  const RoleGate({
    super.key,
    required this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  final Permission permission;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(permissionServiceProvider).can(permission);
    return allowed ? child : fallback;
  }
}
