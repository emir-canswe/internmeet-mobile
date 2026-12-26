import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/batch_writer.dart';

/// [BatchWriter]'ın Firestore implementasyonu: işlemleri biriktirir, [commit]'te hepsini birden yazar.
///
/// `WriteBatch` yerine transaction kullanılır. İkisi de "ya hepsi ya hiçbiri" yazar; ama `WriteBatch`
/// bağlantı yokken ekranı süresiz bekletir, transaction ise hata verir.
class FirestoreBatchWriter implements BatchWriter {
  FirestoreBatchWriter(this._firestore);

  final FirebaseFirestore _firestore;
  final _operations = <void Function(Transaction)>[];

  static const _timeout = Duration(seconds: 15);

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    final ref = _firestore.collection(collectionPath).doc(docId);
    _operations.add((transaction) => transaction.set(ref, data, SetOptions(merge: merge)));
    return ref.id;
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) {
    final ref = _firestore.collection(collectionPath).doc(docId);
    _operations.add((transaction) => transaction.update(ref, data));
  }

  @override
  void delete(String collectionPath, String docId) {
    final ref = _firestore.collection(collectionPath).doc(docId);
    _operations.add((transaction) => transaction.delete(ref));
  }

  @override
  Future<void> commit() => _firestore.runTransaction((transaction) async {
        for (final operation in _operations) {
          operation(transaction);
        }
      }, timeout: _timeout);
}
