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
[Ortak Kurallar]

Rapor ekranını yapalım (05 §7 S22).

1. Widget'lar: StatCardGrid, PieChartCard, BarChartCard (fl_chart ile).
2. Veri yoksa grafik yerine EmptyView göster (REP-R5).
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/report/reports_screen_test.dart`._
- [x] Her rol kendi raporunu görür (T-REP-02)
- [x] Veri yokken grafik yerine açıklama görünür (T-REP-03)
- [x] Bir grafik yüklenemezse diğerleri görünür
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/reporting/base.md) içinde.
