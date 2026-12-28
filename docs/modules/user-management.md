# Modül 10 – Kullanıcı Yönetimi ve İşlem Kayıtları (`features/user_management`)

## 1. Amaç ve Kapsam
Admin'in kullanıcıları listelemesi, araması, rollerini değiştirmesi, hesapları pasifleştirmesi/aktifleştirmesi;
kritik işlemlerin `audit_logs`'a yazılması ve görüntülenmesi.

## 2. İlgili Gereksinimler
FR-ADM-01..03, FR-ADM-06, FR-ADM-07, FR-AUTH-08

## 3. Veri
`users` (`04` §3.1), `audit_logs` (`04` §3.22).

## 4. Klasör Yapısı ve Sınıflar
```
features/user_management/
├── data/   datasources/  user_admin_remote_data_source · audit_log_remote_data_source
│           models/audit_log_model · repositories/  user_admin_repository_impl · audit_log_repository_impl
├── domain/
│   ├── entities/  audit_log · audit_action · user_filter · user_change_actor (işlemi yapan)
│   ├── repositories/  user_admin_repository · audit_log_repository
│   ├── services/  user_change_guard (USR-R3 ve USR-R5 kontrolü)
│   └── usecases/  search_users · get_user_by_id · change_user_role · set_user_active · watch_audit_logs
└── presentation/
    ├── providers/  user_management_providers · user_list_controller · user_action_controller
    │              audit_logs_provider
    ├── screens/  user_management_screen (S25) · audit_logs_screen (S28)
    └── widgets/  user_tile · user_action_sheet · audit_log_tile
```
`AuditLogRepository.addToBatch(batch, log)` diğer modüller (şirket onayı, ilan kaldırma) tarafından da kullanılır.

## 5. Ekranlar
S25, S28 – `05` §7.

## 6. İş Kuralları
| # | Kural |
|---|---|
| USR-R1 | Rol değişikliği (batch): `users.role` + `audit_logs` (`user.role_changed`, details: oldRole, newRole). |
| USR-R2 | Pasifleştirme (batch): `users.isActive = false` + audit log (`user.deactivated`). Kullanıcı açık oturumdaysa `auth` modülü onu otomatik çıkarır (AUTH-R5). |
| USR-R3 | Admin kendi rolünü ve aktifliğini değiştiremez (UI'da gizli + use case kontrolü). |
| USR-R4 | `company` rolündeki kullanıcının rolü değiştirilirse uyarı: "Kullanıcının şirket bağlantısı korunur ancak şirket işlemleri yapamaz." |
| USR-R5 | Sistemde en az 1 aktif admin kalmalı; son admin'in rolü değiştirilemez, hesabı pasifleştirilemez. Aktif admin sayısı `count()` ile alınır. |
| USR-R6 | Arama: e-posta önek araması (`>=` / `<` aralık sorgusu) + rol filtresi; 20'şer sayfalama. |

## 7. Yetkilendirme
Yalnızca `admin` (route + rules). Audit log: create admin/career_center, read admin, update/delete hiç kimse.

## 8. Validasyon ve Hata
Rol değiştirme ve pasifleştirme `ConfirmDialog` ile onaylanır. USR-R3 / R5 ihlali → `ValidationFailure` mesajı.

## 9. İlişkiler
- **Kullandığı:** `auth`, `role_management` (rol listesi).
- **Kullanan:** `company` ve `posting` (audit log yazımı).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-USR-01 | Admin kendi rolünü değiştirmeye çalışır → `ValidationFailure` | unit |
| T-USR-02 | Son admin'in rolü değiştirilir → `ValidationFailure` | unit |
| T-USR-03 | Rol değişikliği audit log ile aynı batch'te yazılır | unit (mock) |
| T-USR-04 | Admin audit log siler → reddedilir | rules (AT-19) |
| T-USR-05 | Öğrenci `/admin/users`'a erişemez | widget |
