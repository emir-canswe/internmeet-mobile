import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import 'posting_remote_data_source.dart';

/// `users/{uid}/saved_postings` okumaları.
class SavedPostingRemoteDataSource {
  const SavedPostingRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static String collectionOf(String userId) =>
      '${FirestoreCollections.users}/$userId/${FirestoreCollections.savedPostings}';

  Stream<List<PostingDocument>> watch(String userId) => _firestore
      .collection(collectionOf(userId))
      .orderBy('savedAt', descending: true)
      .snapshots()
      .map((snapshot) => [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())]);
}
