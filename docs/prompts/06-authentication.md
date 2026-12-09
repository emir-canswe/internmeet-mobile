# Prompt 06 – Kimlik Doğrulama Modülü

## Amaç
Kayıt, giriş, çıkış, oturum yönetimi, şifre işlemleri ve ayarlar ekranı. Uygulama genelinde
`currentUserProvider`'ı sağlar.

## Bağlam
- `docs/modules/authentication.md` (tamamı)
- `docs/06-authentication-authorization.md` §1, §4
- `docs/05-ui-ux-guidelines.md` §3, §7 (S01–S04, S24)
- `lib/core/` (router, widgets, errors, constants)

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

## Kabul Kriterleri
- [ ] Emülatörde kayıt → Firestore'da `users/{uid}` doğru rol ile oluştu
- [ ] Uygulama kapatılıp açılınca oturum korunuyor
- [ ] Console'dan `isActive: false` yapılınca kullanıcı otomatik çıkış yapıyor
- [ ] Öğrenci `/admin/users` yazınca `/home`'a yönleniyor
- [ ] T-AUTH-01..08 geçti, `flutter analyze` temiz

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
