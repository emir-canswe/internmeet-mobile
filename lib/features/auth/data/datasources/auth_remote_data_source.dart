import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/app_user_model.dart';

/// Firebase Auth ve `users` koleksiyonuna yapılan tekil çağrılar.
/// İş kuralı içermez, hataları yakalamaz; ikisi de [AuthRepositoryImpl]'dedir.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _writeTimeout = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(FirestoreCollections.users).doc(uid);

  /// Giriş yapan hesabın uid'si; oturum yoksa null.
  Stream<String?> watchUid() => _auth.authStateChanges().map((user) => user?.uid);

  Future<String> signIn(String email, String password) async =>
      (await _auth.signInWithEmailAndPassword(email: email, password: password)).user!.uid;

  Future<String> createAccount(String email, String password) async =>
      (await _auth.createUserWithEmailAndPassword(email: email, password: password)).user!.uid;

  /// Şifreyi doğrular. Firebase, şifre değiştirme ve hesap silmeden önce bunu ister.
  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
  }

  Future<void> updatePassword(String newPassword) => _auth.currentUser!.updatePassword(newPassword);

  Future<void> deleteCurrentAccount() async => _auth.currentUser?.delete();

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) async {
    await _auth.setLanguageCode('tr'); // e-posta Türkçe gelsin
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Bağlantı koparsa Firestore yazmayı süresiz bekletir; kayıt ekranı takılmasın diye süre sınırı var.
  Future<void> createUser(AppUserModel user) =>
      _userDoc(user.uid).set(user.toFirestore()).timeout(_writeTimeout);

  Future<AppUserModel?> getUser(String uid) async {
    final data = (await _userDoc(uid).get()).data();
    return data == null ? null : AppUserModel.fromFirestore(uid, data);
  }

  /// Yalnızca sunucunun onayladığı hali yayınlar: henüz gönderilmemiş yerel yazma (ör. kayıt anı)
  /// güvenlik kuralı tarafından reddedilebilir.
  Stream<AppUserModel?> watchUser(String uid) => _userDoc(uid)
      .snapshots(includeMetadataChanges: true)
      .where((snapshot) => !snapshot.metadata.hasPendingWrites)
      .map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : AppUserModel.fromFirestore(uid, data);
      })
      .distinct();

  /// Oturumdaki kullanıcıyı pasif yapar. Transaction kullanılır, çünkü bağlantı koparsa hata verir;
  /// normal yazma ise sıraya girip kullanıcı vazgeçtikten sonra gönderilebilirdi.
  Future<void> deactivateCurrentUser() {
    final doc = _userDoc(_auth.currentUser!.uid);
    return _firestore.runTransaction((transaction) async {
      transaction.update(doc, {'isActive': false, 'updatedAt': FieldValue.serverTimestamp()});
    });
  }

  Future<void> updateLastLogin(String uid) =>
      _userDoc(uid).update({'lastLoginAt': FieldValue.serverTimestamp()});
}
