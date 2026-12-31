# Prompt 15 – Raporlar: Ekranlar

> Bu dosya 15 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/reporting/base.md) ve [authz.md](../modules/reporting/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/report/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S22 | Raporlar ve İstatistik | `/reports` | giriş yapmış herkes | `reports_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S22)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Rapor ekranını yapalım.

Üstte sayılar kart kart dursun, altında pasta ve çubuk grafik olsun.

Veri yoksa boş grafik gösterme, daha veri yok diye yazsın.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/report/reports_screen_test.dart`._
- [x] Her rol kendi raporunu görür (T-REP-02)
- [x] Veri yokken grafik yerine açıklama görünür (T-REP-03)
- [x] Bir grafik yüklenemezse diğerleri görünür
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/reporting/base.md) içinde.
