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

Görev: features/student_cv modülünü student-cv.md §4'e göre yaz.

1. domain: 7 entity, CvRepository, CvCompletionCalculator (CV-R2, CV-R3 – saf Dart), 5 use case.
   save_cv_item / delete_cv_item use case'leri generic olsun (CvSection enum ile), her bölüm için
   ayrı use case çoğaltma (DRY).
2. data: alt koleksiyonlar 04 §2'deki yollarla. Her ekleme/silmede completionRate, isCvComplete,
   updatedAt aynı batch'te (CV-R4). fullName değişirse users.fullName de aynı batch'te (CV-R7).
3. presentation: S09 (bölüm kartları, doluluk progress bar, eksik alan uyarısı),
   S10 (:section parametresine göre form; §8 validasyonları), CvReadonlyView (S19'da kullanılacak).
4. visibleToCompanyIds alanına bu modülde dokunma (CV-R6).
5. Testler: T-CV-01..06.
```

## Kabul Kriterleri
- [ ] Kişisel bilgi + 1 eğitim girilince doluluk %50 ve "CV tamam" görünüyor
- [ ] Eğitim silinince `isCvComplete` false oluyor (Firestore'da kontrol)
- [ ] Her bölüm boşken EmptyView + "Ekle" butonu var
- [ ] T-CV-01..06 geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
