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
│   ├── datasources/company_remote_data_source.dart   # yalnızca okuma; yazmalar BatchWriter ile
│   ├── models/company_model.dart                     # companies + company_members alanları
│   └── repositories/company_repository_impl.dart     # COMP-R1..R7
├── domain/
│   ├── entities/  company · company_info (şirketin girdiği alanlar) · company_status (enum) · company_review (karar)
│   ├── repositories/company_repository.dart
│   ├── services/company_validators.dart              # §8
│   └── usecases/
│       ├── create_company_use_case.dart
│       ├── update_company_use_case.dart
│       ├── watch_my_company_use_case.dart
│       ├── get_company_by_id_use_case.dart
│       ├── watch_companies_by_status_use_case.dart   # kariyer merkezi
│       ├── approve_company_use_case.dart
│       └── reject_company_use_case.dart
└── presentation/
    ├── providers/  company_providers (myCompanyProvider ...) · company_form_controller · company_approval_controller
    ├── screens/  company_profile_screen (S15) · company_public_screen (S08) · company_approvals_screen (S21)
    └── widgets/  company_status_banner · company_review_sheet · company_form · company_details · company_header
                  company_list_tab
```

## 5. Ekranlar
S08 Şirket Sayfası, S15 Şirket Profili, S21 Şirket Onayları – `05` §7.

## 6. İş Kuralları ve Backend İşlemleri
| # | Kural |
|---|---|
| COMP-R1 | **Şirket oluşturma (tek batch):** `companies` (status `pending`, ownerId = uid) + `company_members/{companyId}_{uid}` (memberRole `owner`) + `users/{uid}.companyId`. |
| COMP-R2 | Bir kullanıcı yalnızca bir şirkete bağlı olabilir (`users.companyId` doluysa oluşturma engellenir). |
| COMP-R3 | Şirket `status`, `rejectionReason`, `reviewedBy`, `reviewedAt` alanlarını değiştiremez. Form yalnızca `CompanyInfo` gönderir; bu alanlar onda yoktur. |
| COMP-R4 | **Onay (tek batch):** `status = approved`, `reviewedBy`, `reviewedAt` + şirket sahibine bildirim + `audit_logs` (`company.approved`). Yazmadan önce şirketin hâlâ `pending` olduğu kontrol edilir. |
| COMP-R5 | **Red (tek batch):** `status = rejected`, `rejectionReason` (zorunlu, ≥ 10 karakter) + bildirim + audit log. |
| COMP-R6 | Reddedilen şirket bilgilerini düzenleyip "Tekrar gönder" dediğinde `status` tekrar `pending` olur. *(Rules: şirket yalnızca `rejected → pending` geçişini yapabilir.)* |
| COMP-R7 | Şirket adı değişirse bütün ilanlardaki `companyName` ve arama kelimeleri (`searchKeywords`) batch ile güncellenir (DB-10). İlanın kendi sektörü ve şehri vardır; bunlar yalnızca şirketin **eski değerini** taşıyan ilanlarda değişir. |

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
| Adres | 5–200 karakter |
| Yetkilinin unvanı (yalnızca ilk kayıtta) | 2–60 karakter |
| Red gerekçesi | 10–1000 karakter |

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
