# Prompt 08 – Öğrenci Dijital CV Modülü

## Amaç
Öğrencinin form tabanlı CV'sini (kişisel bilgiler, eğitim, deneyim, yetenek, sertifika, dil) yönetmesi;
doluluk oranı ve başvuru uygunluğu hesabı; şirket için salt okunur CV görünümü.

## Bağlam
- `docs/modules/student-cv.md`
- `docs/04-database-design.md` §3.4–3.9
- `docs/05-ui-ux-guidelines.md` §3.2, §7 (S09, S10)
- `features/system_data` (LookupDropdown, SkillMultiSelect)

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
3. presentation → S09 (bölüm kartları, doluluk progress bar'ı, eksik alan uyarısı), S10 (:section
   parametresine göre form, validasyonlar §8'den) ve CvReadonlyView (bunu S19'da kullanacağız).
4. visibleToCompanyIds alanına bu modülde hiç dokunma (CV-R6).
5. T-CV-01..06 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Kişisel bilgi + 1 eğitim girilince doluluk %50 ve "CV tamam" görünüyor
- [ ] Eğitim silinince `isCvComplete` false oluyor (Firestore'da kontrol)
- [ ] Her bölüm boşken EmptyView + "Ekle" butonu var
- [ ] T-CV-01..06 geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
