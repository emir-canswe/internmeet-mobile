import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_role.dart';

/// Giriş yapmış kullanıcı – docs/04 §3.1 `users`.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isActive,
    this.companyId,
  });

  final String uid;
  final String email;
  final String fullName;
  final AppRole role;

  /// false ise hesap admin tarafından pasifleştirilmiştir (FR-AUTH-08).
  final bool isActive;

  /// Yalnızca şirket yetkilisinde, şirket profilini oluşturduktan sonra dolu.
  final String? companyId;

  AppUser copyWith({AppRole? role, bool? isActive}) => AppUser(
        uid: uid,
        email: email,
        fullName: fullName,
        role: role ?? this.role,
        isActive: isActive ?? this.isActive,
        companyId: companyId,
      );

  @override
  List<Object?> get props => [uid, email, fullName, role, isActive, companyId];
}
