import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_type.dart';

/// Yeni bildirimin Firestore alanları – docs/04 §3.17. Zamanı sunucu belirler (DB-12).
Map<String, Object?> notificationToFirestore(AppNotification notification) => {
      'userId': notification.userId,
      'type': notification.type.code,
      'title': notification.title,
      'body': notification.body,
      'relatedType': notification.relatedType?.code,
      'relatedId': notification.relatedId,
      'isRead': false,
      'createdBy': notification.createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    };

AppNotification notificationFromFirestore(String id, Map<String, dynamic> data) => AppNotification(
      id: id,
      userId: data['userId'] as String? ?? '',
      type: NotificationType.fromCode(data['type'] as String?),
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      relatedType: NotificationRelatedType.fromCode(data['relatedType'] as String?),
      relatedId: data['relatedId'] as String?,
      isRead: data['isRead'] as bool? ?? false,
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
