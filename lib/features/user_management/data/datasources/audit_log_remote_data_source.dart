import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';

typedef AuditLogDocument = ({String id, Map<String, dynamic> data});

/// `audit_logs` okumaları. Yazma, ilgili işlemin batch'inde yapılır.
class AuditLogRemoteDataSource {
  const AuditLogRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<AuditLogDocument>> watch({String? action, required int limit}) {
    Query<Map<String, dynamic>> query = _firestore.collection(FirestoreCollections.auditLogs);
    if (action != null) query = query.where('action', isEqualTo: action);
    return query
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())]);
  }
}
