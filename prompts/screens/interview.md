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
Önce rules klasöründeki kurallara bak, onlara göre yap.

Mülakat ekranlarını yapalım.

Şirket takvimden gün ve saat seçsin, geçmiş gün seçilemesin. Online seçerse link, yüz yüze seçerse adres
yeri çıksın. Sonradan girince iptal edebilsin, saati geçtiyse sonucunu yazabilsin.

Öğrenci mülakatlarını yaklaşan ve geçmiş diye ayrı görsün. Linke dokununca kopyalansın, bunun için yeni
paket ekleme.

Başvurudaki "Mülakata çağır" butonuna basınca da direkt bu ekrana gelsin.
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
