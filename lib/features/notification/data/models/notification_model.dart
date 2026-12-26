import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_notification.dart';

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
