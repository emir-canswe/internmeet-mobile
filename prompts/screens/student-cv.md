# Prompt 08 – Öğrenci CV: Ekranlar

> Bu dosya 08 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/student-cv/base.md) ve [authz.md](../modules/student-cv/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/student_cv/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S09 | CV Profili | `/profile/cv` | student | `cv_profile_screen.dart` |
| S10 | CV Bölüm Formu | `/profile/cv/:section` | student | `cv_section_form_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S09, S10)
- [design-system.md](design-system.md)

## Prompt
```text
[Ortak Kurallar]

Öğrenci CV ekranlarını yapalım (05 §7 S09, S10).

1. S09: bölüm kartları, doluluk progress bar'ı, eksik alan uyarısı.
2. S10: :section parametresine göre form, validasyonlar student-cv.md §8'den.
3. CvReadonlyView: şirketin göreceği, değiştirilemeyen CV (bunu S19'da kullanacağız).
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/student_cv/presentation/cv_screens_test.dart`._
- [x] Boş CV'de %0 ve her bölümde "Ekle" görünür (T-CV-06)
- [x] Kişisel bilgi + 1 eğitimde %50 ve "CV tamam" görünür
- [x] Kaydedilmemiş değişiklikte geri basınca sorulur
- [x] Şirketin gördüğü CV'de düzenleme butonu yoktur
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/student-cv/base.md) içinde.
