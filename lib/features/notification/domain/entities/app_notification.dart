import 'package:equatable/equatable.dart';

import 'notification_type.dart';

/// `notifications` koleksiyonundaki bir kayıt – docs/04 §3.17.
///
/// Saf Dart sınıfıdır; Firestore'un `Timestamp` tipini bilmez. Yeni oluşturulan bildirimde
/// [id] ve [createdAt] null'dır: ID'yi batch, zamanı sunucu (`serverTimestamp`) verir.
/// Flutter'ın kendi `Notification` sınıfıyla karışmasın diye adı `AppNotification`.
class AppNotification extends Equatable {
  const AppNotification({
    this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.relatedType,
    this.relatedId,
    this.isRead = false,
    required this.createdBy,
    this.createdAt,
  });

  final String? id;

  /// Bildirimin alıcısı.
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final NotificationRelatedType? relatedType;
  final String? relatedId;
  final bool isRead;

  /// Bildirimi üreten kullanıcı (işlemi yapan kişi).
  final String createdBy;
  final DateTime? createdAt;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        userId: userId,
        type: type,
        title: title,
        body: body,
        relatedType: relatedType,
        relatedId: relatedId,
        isRead: isRead ?? this.isRead,
        createdBy: createdBy,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props =>
      [id, userId, type, title, body, relatedType, relatedId, isRead, createdBy, createdAt];
}
