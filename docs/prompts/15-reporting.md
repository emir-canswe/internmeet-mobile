# Prompt 15 – Raporlar Modülü

## Amaç
Rol bazlı istatistik ve grafik ekranı (S22).

## Ön Koşul
`fl_chart` paketinin eklenmesi kullanıcı tarafından onaylanmalı ve `03-technical-architecture.md`
teknoloji tablosuna eklenmeli.

## Bağlam
- `docs/modules/reporting.md`
- `docs/05-ui-ux-guidelines.md` §7 S22
- `docs/04-database-design.md` §6

## Prompt
```text
[Ortak Kurallar]

Rapor modülünü yazalım: features/report, reporting.md §4'teki gibi. fl_chart'ı ekledim.

1. Sayıları count() aggregate sorgularıyla al, bütün dokümanları indirme.
2. REP-R1 kabul oranı (payda 0 ise "–" yazsın), REP-R2 sektör dağılımı, REP-R3 en çok başvuru alan
   5 ilan, REP-R4 herkes sadece kendi verisini görsün.
3. Widget'lar: StatCardGrid, PieChartCard, BarChartCard (fl_chart ile). Veri yoksa EmptyView (REP-R5).
4. T-REP-01..03 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Admin sistem geneli, şirket kendi, öğrenci kendi istatistiğini görüyor
- [ ] T-REP testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
