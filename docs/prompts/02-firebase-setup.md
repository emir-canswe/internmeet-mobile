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

Görev: Firebase entegrasyonunu kur.

1. `flutterfire configure --project=internmeet-mobile --platforms=android,ios` çalıştırılmış kabul et;
   lib/firebase_options.dart oluşmuş olacak.
2. lib/main.dart: WidgetsFlutterBinding.ensureInitialized → Firebase.initializeApp(DefaultFirebaseOptions.currentPlatform)
   → configureDependencies() → runApp(ProviderScope(child: App())).
   Firebase başlatılamazsa basit bir hata ekranı göster.
3. Proje köküne firebase.json: firestore rules/indexes yolları + emulator (auth 9099, firestore 8080, ui 4000).
4. firestore.rules: geçici olarak tüm erişimi reddeden kural (allow read, write: if false;).
   Gerçek kurallar Prompt 05'te yazılacak.
5. firestore.indexes.json: docs/04-database-design.md §6'daki tüm bileşik indeksler.
6. android/app/build.gradle.kts: minSdk = 24 (NFR-10).
7. .firebaserc: default proje.

Paket ekleme. Ekran yazma.
```

## Kabul Kriterleri
- [ ] Uygulama Android emülatörde açılıyor, Firebase başlatma hatası yok
- [ ] `firebase emulators:start` hatasız çalışıyor
- [ ] `firestore.indexes.json` §6'daki 12 sorgunun tamamını karşılıyor
- [ ] `flutter analyze` temiz

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
