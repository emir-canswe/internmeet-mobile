import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// `flutter run --dart-define=USE_EMULATOR=true` ile açılırsa uygulama gerçek proje yerine
/// bilgisayardaki emulator'e bağlanır; denemeler gerçek veriye dokunmaz.
/// Telefon USB ile bağlıyken: `adb reverse tcp:9099 tcp:9099` ve `adb reverse tcp:8080 tcp:8080`.
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

Future<void> connectToEmulatorsIfEnabled() async {
  if (!_useEmulator) return;
  const host = '127.0.0.1';
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8080, automaticHostMapping: false);
  await FirebaseAuth.instance.useAuthEmulator(host, 9099, automaticHostMapping: false);
}
