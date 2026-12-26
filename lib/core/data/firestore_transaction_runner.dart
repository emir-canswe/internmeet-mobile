import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/batch_writer.dart';

/// [TransactionRunner]'ın Firestore implementasyonu.
class FirestoreTransactionRunner implements TransactionRunner {
  const FirestoreTransactionRunner(this._firestore);

  final FirebaseFirestore _firestore;

  static const _timeout = Duration(seconds: 15);

  @override
  Future<void> run(Future<void> Function(TransactionScope transaction) action) => _firestore
      .runTransaction((transaction) => action(_FirestoreScope(_firestore, transaction)), timeout: _timeout);
}

class _FirestoreScope implements TransactionScope {
  const _FirestoreScope(this._firestore, this._transaction);

  final FirebaseFirestore _firestore;
  final Transaction _transaction;

  DocumentReference<Map<String, dynamic>> _ref(String collectionPath, String? docId) =>
      _firestore.collection(collectionPath).doc(docId);

  @override
  Future<Map<String, dynamic>?> get(String collectionPath, String docId) async =>
      (await _transaction.get(_ref(collectionPath, docId))).data();

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    final ref = _ref(collectionPath, docId);
    _transaction.set(ref, data, SetOptions(merge: merge));
    return ref.id;
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) =>
      _transaction.update(_ref(collectionPath, docId), data);

  @override
  void delete(String collectionPath, String docId) => _transaction.delete(_ref(collectionPath, docId));
}
