import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../domain/entities/app_user.dart';

/// `users/{uid}` dokümanı ile [AppUser] arasında çeviri – docs/04 §3.1.
class AppUserModel extends AppUser {
  const AppUserModel({
    required super.uid,
    required super.email,
    required super.fullName,
    required super.role,
    required super.isActive,
    super.companyId,
  });

  factory AppUserModel.fromFirestore(String uid, Map<String, dynamic> data) => AppUserModel(
        uid: uid,
        email: data['email'] as String? ?? '',
        fullName: data['fullName'] as String? ?? '',
        role: AppRole.fromCode(data['role'] as String?),
        // Alan yoksa hesap pasif sayılır; güvenlik kuralı da böyle davranır.
        isActive: data['isActive'] as bool? ?? false,
        companyId: data['companyId'] as String?,
      );

  /// Kayıtta yazılacak alanlar. Zamanları sunucu belirler (DB-12).
  Map<String, Object?> toFirestore() => {
        'uid': uid,
        'email': email,
        'fullName': fullName,
        'role': role.code,
        'isActive': isActive,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
