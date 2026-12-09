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
- [ ] Script iki kez çalıştırıldığında doküman sayısı değişmiyor
- [ ] Rollerin `permissionIds` değerleri `DefaultPermissions` ile aynı (unit test JSON'u okuyup karşılaştırır)
- [ ] 81 il eksiksiz
- [ ] Emulator UI'da tüm koleksiyonlar görünüyor

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
