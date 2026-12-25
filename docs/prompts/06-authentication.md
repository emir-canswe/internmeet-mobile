# Prompt 06 – Kimlik Doğrulama Modülü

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
| 2 | Ayarlar'da şifre değiştirme, hesap silme, tema seçimi, uygulama sürümü | Başlanmadı |

## Prompt
```text
[Ortak Kurallar]

Giriş / kayıt modülünü yazalım: features/auth, klasör yapısı authentication.md §4'teki gibi olsun.

1. domain → AppUser entity, AuthRepository arayüzü (imzalar §4'tekiyle birebir aynı), 7 use case.
2. data → AuthRemoteDataSource (FirebaseAuth + Firestore), AppUserModel (fromFirestore/toFirestore),
   AuthRepositoryImpl. AUTH-R1'den R7'ye kadar bütün kurallar uygulansın, bütün hatalar
   firebase_error_mapper ile Failure'a dönsün.
3. presentation:
   - currentUserProvider (StreamProvider<AppUser?>), router'daki redirect bunu dinlesin.
   - SignInController ve SignUpController (AsyncNotifier).
   - S01, S02, S03, S04 ve S24 ekranları, 05 §7'de ne yazıyorsa o içerik ve butonlarla;
     validasyonlar §8'deki tablodan.
4. core/di/injection.dart'a kayıtları ekle, router'daki PlaceholderScreen'leri gerçek ekranlarla değiştir.
5. Kayıttan sonra öğrenci → /profile/cv, şirket → /company/profile'a gitsin (onlar şimdilik placeholder).
6. authentication.md §10'daki T-AUTH-01..08 testlerini de yaz.
```

### Tasarım prompt'u (Bölüm 1)
Kullanıcının isteği (25 Aralık 2026):
```text
Adım adım giriş, kayıt, şifre sıfırlama alanlarını görelim ve bunu prompt olarak da yaz.
Tasarımı iyi olsun, beyaz mavi renkler ağırlıkta olsun.
```
Aynı sonucu almak için kullanılacak ayrıntılı hali:
```text
[Ortak Kurallar]

Giriş, kayıt ve şifre sıfırlama ekranlarını beyaz–mavi tasarla.

1. Renkler: zemin beyaz, ana renk mavi (#1456D9), yardımcı yüzeyler çok açık mavi. Renkleri ekranlara
   yazma, core/theme'e koy. Uygulama açık temayla açılsın.
2. Üç ekran ortak bir AuthLayout kullansın: üstte koyu maviden maviye geçişli başlık alanı (logo,
   "InternMeet", ekran başlığı, kısa açıklama), altta üst köşeleri yuvarlak beyaz form alanı.
3. Giriş: e-posta, şifre (göster/gizle), "Şifremi unuttum", "Giriş Yap", "Kayıt ol",
   "Giriş yapmadan ilanlara göz at".
4. Kayıt: en üstte iki büyük kart (Öğrenciyim / Şirketim), önceden seçili gelmesin. Sonra ad soyad, e-posta,
   şifre, şifre tekrar, kişisel veri onayı ve "Verilerim nasıl kullanılıyor?" açıklaması.
5. Şifre sıfırlama: e-posta ve "Bağlantı Gönder". Gönderince aynı ekranda sonuç göster; hesabın var olup
   olmadığını söyleme.
6. Hatalar alanın altında, sunucu hataları SnackBar'da. İşlem sürerken buton dönen simge göstersin.
7. Telefonun geri tuşu kayıt ve sıfırlamadan girişe, girişten ilanlara dönsün.
8. 360 dp telefonda büyük yazıyla ve tablette taşma olmasın, testini yaz.
```

## Kabul Kriterleri
- [ ] Emülatörde kayıt → Firestore'da `users/{uid}` doğru rol ile oluştu
- [ ] Uygulama kapatılıp açılınca oturum korunuyor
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
  mevcut şifre eklenmeli.
