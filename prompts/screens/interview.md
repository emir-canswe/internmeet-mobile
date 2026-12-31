# Prompt 12 – Mülakatlar: Ekranlar

> Bu dosya 12 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/interview/base.md) ve [authz.md](../modules/interview/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/interview/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S14 | Mülakatlarım | `/interviews/mine` | student | `my_interviews_screen.dart` |
| S20 | Mülakat Planla / Düzenle | `/company/interviews/new`, `/company/interviews/:id` | company | `interview_form_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S14, S20)
- [design-system.md](design-system.md)

## Prompt
```text
[Ortak Kurallar]

Mülakat ekranlarını yapalım (05 §7 S14, S20).

1. S20: tarih ve saat seçici (geçmiş tarih seçilemesin), türe göre link ya da adres alanı, düzenlerken
   "İptal et" ve tarih geçmişse "Sonuç gir".
2. S14: yaklaşan / geçmiş diye ayır. Linke dokununca panoya kopyalasın + SnackBar göstersin
   (url_launcher ekleme, dokümanda yok).
3. S19'daki "Mülakata çağır" butonu başvuruyu interview yapıp S20'ye götürsün.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/interview/presentation/interview_screens_test.dart`._
- [x] Yüz yüze seçilince adres istenir
- [x] Saati gelmeden sonuç girilemez
- [x] Boşken açıklama görünür (T-INT-05)
- [x] Öğrenci sonucu ve değerlendirmeyi görmez
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/interview/base.md) içinde.
