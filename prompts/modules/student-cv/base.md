# Prompt 08 – Öğrenci Dijital CV Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/student-cv.md](../../screens/student-cv.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/student-cv.md](../../../docs/modules/student-cv.md)

## Amaç
Öğrencinin form tabanlı CV'sini (kişisel bilgiler, eğitim, deneyim, yetenek, sertifika, dil) yönetmesi;
doluluk oranı ve başvuru uygunluğu hesabı; şirket için salt okunur CV görünümü.

## Bağlam
- `docs/modules/student-cv.md`
- `docs/04-database-design.md` §3.4–3.9
- `docs/05-ui-ux-guidelines.md` §3.2, §7 (S09, S10)
- `features/system_data` (LookupDropdown, SkillMultiSelect)

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [student-cv.md](../../../docs/modules/student-cv.md) §1–2 |
| Veri modeli ve koleksiyonlar | `student_profiles` ve altındaki `educations`, `experiences`, `student_skills`, `certificates`, `student_languages` – `04` §3.4–3.9 |
| Sınıflar, use case'ler | [student-cv.md](../../../docs/modules/student-cv.md) §4 |
| İş kuralları ve backend işlemleri | [student-cv.md](../../../docs/modules/student-cv.md) §6 |
| Ekranlar | [screens/student-cv.md](../../screens/student-cv.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [student-cv.md](../../../docs/modules/student-cv.md) §8 |
| Diğer modüllerle ilişkiler | [student-cv.md](../../../docs/modules/student-cv.md) §9 |
| Test senaryoları | [student-cv.md](../../../docs/modules/student-cv.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
[Ortak Kurallar]

Öğrenci CV modülünü yazalım: features/student_cv, student-cv.md §4'teki gibi.

1. domain → 7 entity, CvRepository, CvCompletionCalculator (CV-R2 ve CV-R3, saf dart), 5 use case.
   save_cv_item ve delete_cv_item generic olsun (CvSection enum'u ile), her bölüm için ayrı ayrı
   use case yazıp kodu çoğaltma.
2. data → alt koleksiyonların yolları 04 §2'deki gibi. Her ekleme/silmede completionRate, isCvComplete
   ve updatedAt aynı batch'te güncellensin (CV-R4). fullName değişirse users.fullName de aynı batch'te
   değişsin (CV-R7).
3. T-CV-01..06 testlerini yaz.
```

## Kabul Kriterleri
- [x] Kişisel bilgi + 1 eğitim girilince doluluk %50 ve "CV tamam" görünüyor (widget testi)
- [ ] Eğitim silinince `isCvComplete` false oluyor (testte doğrulandı; gerçek Firestore'da kontrol edilmedi)
- [x] Her bölüm boşken EmptyView + "Ekle" butonu var
- [x] T-CV-01..06 geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-26
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 176 Flutter testi (46'sı yeni) ve 43 güvenlik kuralı testi (1'i yeni) geçti, `flutter analyze`
  temiz, Android derlemesi başarılı. Gerçek Firebase ile telefonda **henüz denenmedi**; şehir ve üniversite listeleri
  için önce seed script'inin çalıştırılması gerekiyor.
- **Oluşan dosyalar:** `lib/features/student_cv/`, `lib/core/widgets/app_date_field.dart`,
  `lib/core/widgets/app_dropdown_field.dart`, `lib/core/localization/turkish_date_picker_localizations.dart`,
  `lib/core/utils/app_date_format.dart`; testler `test/features/student_cv/` ve `test/core/localization/`
- **Prompt'tan sapmalar ve nedenleri:**
  - Batch yerine transaction: ikisi de "ya hepsi ya hiçbiri" yazar, ama transaction bağlantı yokken hata verir.
  - Yetenekler tek tek ekleniyor (`LookupDropdown`), çünkü her yeteneğin kendi seviyesi var. `SkillMultiSelect` ilan
    formunda kullanılacak.
  - Altı dokümanın dönüşümü tek dosyada (`cv_models.dart`).
- **Çözülen çelişki:** `04`, `visibleToCompanyIds` alanını zorunlu sayıyordu; CV-R6 bu modülün ona dokunmamasını istiyor.
  Alan isteğe bağlı yapıldı, ilk başvuruda oluşacak. Alan yokken şirketin CV'yi okuyamadığı kural testiyle doğrulandı (EK-23).
- **Eklenen yardımcı:** Flutter'ın tarih seçicisi İngilizce. Yeni paket eklememek için yalnızca onun metinlerini çeviren
  küçük bir sınıf yazıldı.
- **Dokümanda yapılan güncellemeler:** `04` §3.4, `05` §3, `modules/student-cv.md` §4, §6, §8
