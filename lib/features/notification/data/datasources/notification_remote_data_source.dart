import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';

typedef NotificationDocument = ({String id, Map<String, dynamic> data});

/// Bildirimlerle ilgili Firestore okumaları.
class NotificationRemoteDataSource {
  const NotificationRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Query<Map<String, dynamic>> _of(String userId) =>
      _firestore.collection(FirestoreCollections.notifications).where('userId', isEqualTo: userId);

  Query<Map<String, dynamic>> _unreadOf(String userId, int limit) =>
      _of(userId).where('isRead', isEqualTo: false).limit(limit);

  Stream<List<NotificationDocument>> watch(String userId, {required int limit}) =>
      _of(userId).orderBy('createdAt', descending: true).limit(limit).snapshots().map(
            (snapshot) => [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())],
          );

  Stream<int> watchUnreadCount(String userId, {required int limit}) =>
      _unreadOf(userId, limit).snapshots().map((snapshot) => snapshot.docs.length);

  Future<List<String>> fetchUnreadIds(String userId, {required int limit}) async {
    final snapshot = await _unreadOf(userId, limit).get(const GetOptions(source: Source.server));
    return [for (final doc in snapshot.docs) doc.id];
  }
}
