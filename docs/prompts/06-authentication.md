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

Görev: features/auth modülünü authentication.md §4'teki klasör yapısıyla eksiksiz yaz.

1. domain: AppUser entity, AuthRepository arayüzü (§4'teki imzalarla birebir), 7 use case.
2. data: AuthRemoteDataSource (FirebaseAuth + FirebaseFirestore), AppUserModel (fromFirestore/toFirestore),
   AuthRepositoryImpl – AUTH-R1..R7 kurallarını uygula; tüm hataları firebase_error_mapper ile Failure'a çevir.
3. presentation:
   - currentUserProvider (StreamProvider<AppUser?>) – router redirect bu provider'ı dinlesin.
   - SignInController, SignUpController (AsyncNotifier).
   - Ekranlar S01, S02, S03, S04, S24 – 05 §7'deki içerik ve aksiyonlarla; §8 validasyon tablosu.
4. core/di/injection.dart'a kayıtları ekle; router'daki PlaceholderScreen'leri bu ekranlarla değiştir.
5. Kayıt sonrası yönlendirme: student → /profile/cv, company → /company/profile (henüz placeholder).
6. Testler: authentication.md §10'daki T-AUTH-01..08.
```

## Kabul Kriterleri
- [ ] Emülatörde kayıt → Firestore'da `users/{uid}` doğru rol ile oluştu
- [ ] Uygulama kapatılıp açılınca oturum korunuyor
- [ ] Console'dan `isActive: false` yapılınca kullanıcı otomatik çıkış yapıyor
- [ ] Öğrenci `/admin/users` yazınca `/home`'a yönleniyor
- [ ] T-AUTH-01..08 geçti, `flutter analyze` temiz

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
