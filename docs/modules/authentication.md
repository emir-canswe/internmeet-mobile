# Modül 1 – Kimlik Doğrulama (`features/auth`)

## 1. Amaç ve Kapsam
Kullanıcının kayıt olması, giriş/çıkış yapması, oturumunun korunması, şifre işlemleri ve
uygulama genelinde "giriş yapmış kullanıcı + rolü" bilgisinin sağlanması. Diğer tüm modüller
kullanıcı ve rol bilgisini bu modülden alır.

## 2. İlgili Gereksinimler
FR-AUTH-01..08, FR-SET-01..03, NFR-01, NFR-06, NFR-07

## 3. Veri
- Firebase Authentication (e-posta/şifre)
- `users` koleksiyonu – alanlar `04-database-design.md` §3.1

## 4. Klasör Yapısı ve Sınıflar
```
features/auth/
├── data/
│   ├── datasources/auth_remote_data_source.dart      # FirebaseAuth + /users
│   ├── models/app_user_model.dart                    # fromFirestore / toFirestore
│   └── repositories/auth_repository_impl.dart
├── domain/
│   ├── entities/app_user.dart                        # uid, email, fullName, role(AppRole), isActive, companyId
│   ├── repositories/auth_repository.dart             # soyut arayüz
│   └── usecases/
│       ├── sign_in_use_case.dart
│       ├── sign_up_use_case.dart
│       ├── sign_out_use_case.dart
│       ├── send_password_reset_use_case.dart
│       ├── change_password_use_case.dart
│       ├── delete_account_use_case.dart
│       └── watch_current_user_use_case.dart          # Stream<AppUser?>
└── presentation/
    ├── providers/
    │   ├── current_user_provider.dart                # StreamProvider<AppUser?>
    │   ├── auth_use_case_providers.dart              # get_it'teki use case'leri Riverpod'a açar
    │   ├── sign_in_controller.dart                   # AsyncNotifier
    │   ├── sign_up_controller.dart
    │   ├── forgot_password_controller.dart
    │   ├── change_password_controller.dart
    │   └── delete_account_controller.dart
    ├── screens/  splash_screen · login_screen · register_screen · forgot_password_screen · settings_screen
    └── widgets/  auth_layout · auth_switch_link · role_selector · kvkk_consent_field
                  account_form_sheet · change_password_sheet · delete_account_sheet
```

`AuthRepository` arayüzü:
```dart
abstract interface class AuthRepository {
  Stream<AppUser?> watchCurrentUser();
  Future<Result<AppUser>> signIn({required String email, required String password});
  Future<Result<AppUser>> signUp({required String fullName, required String email,
                                  required String password, required AppRole role});
  Future<Result<void>> signOut();
  Future<Result<void>> sendPasswordReset(String email);
  Future<Result<void>> changePassword({required String current, required String newPassword});
  Future<Result<void>> deleteAccount({required String password});  // AUTH-R7: yeniden doğrulama
}
```

## 5. Ekranlar
S01 Splash, S02 Giriş, S03 Kayıt, S04 Şifremi Unuttum, S24 Ayarlar – detaylar `05` §7.

## 6. İş Kuralları ve Backend İşlemleri
| # | Kural |
|---|---|
| AUTH-R1 | Kayıtta rol yalnızca `student` veya `company` olabilir (UI'da yalnızca bu iki kart; rules DB-07). |
| AUTH-R2 | `signUp`: Auth hesabı oluşturulur → `/users/{uid}` yazılır. `users` yazılamazsa Auth hesabı `delete()` edilir ve `ServerFailure` döner. |
| AUTH-R3 | `signIn`: `/users/{uid}` yoksa veya `isActive == false` ise `signOut` yapılır ve `AuthFailure` döner. |
| AUTH-R4 | Başarılı girişte `lastLoginAt` sunucu zamanı ile güncellenir. |
| AUTH-R5 | `watchCurrentUser`: `authStateChanges` + `/users/{uid}` snapshot birleştirilir; doküman `isActive: false` olursa otomatik çıkış. |
| AUTH-R6 | E-posta kaydedilmeden önce `trim().toLowerCase()` yapılır. |
| AUTH-R7 | Hesap silme: önce yeniden kimlik doğrulama; `users.isActive = false` yapılır, sonra Auth hesabı silinir (geçmiş başvurular bozulmaz). |
| AUTH-R8 | Kayıt biter bitmez oturum açılır; öğrenciyi S09'a, şirketi S15'e `route_guard.dart` yönlendirir. |

## 7. Yetkilendirme
- Route guard (`core/router/app_router.dart`) `currentUserProvider`'ı dinler; `06` §4 matrisini uygular.
- Rules: `06` §6 `users` bloğu.

## 8. Validasyon
| Alan | Kural | Mesaj |
|---|---|---|
| Ad soyad | 2–60 karakter | "Ad soyad 2-60 karakter olmalıdır." |
| E-posta | Geçerli format | "Geçerli bir e-posta adresi girin." |
| Şifre | ≥ 8 karakter, en az 1 harf + 1 rakam | "Şifre en az 8 karakter, harf ve rakam içermelidir." |
| Şifre tekrar | Şifre ile aynı | "Şifreler eşleşmiyor." |
| KVKK | İşaretli | "Devam etmek için onay vermelisiniz." |

Firebase hata kodu eşlemesi: `06` §1.6 → `core/errors/firebase_error_mapper.dart`.

## 9. İlişkiler
- **Sağladığı:** `currentUserProvider` → tüm modüller; `AppRole` → router, `RoleGate`, `PermissionService`.
- **Yönlendirdiği:** kayıt sonrası öğrenci → `student_cv` (S09), şirket → `company` (S15).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-AUTH-01 | Geçerli bilgilerle kayıt → `users` dokümanı doğru rol ile oluşur | unit (mock repo) |
| T-AUTH-02 | `users` yazımı başarısız → Auth hesabı silinir, `ServerFailure` döner | unit |
| T-AUTH-03 | Pasif kullanıcı girişi → `AuthFailure("Hesabınız pasifleştirilmiş")` | unit |
| T-AUTH-04 | Hatalı şifre → "E-posta veya şifre hatalı." mesajı | unit (mapper) |
| T-AUTH-05 | Şifre validasyonu: "abc12" geçersiz, "abcdefg1" geçerli | unit |
| T-AUTH-06 | Giriş yapmamış kullanıcı `/home`'a gider → `/login`'e yönlenir | widget |
| T-AUTH-07 | Öğrenci `/admin/users`'a gider → `/home`'a yönlenir | widget |
| T-AUTH-08 | Login ekranında boş form gönderilir → alan hataları görünür | widget |
| T-AUTH-09 | Şifre değiştirme: mevcut şifre hatalı → "Mevcut şifreniz hatalı.", şifre değişmez | unit + widget |
| T-AUTH-10 | Hesap silme sırası: şifre → `isActive: false` → Auth hesabı; bir adım başarısızsa sonraki çalışmaz | unit |
| T-AUTH-11 | Hesap silme onaysız çalışmaz; silince giriş ekranı açılır; admin ve kariyer merkezinde görünmez | widget |
