import 'package:cloud_firestore/cloud_firestore.dart';

typedef LookupDocument = ({String id, Map<String, dynamic> data});

/// Sabit veri koleksiyonlarına yapılan tekil Firestore çağrıları. İş kuralı içermez.
class LookupRemoteDataSource {
  const LookupRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const _timeout = Duration(seconds: 15);

  Future<List<LookupDocument>> fetchAll(String collection) async {
    final snapshot = await _firestore.collection(collection).get();
    // Bağlantı yokken Firestore hata vermez, telefondaki boş kopyayı döner.
    if (snapshot.docs.isEmpty && snapshot.metadata.isFromCache) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())];
  }

  Future<void> add(String collection, Map<String, dynamic> data) =>
      _write((transaction) => transaction.set(_firestore.collection(collection).doc(), data));

  Future<void> update(String collection, String id, Map<String, dynamic> data) =>
      _write((transaction) => transaction.update(_firestore.collection(collection).doc(id), data));

  /// Transaction bağlantı yokken hata verir; normal yazma ise ekranı süresiz bekletirdi.
  Future<void> _write(void Function(Transaction) action) =>
      _firestore.runTransaction((transaction) async => action(transaction), timeout: _timeout);
}
