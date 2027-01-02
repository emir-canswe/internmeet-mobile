# Prompt 06 – Kimlik Doğrulama (Authentication)

> **Bu dosya:** kayıt, giriş, oturum ve hesap işlemlerinin mantığı. Ekranlar: [screens/auth.md](../screens/auth.md).
> Kimin neyi yapabileceği: [authorization.md](authorization.md).
> **Modül dokümanı:** [docs/modules/authentication.md](../../docs/modules/authentication.md)

## Amaç
Kayıt, giriş, çıkış, oturum yönetimi, şifre işlemleri ve ayarlar ekranı. Uygulama genelinde
`currentUserProvider`'ı sağlar.

## Bağlam
- `docs/modules/authentication.md` (tamamı)
- `docs/06-authentication-authorization.md` §1, §4
- `docs/05-ui-ux-guidelines.md` §3, §7 (S01–S04, S24)
- `lib/core/` (router, widgets, errors, constants)

## Bölümler
Modül iki parçada yapılır; her parça bitince ekranlar denenir, sonra diğerine geçilir.

| Bölüm | Kapsam | Durum |
|---|---|---|
| 1 | Giriş, kayıt, şifre sıfırlama, splash; Ayarlar'da profil bilgisi ve çıkış; beyaz–mavi tasarım | Kod ve testler hazır, telefonda deneme kaldı |
| 2 | Ayarlar'da şifre değiştirme, hesap silme, tema seçimi, uygulama sürümü | Kod ve testler hazır, kural 28 Aralık'ta yüklendi; telefonda deneme kaldı |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi giriş ve kayıt kısmını yapalım.

Öğrenci ve şirket e-posta ile şifreyle kayıt olsun, giriş yapsın, çıkış yapsın, şifresini unutursa
sıfırlasın. Uygulamayı kapatıp açınca tekrar giriş istemesin.

Öğrenci kayıt olunca CV sayfasına, şirket kayıt olunca şirket bilgilerine gitsin. O sayfalar daha yok,
şimdilik boş dursun.

Hatalar Türkçe ve anlaşılır olsun, İngilizce hata kodu çıkmasın.

Klasörler dokümandaki gibi olsun, geçici koyduğumuz boş ekranların yerine de gerçeklerini koy.
Testlerini de yaz.
```

### Ayarlar prompt'u (Bölüm 2)
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Ayarlardaki hesap işlemlerini de bitirelim.

Şifre değiştirirken önce eski şifresini sorsun, yanlışsa "Mevcut şifreniz hatalı." desin.

Öğrenci ile şirket hesabını silebilsin. Önce şifresini sorsun, sonra emin misin desin. Önce hesabı
kapatsın sonra silsin, arada bir şey ters giderse devam etmesin.

Kendi hesabını kapatan geri açamasın, bu yolla başka bir bilgisini de değiştiremesin. Hem izin verileni
hem reddedileni test et.
```

## Kabul Kriterleri
- [ ] Emülatörde kayıt → Firestore'da `users/{uid}` doğru rol ile oluştu
- [x] Uygulama kapatılıp açılınca oturum korunuyor (2 Ocak 2027, telefonda)
- [ ] Console'dan `isActive: false` yapılınca kullanıcı otomatik çıkış yapıyor
- [x] Öğrenci `/admin/users` yazınca `/home`'a yönleniyor (widget testi)
- [x] T-AUTH-01..08 geçti, `flutter analyze` temiz

## Çalıştırma Kaydı
### Çalıştırma #1 (Bölüm 1)
- **Tarih:** 2026-12-25
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. `flutter test` → 92 test geçti, `flutter analyze` temiz. Ekran görüntüleri bilgisayarda üretilip
  kontrol edildi. Gerçek Firebase ile kayıt ve giriş **henüz denenmedi** (telefon bağlı değildi).
- **Oluşan dosyalar:** `lib/features/auth/` (data, domain, presentation), `lib/core/theme/brand_colors.dart`,
  `lib/core/widgets/app_logo.dart`, `app_snack_bar.dart`, `lib/core/utils/validators.dart`, `stream_extensions.dart`,
  `lib/core/di/firebase_emulators.dart`; testler `test/features/auth/` ve `test/core/utils/`
- **Prompt'tan sapmalar ve nedenleri:**
  - `changePassword` ve `deleteAccount` Bölüm 2'ye bırakıldı, 7 use case'in 5'i yazıldı.
  - `ForgotPasswordController` eklendi: şifre sıfırlamanın da "gönderiliyor" durumu var.
  - Kayıt sonrası yönlendirmeyi ekran değil `route_guard.dart` yapıyor: oturum açılınca kayıt ekranı kapandığı için
    ekrandan yönlendirmek güvenilir olmazdı.
  - Kaydedilmemiş değişiklik uyarısı (05 §3.2) giriş ve kayıt formlarına konmadı.
- **Karşılaşılan sorunlar (testler buldu):** form alanı 8 piksel taşıyordu; büyük yazıda `AppButton` metni taşıyordu;
  onay kutusunun dokunma efekti görünmüyordu. Üçü de düzeltildi.
- **Dokümanda yapılan güncellemeler:** `05` §2.1, §3, §7 (S02–S04); `modules/authentication.md` §4, §6
- **Açık soru (Bölüm 2):** `deleteAccount()` şifre almıyor, ama AUTH-R7 yeniden kimlik doğrulama istiyor; imzaya
  mevcut şifre eklenmeli. → Bölüm 2'de eklendi.

### Çalıştırma #2 (Bölüm 2)
- **Tarih:** 2026-12-25
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 104 Flutter testi ve 42 kural testi geçti, `flutter analyze` temiz. Telefonda **henüz denenmedi**.
  Yeni kural gerçek projeye **henüz yüklenmedi**; yüklenene kadar gerçek projede hesap silme "Bu işlem için
  yetkiniz yok." hatası verir.
- **Bulunan tutarsızlık:** AUTH-R7 kullanıcının `isActive`'i `false` yapmasını istiyordu, DB-06 ise yasaklıyordu.
  `firestore.rules`'a dar bir istisna eklendi (testler: EK-21, EK-22).
- **Dokümanda yapılan güncellemeler:** `04` DB-06, `05` S24, `06` §3 ve §6, `modules/authentication.md` §4 ve §10
- **Açık sorular:**
  - Tema seçimi uygulama kapanınca sıfırlanıyor. Kalıcı olması için `shared_preferences` paketi gerekir.
  - Şirket hesabını silince yayındaki ilanları açık kalıyor. Dokümanda bir kural yok. 10'da
    otomatik kapatma eklenmedi; bu ilanları kariyer merkezi yayından kaldırabilir (FR-POST-07).
