# Prompt 04 – Veritabanı Uygulaması ve Seed

## Amaç
Firestore'u başlangıç verileriyle (roller, yetkiler, şehirler, sektörler, üniversiteler, yetenekler)
doldurmak ve ilk admin kullanıcısını hazırlamak.

## Bağlam
- `docs/04-database-design.md` (§3.2, §3.3, §3.18–3.21, §7)
- `docs/06-authentication-authorization.md` §3 (rol–yetki eşlemesi)
- `docs/modules/system-data.md` §4, §6
- `lib/core/constants/permission.dart`, `app_role.dart`

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Veritabanına ilk verileri koyalım, boş başlamasın.

81 il olsun, en az 20 üniversite, 15 sektör, en az 40 yetenek. Roller ile yetkiler de dokümandaki gibi olsun.

Hem denemede hem gerçek projede çalışsın. İki kere çalıştırırsam veriler çoğalmasın. Paralı bir şey
kullanma.

Veritabanı dokümanına dokunma, yeni alan ekleme.

Nasıl çalıştıracağımı dosyanın başına yaz. İlk admini nasıl yapacağımı da adım adım anlat.
```

## Kabul Kriterleri
- [x] Script iki kez çalıştırıldığında doküman sayısı değişmiyor
- [x] Rollerin `permissionIds` değerleri `DefaultPermissions` ile aynı (unit test JSON'u okuyup karşılaştırır)
- [x] 81 il eksiksiz
- [ ] Emulator UI'da tüm koleksiyonlar görünüyor

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-16 – 2026-12-25
- **Araç / model:** Claude Code. `seed_firestore.dart`: Claude Opus 5.6. `seed_data.json` ve testi 16 Aralık'taki
  oturumda yazıldı, o oturumun modeli kaydedilmemiş.
- **Sonuç:** Kısmen. Script emulator'de iki kez çalıştırıldı: 207 kayıt yazıldı, sayılar ve içerik değişmedi.
  Gerçek projeye yükleme, ilk admin hesabı için kayıt ekranı gerektiğinden 06'dan sonra yapılacak.
- **Oluşan dosyalar:** `tool/seed/seed_data.json`, `tool/seed/seed_firestore.dart`,
  `test/tool/seed_data_test.dart`, `README.md` (ilk admin ve seed adımları)
- **Prompt'tan sapmalar ve nedenleri:**
  - `cloud_firestore` paketi yerine Firestore REST servisi kullanıldı: paket yalnızca Flutter uygulaması içinde
    çalışır, komut satırı script'inde çalışmaz. Yazmalar yine admin oturumuyla ve güvenlik kurallarından geçerek yapılır.
- **Notlar:** Emulator arayüzünde (UI) gözle kontrol yapılmadı; kayıtlar REST ile okunup JSON ile karşılaştırıldı.

### Çalıştırma #2 – Demo verisi
- **Tarih:** 2026-12-28
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Kullanıcının isteği (yazımı düzeltildi):**
```text
Kişisel bilgileri doldururken şehir ve üniversite kısmına 10 şehir falan ekle.
Bir de bir tane şirket hesabı ve birkaç tane demo iş ilanı ekle.
```
- **Sonuç:** Şehir ve üniversiteler zaten başlangıç verisindeydi (81 il, 32 üniversite); yalnızca canlıya yüklenmemişti.
  Script'e `--demo` seçeneği eklendi: demo şirket hesabı, onaylı şirket ve 5 ilan. Emulator'de denendi.
- **Oluşan dosyalar:** `tool/seed/demo_company.dart`, `tool/seed/demo_data.json`

### Çalıştırma #3 – Canlıya yükleme
- **Tarih:** 2026-12-31
- **Sonuç:** Başarılı. İlk admin hesabının rolü Firebase Console'dan `admin` yapıldı, script `--demo` ile gerçek projede
  çalıştırıldı. Şehir (81), üniversite (32), sektör (15), yetenek (42) ve ilan (5) sayıları canlıdan okunup doğrulandı.
