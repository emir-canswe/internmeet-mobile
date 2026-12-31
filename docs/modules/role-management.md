# Modül 11 – Rol ve Yetki Yönetimi (`features/role_management`)

## 1. Amaç ve Kapsam
Rol ve yetki tanımlarının merkezi olarak `roles` ve `permissions` koleksiyonlarında tutulması;
istemcinin yetki kontrolünü bu merkezi yapıdan yapması; admin'in rollerin yetkilerini görüntüleyip güncellemesi.

## 2. İlgili Gereksinimler
FR-ADM-04, hoca kriteri: "Rol ve yetki yönetiminin merkezi bir yapı üzerinden gerçekleştirilmesi"

## 3. Veri
`roles` (`04` §3.2), `permissions` (`04` §3.3).

## 4. Klasör Yapısı ve Sınıflar
```
core/
├── constants/app_role.dart                  # enum AppRole { admin, careerCenter, company, student, guest }
├── constants/permission.dart                # enum Permission { postingCreate, postingRead, ... } – ID'ler 04 §3.3 ile aynı
├── services/permission_service.dart         # can(Permission) → bool
└── widgets/role_gate.dart

features/role_management/
├── data/   datasources/role_remote_data_source · models/  role_model · permission_model · repositories/role_repository_impl
├── domain/
│   ├── entities/  role_definition · permission_definition
│   ├── repositories/role_repository.dart
│   └── usecases/  watch_roles · watch_role_permissions · watch_permissions · update_role_permission
└── presentation/
    ├── providers/  role_providers · role_action_controller
    │              role_permissions_provider (giriş yapan kullanıcının yetki kümesi)
    ├── screens/role_management_screen.dart (S26)
    └── widgets/permission_matrix_table
```

## 5. Ekran
S26 – rol listesi + modül × işlem checkbox tablosu.

## 6. İş Kuralları
| # | Kural |
|---|---|
| ROLE-R1 | Giriş sonrası kullanıcının rol dokümanı okunur, `permissionIds` bir `Set<Permission>` olarak `role_permissions_provider`'da tutulur. |
| ROLE-R2 | `PermissionService.can(p)` bu kümeyi kontrol eder; `RoleGate` ve router bu servisi kullanır. |
| ROLE-R3 | `roles` okunamazsa (ağ hatası) güvenli varsayılan: yalnızca rolün **kod içi varsayılan** yetkileri (`06` §3 ile aynı). |
| ROLE-R4 | Sistem rolleri (`isSystem: true`) silinemez; admin rolünden `role.update` ve `user.update` yetkileri kaldırılamaz (kilitlenmeyi önler). |
| ROLE-R5 | Yetki değişikliği `audit_logs`'a yazılır (aynı batch, `role.permission_changed`). |

> **Not:** Backend kuralları (`firestore.rules`) güvenlik için rolleri doğrudan kontrol eder;
> `roles` koleksiyonu istemcide **hangi ekran/butonun görüneceğini** yönetir. Bu ayrım, admin yanlışlıkla
> bir yetkiyi açsa bile backend kurallarının veriyi korumaya devam etmesini sağlar.

## 7. Yetkilendirme
Okuma: giriş yapmış herkes (kendi yetkilerini bilmek için). Yazma: yalnızca admin.

## 8. Validasyon ve Hata Yönetimi
- Kilitli yetki kaldırılmak istenirse → "Bu yetki admin rolünden kaldırılamaz." (ROLE-R4). Kutu ekranda da kilitlidir.
- Kayıt başarısızsa hata mesajı gösterilir, kutu eski halinde kalır.
- `roles` okunamazsa uygulama durmaz; kod içindeki varsayılan yetkiler kullanılır (ROLE-R3).

## 9. İlişkiler
`auth` (kullanıcının rolü), `user_management` (rol listesi), tüm ekranlar (`RoleGate`).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-ROLE-01 | Öğrenci için `can(postingCreate)` → false, `can(applicationCreate)` → true | unit |
| T-ROLE-02 | `RoleGate` yetki yoksa çocuk widget'ı render etmez | widget |
| T-ROLE-03 | Admin rolünden `role.update` kaldırma → `ValidationFailure` | unit |
| T-ROLE-04 | `roles` okunamazsa kod içi varsayılan yetkiler kullanılır | unit |
