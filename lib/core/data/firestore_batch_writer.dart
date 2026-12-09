import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/batch_writer.dart';

/// [BatchWriter]'ın Firestore `WriteBatch` ile implementasyonu.
class FirestoreBatchWriter implements BatchWriter {
  FirestoreBatchWriter(this._firestore) : _batch = _firestore.batch();

  final FirebaseFirestore _firestore;
  final WriteBatch _batch;

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    final collection = _firestore.collection(collectionPath);
    final ref = docId == null ? collection.doc() : collection.doc(docId);
    _batch.set(ref, data, SetOptions(merge: merge));
    return ref.id;
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) {
    _batch.update(_firestore.collection(collectionPath).doc(docId), data);
  }

  @override
  void delete(String collectionPath, String docId) {
    _batch.delete(_firestore.collection(collectionPath).doc(docId));
  }

  @override
  Future<void> commit() => _batch.commit();
}
