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
[Ortak Kurallar]

Veritabanına başlangıç verilerini koyalım.

1. tool/seed/seed_data.json oluştur:
   - permissions → 04 §3.3'teki bütün modül × işlem kombinasyonları (id, module, action, Türkçe description).
   - roles → admin, career_center, company, student. level ve permissionIds 06 §3'teki matrise göre,
     hepsi isSystem: true.
   - cities → 81 il, doküman ID iki haneli plaka kodu ("01".."81"), name ve plateCode.
   - sectors → şu 15 sektör, sabit ID'lerle (sec_software gibi): Yazılım, Finans, Sağlık, Üretim, Eğitim,
     E-ticaret, Telekomünikasyon, Enerji, Otomotiv, Medya, Danışmanlık, Lojistik, Turizm, İnşaat, Kamu.
   - universities → her biri bir şehre bağlı en az 20 üniversite.
   - skills → technical / soft / tool kategorilerinde en az 40 yetenek.
2. tool/seed/seed_firestore.dart → seed_data.json'u okuyup cloud_firestore ile yazsın. Hem emulator'e hem
   gerçek projeye bağlanabilsin. Admin SDK kullanma, ücretli plan istiyor. Gerçek projeye yazarken
   admin hesabıyla giriş yapılmış olmalı çünkü kurallar sadece admin'e izin veriyor. Sabit ID'lerle
   set(merge) yapsın ki iki kere çalıştırınca veriler çoğalmasın (SYS-R6). Nasıl çalıştırılacağını
   dosyanın en üstüne yorum olarak yaz.
3. 04 dokümanına dokunma, yeni alan ekleme.
4. En sonda README'ye koyacağım "ilk admin nasıl oluşturulur" adımlarını da yaz: uygulamadan öğrenci
   olarak kayıt ol → Firebase Console'da users/{uid}.role'ü "admin" yap.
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
