# Prompt 02 – Firebase Kurulumu

## Amaç
Flutter uygulamasını Firebase projesine bağlamak; Authentication ve Firestore'u etkinleştirmek;
kurallar, indeksler ve emulator için yapılandırma dosyalarını oluşturmak.

## Ön Koşullar (elle yapılır)
1. Firebase Console → yeni proje: `internmeet-mobile` (Spark / ücretsiz plan)
2. Authentication → Sign-in method → **Email/Password** etkin
3. Firestore Database → oluştur → **production mode**, bölge `europe-west3` (Frankfurt)
4. `npm install -g firebase-tools` → `firebase login`
5. `dart pub global activate flutterfire_cli`

## Bağlam
- `docs/03-technical-architecture.md`
- `docs/04-database-design.md` §6 (indeksler)

## Prompt
```text
[Ortak Kurallar]

Şimdi firebase'i bağlayalım.

flutterfire configure'u çalıştırdım, lib/firebase_options.dart oluştu. Şunları yap:
- main.dart'ta önce Firebase.initializeApp (DefaultFirebaseOptions.currentPlatform), sonra
  configureDependencies(), sonra runApp(ProviderScope(child: App())). Firebase açılmazsa
  basit bir hata ekranı çıksın.
- Proje köküne firebase.json koy: firestore rules ve indexes dosyalarının yolu + emulator ayarları
  (auth 9099, firestore 8080, ui 4000).
- firestore.rules şimdilik her şeyi reddetsin (allow read, write: if false;), gerçek kuralları
  05. adımda yazacağız.
- firestore.indexes.json'a docs/04-database-design.md §6'daki bütün indeksleri ekle.
- android/app/build.gradle.kts'de minSdk 24 olsun (NFR-10).
- .firebaserc'de default proje ayarlı olsun.

Paket ekleme, ekran da yazma, sadece bunlar.
```

## Kabul Kriterleri
- [ ] Uygulama Android emülatörde açılıyor, Firebase başlatma hatası yok
- [ ] `firebase emulators:start` hatasız çalışıyor
- [ ] `firestore.indexes.json` §6'daki 12 sorgunun tamamını karşılıyor
- [ ] `flutter analyze` temiz

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
