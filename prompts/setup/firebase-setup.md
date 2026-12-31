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
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi Firebase'i bağlayalım. flutterfire configure'u çalıştırdım, dosyası oluştu.

Uygulama açılırken önce Firebase başlasın. Başlamazsa uygulama çökmesin, bir hata ekranı çıksın.

Bilgisayarda deneme yapabilmemiz için emulator ayarlarını da yap.

Güvenlik kuralları şimdilik her şeyi reddetsin, gerçeklerini sonra yazacağız. Dokümandaki indeksleri de ekle.

Android 7 ve üstünde çalışsın. Paket ekleme, ekran da yazma, sadece bunlar.
```

## Kabul Kriterleri
- [x] Uygulama Android'de açılıyor, Firebase başlatma hatası yok (emülatör yerine gerçek telefonda denendi)
- [x] `firebase emulators:start` hatasız çalışıyor
- [x] `firestore.indexes.json` §6'daki 12 sorgunun tamamını karşılıyor
- [x] `flutter analyze` temiz

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-24 – 2026-12-25
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Başarılı. Firestore (`europe-west3`), kurallar ve 15 indeks yüklendi; `flutter test` → 60 test geçti,
  `flutter build apk --debug` başarılı. Email/Password girişi açıldı. Uygulama Samsung A24
  (Android 17) telefona kuruldu, Firebase hatasız başladı.
- **Oluşan / değişen dosyalar:** `firebase.json`, `.firebaserc`, `firestore.rules`, `firestore.indexes.json`,
  `lib/firebase_options.dart`, `android/app/google-services.json`, `lib/main.dart`,
  `lib/core/widgets/startup_error_app.dart`, `android/` Gradle ayarları (minSdk 24, google-services eklentisi)
- **Notlar:**
  - `firebase.json`'a `location: europe-west3` eklendi; yazılmazsa CLI veritabanını `nam5` (ABD) bölgesinde açıyor.
  - Yalnızca Android yapılandırıldı (proje hedefi Android).
  - Emulator kontrolünde `auth` ve `firestore` denendi, emulator arayüzü (UI) denenmedi.
