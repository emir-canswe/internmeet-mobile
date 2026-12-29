# Modül 5 – Başvurular (`features/application`)

## 1. Amaç ve Kapsam
Öğrencinin ilana başvurması, başvurularını takip etmesi ve geri çekmesi; şirketin gelen başvuruları
listeleyip durumlarını yönetmesi; her durum değişikliğinin geçmişe yazılması ve kontenjanın korunması.
**Projenin en kritik modülüdür** – kontenjan ve durum kuralları burada uygulanır.

## 2. İlgili Gereksinimler
FR-APP-01..09, FR-CAR-03, FR-CV-08, FR-NOT-01, FR-NOT-02, FR-POST-05

## 3. Veri
`applications`, `applications/{id}/status_history` – `04` §3.13–3.14.
Yan etki: `internship_postings.applicationCount / acceptedCount / status`, `student_profiles.visibleToCompanyIds`, `notifications`.

## 4. Klasör Yapısı ve Sınıflar
```
features/application/
├── data/
│   ├── datasources/application_remote_data_source.dart
│   ├── models/  application_model · status_history_model
│   └── repositories/application_repository_impl.dart
├── domain/
│   ├── entities/  application · application_status (enum) · status_history_entry · application_detail · application_draft
│   ├── repositories/application_repository.dart
│   ├── services/application_status_policy.dart      # izin verilen geçişler – saf Dart
│   ├── services/application_validators.dart         # ön yazı ve red gerekçesi
│   └── usecases/
│       ├── apply_to_posting_use_case.dart
│       ├── withdraw_application_use_case.dart
│       ├── watch_my_applications_use_case.dart
│       ├── watch_company_applications_use_case.dart  # şirket, ilana göre
│       ├── watch_all_applications_use_case.dart      # kariyer merkezi ve admin, yalnızca okuma
│       ├── watch_application_detail_use_case.dart     # + status_history, canlı
│       └── change_application_status_use_case.dart   # reviewing / interview / accepted / rejected
└── presentation/
    ├── providers/  application_providers (listeler, detay) · application_action_controller (başvur, geri çek, karar ver)
    ├── screens/  my_applications_screen (S11) · application_detail_screen (S12) · company_applications_screen (S18) · applicant_detail_screen (S19; `.readOnly` ile S30) · all_applications_screen (S29)
    └── widgets/  application_card · application_filter_list (S18, S29) · status_timeline · status_action_bar · cover_letter_sheet · rejection_sheet · apply_button (S07) · application_section
```

## 5. Ekranlar
S11, S12, S18, S19, S29, S30 – `05` §7.

## 6. İş Kuralları ve Backend İşlemleri

### 6.1 Başvuru Yapma – `apply_to_posting_use_case` (tek transaction, DB-03)
Ön kontroller (istemci, kullanıcıya anlamlı mesaj için):
1. `isCvComplete == true` değilse → `ValidationFailure("Başvurmak için CV'nizi tamamlayın.")`
2. `posting.isOpenForApplication == false` → `ValidationFailure("Bu ilan başvuruya kapalı.")`
3. Öğrencinin bu ilana başvurusu varsa (sorguyla bakılır; kurallar olmayan dokümanı okutmaz) → `ValidationFailure("Bu ilana zaten başvurdunuz.")`

Transaction önce ilanı yeniden okur; ilan bu arada kapandıysa ya da dolduysa hiçbir şey yazılmaz.
| # | Yazma |
|---|---|
| 1 | `applications/{postingId}_{uid}` oluştur (`status: pending`, denormalize alanlar) |
| 2 | `status_history` ilk kayıt (`fromStatus: null`, `toStatus: pending`, `changedByRole: student`) |
| 3 | `internship_postings.applicationCount` → `FieldValue.increment(1)` |
| 4 | `student_profiles.visibleToCompanyIds` → `FieldValue.arrayUnion([companyId])` |
| 5 | Şirket sahibine bildirim (`new_application`) |

### 6.2 Durum Değiştirme – `change_application_status_use_case` (DB-04, DB-05)
- Geçiş `application_status_policy.canCompanyChange(from, to)` ile doğrulanır (`06` §3.1).
- `rejected` için not (gerekçe) zorunlu.
- Tek transaction: başvuru `status` + `status_history` kaydı + öğrenciye bildirim (`application_status`).
- Başvurunun durumu ekrandakinden farklıysa (ör. öğrenci bu arada geri çekti) işlem yapılmaz.

### 6.3 Kabul Etme – **Transaction** (DB-02, FR-APP-07)
```
runTransaction:
  posting = tx.get(postingRef)
  if posting.acceptedCount >= posting.quota → throw ValidationFailure("Kontenjan dolu.")
  tx.update(applicationRef, status: accepted)
  tx.set(historyRef, ...)
  tx.update(postingRef, acceptedCount: +1,
            ve acceptedCount + 1 == quota ise status: closed, closedReason: quota_full
            + companies.activePostingCount: -1 (POST-R3))
  tx.set(notificationRef, ...)
```

### 6.4 Geri Çekme – `withdraw_application_use_case`
- Yalnızca `pending`, `reviewing`, `interview` durumlarında. Tek transaction: `status: withdrawn` + history + şirkete bildirim.
- Varsa planlanmış mülakat `cancelled` yapılır.

| # | Ek kural |
|---|---|
| APP-R1 | `accepted`, `rejected`, `withdrawn` son durumlardır; hiçbir aksiyon gösterilmez. |
| APP-R2 | Öğrenci "Devam Eden" sekmesi = pending, reviewing, interview; "Sonuçlanan" = diğerleri. |
| APP-R3 | Başvuru doküman ID'si her zaman `{postingId}_{studentId}` formatında üretilir (tek yardımcı fonksiyon). |

## 7. Yetkilendirme
`06` §3, §3.1 ve §6 `applications` bloğu. Kurallar istemci kontrollerini backend'de tekrar uygular.

## 8. Validasyon ve Hata Mesajları
| Durum | Mesaj |
|---|---|
| Ön yazı > 1000 karakter | "Ön yazı en fazla 1000 karakter olabilir." |
| Red gerekçesi boş | "Reddetme gerekçesi girin." |
| Transaction'da kontenjan dolu | "Kontenjan dolu. Başvuru kabul edilemez." |
| `permission-denied` | "Bu işlem için yetkiniz yok." |

## 9. İlişkiler
- **Kullandığı:** `auth`, `student_cv` (isCvComplete, CV görüntüleme), `posting` (ilan, sayaçlar), `notification`.
- **Kullanan:** `interview` (yalnızca `interview` durumundaki başvuruya), `dashboard`, `report`.

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-APP-01 | `application_status_policy`: pending→accepted false, reviewing→accepted true, accepted→rejected false | unit |
| T-APP-02 | CV eksikken başvuru → `ValidationFailure` | unit (mock) |
| T-APP-03 | Aynı ilana ikinci başvuru → "Bu ilana zaten başvurdunuz." | unit |
| T-APP-04 | Kontenjan 1, 1 kabul var → ikinci kabul `ValidationFailure` | unit (mock transaction) |
| T-APP-05 | Son kontenjan kabul edilince ilan `closed / quota_full` olur | unit |
| T-APP-06 | Geri çekme `accepted` başvuruda → `ValidationFailure` | unit |
| T-APP-07 | Başvurularım boşken EmptyView + "İlanlara göz at" | widget |
| T-APP-08 | S19'da `pending` başvuruda yalnızca "İncelemeye al" ve "Reddet" görünür | widget |
| T-APP-09 | Rules: AT-07, AT-08, AT-09, AT-10, AT-12, AT-13, AT-14, AT-15 | rules |
