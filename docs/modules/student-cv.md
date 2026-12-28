# Modül 2 – Öğrenci Dijital CV (`features/student_cv`)

## 1. Amaç ve Kapsam
Öğrencinin form tabanlı dijital CV'sini oluşturması ve yönetmesi; şirketlerin yalnızca kendilerine
başvuran öğrencinin CV'sini salt okunur görüntülemesi. PDF yükleme kapsam dışıdır.

## 2. İlgili Gereksinimler
FR-CV-01..09, NFR-03, NFR-06

## 3. Veri
`student_profiles`, `educations`, `experiences`, `student_skills`, `certificates`, `student_languages`
– alanlar `04` §3.4–3.9. Sabit veri: `cities`, `universities`, `skills`.

## 4. Klasör Yapısı ve Sınıflar
```
features/student_cv/
├── data/
│   ├── datasources/cv_remote_data_source.dart
│   ├── models/cv_models.dart                        # altı doküman türünün dönüşümleri
│   └── repositories/cv_repository_impl.dart
├── domain/
│   ├── entities/  student_profile · cv_item (ortak üst sınıf) · education · experience · student_skill
│   │              certificate · student_language · student_cv (hepsini birleştiren) · cv_section (enum)
│   ├── repositories/cv_repository.dart
│   ├── services/  cv_completion_calculator (CV-R2, CV-R3) · cv_validators (§8)      # saf Dart
│   └── usecases/
│       ├── watch_my_cv_use_case.dart                 # Stream<StudentCv>
│       ├── get_student_cv_use_case.dart              # şirket için (studentId)
│       ├── save_personal_info_use_case.dart
│       ├── save_cv_item_use_case.dart                # generic: eğitim/deneyim/... ekle-güncelle
│       └── delete_cv_item_use_case.dart
└── presentation/
    ├── providers/  cv_providers (myCvProvider) · cv_form_controller
    ├── screens/  cv_profile_screen (S09) · cv_section_form_screen (S10)
    └── widgets/  cv_section_card · completion_progress · personal_info_view · cv_texts
                  cv_readonly_view (S19'da da kullanılır)
                  forms/  cv_form_layout (ortak düzen) · period_fields · altı bölümün formları
```

## 5. Ekranlar
S09 CV Profili, S10 CV Bölüm Formu – `05` §7. `cv_readonly_view` widget'ı Aday Detayı (S19) ekranında yeniden kullanılır.

## 6. İş Kuralları
| # | Kural |
|---|---|
| CV-R1 | Profil dokümanı öğrenci ilk kez kişisel bilgileri kaydettiğinde oluşur (ID = uid). Diğer bölümler bundan önce eklenemez. |
| CV-R2 | **Doluluk oranı** (`cv_completion_calculator`): kişisel bilgiler %30, eğitim (≥1) %20, deneyim (≥1) %15, yetenek (≥3) %15, dil (≥1) %10, sertifika (≥1) %5, hakkımda dolu %5. |
| CV-R3 | **`isCvComplete`** = kişisel bilgilerin zorunlu alanları dolu **ve** en az 1 eğitim. |
| CV-R4 | Her CV kaydı eklendiğinde/silindiğinde `completionRate`, `isCvComplete`, `updatedAt` aynı atomik işlemde güncellenir. Transaction kullanılır: batch bağlantı yokken süresiz bekler, transaction hata verir. |
| CV-R5 | Aynı yetenek iki kez eklenemez (doküman ID = `skillId`); düzenlemede yalnızca seviyesi değişir. |
| CV-R6 | `visibleToCompanyIds` bu modülde değiştirilmez; yalnızca başvuru modülü ekler (bkz. `application.md`). |
| CV-R7 | Kişisel bilgilerde `fullName` değişirse `users.fullName` de aynı atomik işlemde güncellenir. |
| CV-R8 | Profil yokken telefondaki "yok" bilgisine güvenilmez, sunucunun onayı 3 saniye beklenir; gelmezse bağlantı hatası gösterilir (`core/data/optional_document_stream.dart`). |

## 7. Yetkilendirme
Öğrenci kendi CV'sinde tam CRUD; şirket yalnızca `visibleToCompanyIds` içindeyse okur; admin ve
kariyer merkezi okur – `06` §3, §6 `student_profiles` bloğu.

## 8. Validasyon
| Alan | Kural |
|---|---|
| Telefon | `05XXXXXXXXX` – 11 hane |
| Doğum tarihi | 16–35 yaş arası |
| Sınıf | 1–6 |
| GNO | 0.00–4.00 (opsiyonel) |
| Hakkımda, deneyim açıklaması | ≤ 500 karakter |
| Okul, bölüm, kurum, sertifika, dil adı | 1–100 karakter |
| Başlangıç / bitiş | Bitiş, başlangıçtan önce olamaz; başlangıç gelecekte olamaz (sertifikanın veriliş tarihi de) |
| LinkedIn / GitHub | Geçerli URL ve ilgili alan adı |

## 9. İlişkiler
- **Kullandığı:** `auth` (uid), `system_data` (şehir, üniversite, yetenek listeleri).
- **Kullanan:** `application` (başvuru öncesi `isCvComplete` kontrolü, `visibleToCompanyIds`), `dashboard` (doluluk kartı).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-CV-01 | Boş CV → doluluk %0, `isCvComplete = false` | unit |
| T-CV-02 | Kişisel bilgi + 1 eğitim → `isCvComplete = true`, doluluk %50 | unit |
| T-CV-03 | Tüm bölümler dolu → %100 | unit |
| T-CV-04 | Bitiş tarihi başlangıçtan önce → validasyon hatası | unit |
| T-CV-05 | Eğitim silinince `isCvComplete` false'a döner | unit (mock repo) |
| T-CV-06 | CV ekranı boş bölümde EmptyView gösterir | widget |
| T-CV-07 | Şirket, başvurmamış öğrencinin CV'sini okur → `PermissionFailure` | rules (AT-11) |
