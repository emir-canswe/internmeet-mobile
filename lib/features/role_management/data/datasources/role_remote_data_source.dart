import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';

typedef RoleDocument = ({String id, Map<String, dynamic> data});

/// `roles` ve `permissions` okumaları. Yazmalar repository'de BatchWriter ile yapılır.
class RoleRemoteDataSource {
  const RoleRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<RoleDocument>> watchRoles() => _watchAll(FirestoreCollections.roles);

  Stream<List<RoleDocument>> watchPermissions() => _watchAll(FirestoreCollections.permissions);

  Stream<RoleDocument?> watchRole(String roleCode) =>
      _firestore.collection(FirestoreCollections.roles).doc(roleCode).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : (id: doc.id, data: data);
      });

  Stream<List<RoleDocument>> _watchAll(String collection) => _firestore
      .collection(collection)
      .snapshots()
      .map((snapshot) => [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())]);
}
