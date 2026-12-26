# Modül 4 – Staj İlanları, Arama ve Kayıtlı İlanlar (`features/posting`)

## 1. Amaç ve Kapsam
Şirketlerin kontenjanlı staj ilanı oluşturup yönetmesi; herkesin yayındaki ilanları arayıp
filtreleyerek görüntülemesi; öğrencilerin ilanları kaydetmesi; kariyer merkezinin uygunsuz ilanı kaldırması.

## 2. İlgili Gereksinimler
FR-POST-01..07, FR-SRCH-01..04, FR-SAVE-01..02, FR-ADM-06, NFR-05

## 3. Veri
`internship_postings` (`04` §3.12), `users/{uid}/saved_postings` (`04` §3.16). Yan etki: `companies.activePostingCount`, `audit_logs`.

## 4. Klasör Yapısı ve Sınıflar
```
features/posting/
├── data/
│   ├── datasources/  posting_remote_data_source · saved_posting_remote_data_source   # yalnızca okuma
│   ├── models/  posting_model · saved_posting_model
│   └── repositories/  posting_repository_impl · saved_posting_repository_impl
├── domain/
│   ├── entities/  posting · posting_info (formda girilen alanlar) · posting_filter · posting_page (sayfa + cursor)
│   │              saved_posting · work_mode · internship_type · posting_status (enum'lar)
│   ├── repositories/  posting_repository · saved_posting_repository
│   ├── services/posting_validators.dart              # §8
│   └── usecases/
│       ├── get_published_postings_use_case.dart      # filtre + sayfalama (cursor)
│       ├── get_posting_by_id_use_case.dart
│       ├── get_company_published_postings_use_case.dart   # S08
│       ├── watch_company_postings_use_case.dart
│       ├── create_posting_use_case.dart
│       ├── update_posting_use_case.dart
│       ├── change_posting_status_use_case.dart       # yayınla / kapat
│       ├── delete_posting_use_case.dart
│       ├── remove_posting_by_career_center_use_case.dart
│       ├── toggle_saved_posting_use_case.dart
│       └── watch_saved_postings_use_case.dart
└── presentation/
    ├── providers/  posting_providers · posting_list_controller (filtre + sayfalama) · posting_form_controller
    │               posting_action_controller (yayınla, kapat, sil, kaldır) · saved_postings_provider
    ├── screens/  posting_list_screen (S06) · posting_detail_screen (S07) · saved_postings_screen (S13) · company_postings_screen (S16) · posting_form_screen (S17)
    └── widgets/  posting_card · posting_details · posting_form · posting_filter_sheet · posting_action_bar (role göre)
                  apply_button (duruma göre) · posting_actions · company_posting_card · company_postings_section (S08)
                  save_posting_button · posting_tag
```

## 5. Ekranlar
S06, S07, S13, S16, S17 – `05` §7.

## 6. İş Kuralları ve Backend İşlemleri
| # | Kural |
|---|---|
| POST-R1 | Yeni ilan `acceptedCount = 0`, `applicationCount = 0` ile oluşur. |
| POST-R2 | `published` yapılabilmesi için şirket `approved` olmalı (DB-08). Onaysızsa yalnızca `draft`. |
| POST-R3 | Yayınlama: `status = published`, `publishedAt` + `companies.activePostingCount + 1` (batch). Kapatma: `-1`. |
| POST-R4 | `searchKeywords` her oluşturma/güncellemede `SearchKeywordBuilder` ile yeniden üretilir (Türkçe karakterler küçük harfe: İ→i, I→ı). Şirket adı değişince şirket modülü de kullandığı için `core/utils/` içindedir. |
| POST-R5 | **Başvuruya açık mı?** `status == published && acceptedCount < quota && deadline > now`. Hesap `Posting.isOpenForApplication` getter'ında (tek yer). |
| POST-R6 | Kontenjan dolduğunda (`acceptedCount == quota`) kabul işlemiyle aynı transaction'da `status = closed`, `closedReason = quota_full` (bkz. `application.md`). |
| POST-R7 | Son tarihi geçen ilanlar okunduktan sonra listeden elenir (sorguya eklemek yeni bir bileşik indeks gerektirir); şirket listesinde "Süresi doldu" etiketi alır. |
| POST-R8 | Düzenlemede `quota`, mevcut `acceptedCount`'tan küçük yapılamaz. |
| POST-R9 | Silme yalnızca `applicationCount == 0` iken; aksi halde yalnızca kapatma. |
| POST-R10 | Kariyer merkezi kaldırma: `status = closed`, `closedReason = by_career_center` + şirkete bildirim + audit log (`posting.removed`). Şirket bu ilanı yeniden yayınlayamaz (kural da engeller). |
| POST-R11 | Arama: tek kelime `array-contains`; filtreler `where` ile; sayfalama `startAfterDocument` ile 20'şer. Staj türü ve ikinci arama kelimesi okunduktan sonra elenir; sayfa dolana ya da ilan bitene kadar okunur. Arama tam kelimeyledir: "flut" yazınca "Flutter" bulunmaz. |
| POST-R12 | Kayıtlı ilan: doküman ID = `postingId`; tekrar dokunma kaldırır (toggle). |

## 7. Yetkilendirme
`06` §3 ve §6 `internship_postings`, `saved_postings` blokları. Misafir sorgusu her zaman `status == published` filtresi içerir.

## 8. Validasyon
| Alan | Kural |
|---|---|
| Başlık | 5–100 karakter |
| Açıklama | 50–3000 karakter |
| Süre | 2–52 hafta |
| Kontenjan | 1–100, ≥ `acceptedCount` |
| Son başvuru tarihi | Bugünden sonra, en fazla 6 ay ileri; seçilen günün sonuna kadar geçerli. Yayındaki ilanın dolmamış tarihi aynen kalabilir |
| Sektör, şehir, çalışma şekli, staj türü | Zorunlu |

## 9. İlişkiler
- **Kullandığı:** `company` (onay, şirket adı), `system_data` (sektör, şehir, yetenek), `notification`.
- **Kullanan:** `application` (ilan bilgisi, sayaçlar), `dashboard`, `report`.

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-POST-01 | `isOpenForApplication`: kontenjan dolu → false; süre geçmiş → false; taslak → false | unit |
| T-POST-02 | `search_keyword_builder("Flutter Stajyeri", "İnci Yazılım")` → `[flutter, stajyeri, inci, yazılım]` | unit |
| T-POST-03 | Kontenjanı `acceptedCount`'tan küçük yapma → `ValidationFailure` | unit |
| T-POST-04 | Başvurusu olan ilanı silme → `ValidationFailure` | unit |
| T-POST-05 | Onaysız şirket yayınlama → `PermissionFailure` | rules (AT-05) |
| T-POST-06 | Liste boşken EmptyView + "Filtreleri temizle" | widget |
| T-POST-07 | Kayıtlı ilan toggle iki kez → kayıt yok | unit |
