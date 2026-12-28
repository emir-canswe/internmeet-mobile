import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/data/optional_document_stream.dart';

typedef CvDocument = ({String id, Map<String, dynamic> data});

/// `student_profiles/{uid}` dokümanına ve alt koleksiyonlarına yapılan tekil çağrılar. İş kuralı içermez.
class CvRemoteDataSource {
  const CvRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const _writeTimeout = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _profile(String studentId) =>
      _firestore.collection(FirestoreCollections.studentProfiles).doc(studentId);

  /// Profil henüz oluşturulmadıysa null (CV-R1).
  Stream<Map<String, dynamic>?> watchProfile(String studentId) =>
      watchOptionalDocument(_profile(studentId));

  Future<Map<String, dynamic>?> fetchProfile(String studentId) async =>
      _profileData(await _profile(studentId).get());

  Stream<List<CvDocument>> watchItems(String studentId, String collection) =>
      _profile(studentId).collection(collection).snapshots().map(_documents);

  Future<List<CvDocument>> fetchItems(String studentId, String collection) async =>
      _documents(await _profile(studentId).collection(collection).get());

  /// Profili yazar. Ad soyad değiştiyse `users.fullName` de aynı işlemde güncellenir (CV-R7).
  Future<void> saveProfile(String studentId, Map<String, Object?> data) {
    final user = _firestore.collection(FirestoreCollections.users).doc(studentId);
    return _write((transaction) async {
      final currentName = (await transaction.get(user)).data()?['fullName'];
      // merge: burada adı geçmeyen alanlara (visibleToCompanyIds) dokunulmaz (CV-R6).
      transaction.set(_profile(studentId), {...data, ..._updatedNow}, SetOptions(merge: true));
      if (currentName != data['fullName']) {
        transaction.update(user, {'fullName': data['fullName'], ..._updatedNow});
      }
    });
  }

  /// Kaydı ve profildeki doluluk bilgisini birlikte yazar (CV-R4). [id] null ise yeni ID üretilir.
  Future<void> saveItem(
    String studentId,
    String collection,
    String? id,
    Map<String, Object?> data, {
    required Map<String, Object?> completion,
  }) =>
      _write((transaction) async {
        transaction
          ..set(_profile(studentId).collection(collection).doc(id), data)
          ..update(_profile(studentId), {...completion, ..._updatedNow});
      });

  Future<void> deleteItem(
    String studentId,
    String collection,
    String id, {
    required Map<String, Object?> completion,
  }) =>
      _write((transaction) async {
        transaction
          ..delete(_profile(studentId).collection(collection).doc(id))
          ..update(_profile(studentId), {...completion, ..._updatedNow});
      });

  static Map<String, Object?> get _updatedNow => {'updatedAt': FieldValue.serverTimestamp()}; // DB-12

  /// Batch gibi "ya hepsi ya hiçbiri" yazar; farkı, bağlantı yokken beklemek yerine hata vermesidir.
  Future<void> _write(Future<void> Function(Transaction) action) =>
      _firestore.runTransaction(action, timeout: _writeTimeout);

  static Map<String, dynamic>? _profileData(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    // Bağlantı yokken "profil yok" bilgisi güvenilir değildir: CV dolu olduğu halde boş görünmesin.
    if (!snapshot.exists && snapshot.metadata.isFromCache) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return snapshot.data();
  }

  static List<CvDocument> _documents(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())];
}
