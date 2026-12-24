# InternMeet Mobile

Üniversite öğrencileri için staj bulma platformu InternMeet'in Flutter mobil uygulaması. Şirketler kontenjanlı staj ilanı açar, öğrenciler dijital CV'leriyle başvurur, başvuru süreci uçtan uca takip edilir ve kariyer merkezi süreci denetler.

> **Durum:** Geliştirme aşamasında. Ortak altyapı (tema, yönlendirme, oturum, bağımlılık yönetimi, hata yapısı) ve bildirim / kullanıcı yönetimi modüllerinin domain katmanı hazır. Diğer modüller `docs/modules` altındaki plana göre ekleniyor.

## Roller

| Rol | Ne yapar |
|---|---|
| Öğrenci | Dijital CV oluşturur, ilan arar, kaydeder, başvurur ve başvurusunu takip eder |
| Şirket yetkilisi | Şirket profilini yönetir, ilan açar, kontenjan belirler, başvuruları değerlendirir, mülakat planlar |
| Kariyer merkezi | Şirket kayıtlarını onaylar, ilanları denetler, raporları görür |
| Admin | Kullanıcıları, rolleri ve sistem verilerini yönetir |
| Misafir | Giriş yapmadan yayındaki ilanları görür |

## Teknolojiler

- **Flutter / Dart** (SDK ^3.13)
- **Firebase Authentication** ve **Cloud Firestore** (yetkilendirme Firestore Security Rules ile)
- **Riverpod** (durum yönetimi), **go_router** (yönlendirme), **get_it** (bağımlılık enjeksiyonu)
- **flutter_test** ve **mocktail** (testler)

## Proje yapısı

```
lib/
├── core/        # tema, router, oturum, DI, hata ve ortak widget'lar
└── features/    # her modül kendi klasöründe (domain / data / presentation)
docs/
├── 01-project-overview.md ... 06-authentication-authorization.md
└── modules/     # modül bazlı gereksinimler
test/            # core ve feature testleri
```

Ayrıntılı gereksinimler, mimari ve veritabanı tasarımı `docs/` klasöründe.

## Çalıştırma

```bash
flutter pub get
flutterfire configure   # kendi Firebase projenle bağla (yapılandırma dosyaları repoda yok)
flutter run
```

Testler:

```bash
flutter test
```

## İlgili repolar

- [internmeet-web](https://github.com/emir-canswe/internmeet-web): web sürümü
