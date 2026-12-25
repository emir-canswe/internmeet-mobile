import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_role.dart';

/// Router, RoleGate ve PermissionService'in ihtiyaç duyduğu minimum oturum bilgisi.
/// core katmanı auth feature'ına bağımlı olmasın diye ayrı tutulur (Dependency Inversion):
/// auth modülü yazıldığında [sessionProvider]'ı kendi kullanıcı stream'ine bağlar.
class Session extends Equatable {
  const Session({required this.role, this.userId, this.isLoading = false});

  const Session.guest() : this(role: AppRole.guest);

  const Session.loading() : this(role: AppRole.guest, isLoading: true);

  final AppRole role;
  final String? userId;

  /// Uygulama açılışında oturum henüz kontrol edilirken true (Splash bekler).
  final bool isLoading;

  bool get isLoggedIn => role != AppRole.guest && userId != null;

  @override
  List<Object?> get props => [role, userId, isLoading];
}

/// Varsayılan: misafir. Uygulama açılırken `main.dart`, bunu auth modülünün gerçek oturumuyla
/// değiştirir (`sessionFromAuth`); böylece core, auth modülünü tanımak zorunda kalmaz.
final sessionProvider = Provider<Session>((ref) => const Session.guest());
