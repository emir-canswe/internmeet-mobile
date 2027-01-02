# InternMeet Mobile

Üniversite öğrencileri için staj bulma platformu InternMeet'in Flutter mobil uygulaması. Şirketler kontenjanlı staj ilanı açar, öğrenciler dijital CV'leriyle başvurur, başvuru süreci uçtan uca takip edilir ve kariyer merkezi süreci denetler.

> **Durum:** Bütün modüller kodlandı (30 ekran, 4 rol + misafir); Flutter, güvenlik kuralı ve uçtan uca testler geçiyor ([test raporu](docs/07-test-report.md)). Telefonda canlı Firebase ile ilan yayınlama ve başvuru denendi; mülakat ve kabul adımları kaldı. Gün gün yapılanlar: [docs/README.md](docs/README.md).

## Roller

| Rol | Ne yapar |
|---|---|
| Öğrenci | Dijital CV oluşturur, ilan arar, kaydeder, başvurur ve başvurusunu takip eder |
| Şirket yetkilisi | Şirket profilini yönetir, ilan açar, kontenjan belirler, başvuruları değerlendirir, mülakat planlar |
| Kariyer merkezi | Şirket kayıtlarını onaylar, ilanları denetler, başvuruları ve raporları görür |
| Admin | Kullanıcıları, rolleri ve sistem verilerini yönetir |
| Misafir | Giriş yapmadan yayındaki ilanları görür |

## Teknolojiler

- **Flutter / Dart** (SDK ^3.13)
- **Firebase Authentication** ve **Cloud Firestore** (yetkilendirme Firestore Security Rules ile)
- **Riverpod** (durum yönetimi), **go_router** (yönlendirme), **get_it** (bağımlılık enjeksiyonu)
- **flutter_test** ve **mocktail** (testler)

## Proje yapısı

```
prompts/         # yapay zekâya verilen prompt'lar (rules, security, modules, screens …)
lib/
├── core/        # tema, router, oturum, DI, hata ve ortak widget'lar
└── features/    # her modül kendi klasöründe (domain / data / presentation)
docs/
├── README.md    # bugüne kadar yapılanlar (gün gün)
├── 01-project-overview.md ... 06-authentication-authorization.md, 07-test-report.md
└── modules/     # modül bazlı gereksinimler
assets/          # yazı tipi
integration_test/ # uçtan uca testler (emulator)
test/            # core ve feature testleri, rules/ altında güvenlik kuralı testleri
tool/seed/       # başlangıç verileri ve yükleme script'i
```

Ayrıntılı gereksinimler, mimari ve veritabanı tasarımı `docs/` klasöründe; prompt'ların listesi ve durumu
[prompts/README.md](prompts/README.md) içinde.

## Çalıştırma

```bash
flutter pub get
flutterfire configure   # kendi Firebase projenle bağla (yapılandırma dosyaları repoda yok)
flutter run
# Sunum ve gerçek kullanım için hızlı sürüm (debug sürümü telefonda kasar):
flutter build apk --release --target-platform android-arm64
```

Testler:

```bash
flutter test
```

## Başlangıç verileri ve ilk admin

**İlk admin nasıl oluşturulur** (bir kez yapılır):

1. Uygulamadan **öğrenci** olarak kayıt ol.
2. [Firebase Console](https://console.firebase.google.com) → Firestore Database → `users` koleksiyonunda kendi kaydını aç.
3. `role` alanını `admin` yap.
4. Uygulamadan çıkıp yeniden giriş yap.

Sonraki adminleri ilk admin, uygulamadaki kullanıcı yönetimi ekranından atar.

**Başlangıç verilerini yükleme** (roller, yetkiler, 81 il, sektörler, üniversiteler, yetenekler):

```bash
dart run tool/seed/seed_firestore.dart             # gerçek proje, admin e-posta ve şifresini sorar
dart run tool/seed/seed_firestore.dart --demo      # ayrıca demo şirket hesabı ve 5 yayında ilan
dart run tool/seed/seed_firestore.dart --emulator  # deneme, emulator açık olmalı
```

Demo şirketin e-postası `demo.sirket@example.com`; şifresini script sorar, repoya yazılmaz.

Güvenlik kuralı testleri: [test/rules/README.md](test/rules/README.md)

**Uçtan uca testler** (`integration_test/`, yalnızca emulator'de çalışır; telefon USB ile bağlı olmalı):

```bash
firebase emulators:start
dart run tool/seed/seed_firestore.dart --emulator
adb reverse tcp:9099 tcp:9099 && adb reverse tcp:8080 tcp:8080
flutter test integration_test --dart-define=USE_EMULATOR=true
```

Hangi gereksinimin hangi testle denendiği: [docs/07-test-report.md](docs/07-test-report.md)

## İlgili repolar

- [internmeet-web](https://github.com/emir-canswe/internmeet-web): web sürümü
