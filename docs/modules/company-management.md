# Modül 3 – Şirket Yönetimi (`features/company`)

## 1. Amaç ve Kapsam
Şirket yetkilisinin şirket profilini oluşturması ve güncellemesi; kariyer merkezinin şirketleri
onaylaması/reddetmesi; herkesin onaylı şirketin herkese açık sayfasını görmesi.

## 2. İlgili Gereksinimler
FR-COMP-01..05, FR-CAR-01..02, FR-NOT-03, FR-ADM-06

## 3. Veri
`companies`, `company_members` – `04` §3.10–3.11. Yan etki: `users.companyId`, `notifications`, `audit_logs`.

## 4. Klasör Yapısı ve Sınıflar
```
features/company/
├── data/
│   ├── datasources/company_remote_data_source.dart
│   ├── models/  company_model · company_member_model
│   └── repositories/company_repository_impl.dart
├── domain/
│   ├── entities/  company · company_status (enum)
│   ├── repositories/company_repository.dart
│   └── usecases/
│       ├── create_company_use_case.dart
│       ├── update_company_use_case.dart
│       ├── watch_my_company_use_case.dart
│       ├── get_company_by_id_use_case.dart
│       ├── watch_companies_by_status_use_case.dart   # kariyer merkezi
│       ├── approve_company_use_case.dart
│       └── reject_company_use_case.dart
└── presentation/
    ├── providers/  my_company_provider · company_approval_controller
    ├── screens/  company_profile_screen (S15) · company_public_screen (S08) · company_approvals_screen (S21)
    └── widgets/  company_status_banner · company_review_sheet
```

## 5. Ekranlar
S08 Şirket Sayfası, S15 Şirket Profili, S21 Şirket Onayları – `05` §7.

## 6. İş Kuralları ve Backend İşlemleri
| # | Kural |
|---|---|
| COMP-R1 | **Şirket oluşturma (tek batch):** `companies` (status `pending`, ownerId = uid) + `company_members/{companyId}_{uid}` (memberRole `owner`) + `users/{uid}.companyId`. |
| COMP-R2 | Bir kullanıcı yalnızca bir şirkete bağlı olabilir (`users.companyId` doluysa oluşturma engellenir). |
| COMP-R3 | Şirket `status`, `rejectionReason`, `reviewedBy`, `reviewedAt` alanlarını değiştiremez. |
| COMP-R4 | **Onay (tek batch):** `status = approved`, `reviewedBy`, `reviewedAt` + şirket sahibine bildirim + `audit_logs` (`company.approved`). |
| COMP-R5 | **Red (tek batch):** `status = rejected`, `rejectionReason` (zorunlu, ≥ 10 karakter) + bildirim + audit log. |
| COMP-R6 | Reddedilen şirket bilgilerini düzenleyip "Tekrar gönder" dediğinde `status` tekrar `pending` olur. *(Rules: şirket yalnızca `rejected → pending` geçişini yapabilir.)* |
| COMP-R7 | Şirket adı, sektör veya şehir değişirse şirkete ait ilanlardaki denormalize alanlar batch ile güncellenir (DB-10). |

## 7. Yetkilendirme
`06` §3 ve §6 `companies`, `company_members` blokları. Kariyer merkezi ve admin yalnızca onay alanlarını değiştirebilir.

## 8. Validasyon
| Alan | Kural |
|---|---|
| Şirket adı | 2–100 karakter |
| Vergi no | Tam 10 rakam |
| Web sitesi | Geçerli URL (opsiyonel) |
| Açıklama | 30–2000 karakter |
| Sektör, şehir, çalışan sayısı | Zorunlu seçim |
| Red gerekçesi | ≥ 10 karakter |

## 9. İlişkiler
- **Kullandığı:** `auth`, `system_data` (sektör, şehir), `notification`, `user_management` (audit log servisi).
- **Kullanan:** `posting` (onay kontrolü, şirket adı), `dashboard` (onay banner'ı), `report`.

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-COMP-01 | Şirket oluşturma → `status: pending`, member ve `users.companyId` yazılır | unit |
| T-COMP-02 | `companyId` dolu kullanıcı ikinci şirketi oluşturamaz | unit |
| T-COMP-03 | Gerekçesiz red → `ValidationFailure` | unit |
| T-COMP-04 | Onay → bildirim ve audit log aynı batch'te | unit (mock) |
| T-COMP-05 | Şirket kendi `status`'ünü `approved` yapamaz | rules (AT-18) |
| T-COMP-06 | Onaysız şirkette S15 "Onay bekleniyor" banner'ı görünür | widget |
