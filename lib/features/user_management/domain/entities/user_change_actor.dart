import '../../../../core/constants/app_role.dart';

/// Değişikliği yapan yetkili; işlem kaydına yazılır (USR-R1, USR-R2).
class UserChangeActor {
  const UserChangeActor({required this.id, required this.role});

  final String id;
  final AppRole role;
}
