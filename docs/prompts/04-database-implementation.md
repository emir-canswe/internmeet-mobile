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

Görev: Seed verisi ve seed script'i oluştur.

1. tool/seed/seed_data.json:
   - permissions: 04 §3.3'teki tüm modül × işlem kombinasyonları (id, module, action, description – Türkçe).
   - roles: admin, career_center, company, student; level ve permissionIds 06 §3 matrisine göre;
     isSystem: true.
   - cities: 81 il, doküman ID = iki haneli plaka kodu ("01".."81"), name, plateCode.
   - sectors: 15 sektör (Yazılım, Finans, Sağlık, Üretim, Eğitim, E-ticaret, Telekomünikasyon,
     Enerji, Otomotiv, Medya, Danışmanlık, Lojistik, Turizm, İnşaat, Kamu), sabit ID'ler (sec_software ...).
   - universities: her biri bir cityId'ye bağlı en az 20 üniversite.
   - skills: technical / soft / tool kategorilerinde en az 40 yetenek.
2. tool/seed/seed_firestore.dart: seed_data.json'u okuyup cloud_firestore ile yazan, emulator'e veya
   gerçek projeye bağlanabilen bir Flutter integration script'i (ücretli plan gerektiren Admin SDK kullanma).
   Gerçek projeye yazarken admin hesabıyla giriş yapılmış olmalı (rules yalnızca admin'e izin verir).
   Sabit doküman ID'leri ile set(merge) yaparak idempotent çalışsın (SYS-R6).
   Çalıştırma komutunu dosya başında yorum olarak yaz.
3. docs/04-database-design.md'ye dokunma. Yeni alan ekleme.
4. README'ye eklenecek "İlk admin oluşturma" adımlarını çıktının sonunda ver:
   Uygulamadan öğrenci olarak kayıt → Firebase Console'da users/{uid}.role = "admin".
```

## Kabul Kriterleri
- [ ] Script iki kez çalıştırıldığında doküman sayısı değişmiyor
- [ ] Rollerin `permissionIds` değerleri `DefaultPermissions` ile aynı (unit test JSON'u okuyup karşılaştırır)
- [ ] 81 il eksiksiz
- [ ] Emulator UI'da tüm koleksiyonlar görünüyor

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
