import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/firestore_collections.dart';

typedef UserDocument = ({String id, Map<String, dynamic> data});

/// Bir okumanın sonucu; [cursor] sonraki okumanın başlayacağı yer, başka kayıt yoksa null.
typedef UserDocuments = ({List<UserDocument> documents, Object? cursor});

/// Admin'in `users` okumaları. Yazmalar repository'de BatchWriter ile yapılır.
class UserAdminRemoteDataSource {
  const UserAdminRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// Telefondaki eski kopya değil sunucu okunur; bağlantı yoksa boş liste yerine hata gelir.
  static const _fromServer = GetOptions(source: Source.server);

  CollectionReference<Map<String, dynamic>> get _users => _firestore.collection(FirestoreCollections.users);

  /// Arama yoksa en yeni kullanıcı üstte; aramada e-postaya göre sıralı (USR-R6).
  Future<UserDocuments> fetchPage({
    String? emailPrefix,
    String? role,
    Object? cursor,
    required int limit,
  }) async {
    Query<Map<String, dynamic>> query = _users;
    if (role != null) query = query.where('role', isEqualTo: role);
    query = emailPrefix == null
        ? query.orderBy('createdAt', descending: true)
        // \uf8ff neredeyse bütün karakterlerden sonra gelir: "ali" → "ali" ile başlayan her e-posta.
        : query
            .where('email', isGreaterThanOrEqualTo: emailPrefix, isLessThan: '$emailPrefix\uf8ff')
            .orderBy('email');
    query = query.limit(limit);
    if (cursor != null) query = query.startAfterDocument(cursor as DocumentSnapshot<Map<String, dynamic>>);

    final snapshot = await query.get(_fromServer);
    return (
      documents: [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())],
      cursor: snapshot.docs.length < limit ? null : snapshot.docs.last,
    );
  }

  Future<UserDocument> fetchById(String userId) async {
    final snapshot = await _users.doc(userId).get(_fromServer);
    final data = snapshot.data();
    if (data == null) throw FirebaseException(plugin: 'cloud_firestore', code: 'not-found');
    return (id: snapshot.id, data: data);
  }

  /// `count()` ile sunucuda sayılır; dokümanlar indirilmez.
  Future<int> countActiveAdmins() async {
    final result = await _users
        .where('role', isEqualTo: AppRole.admin.code)
        .where('isActive', isEqualTo: true)
        .count()
        .get();
    // Sayı gelmezse 0 kabul edilir; son admin kontrolü bu durumda işlemi engeller.
    return result.count ?? 0;
  }
}
