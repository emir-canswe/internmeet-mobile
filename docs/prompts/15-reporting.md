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

Görev: features/report modülünü reporting.md §4'e göre yaz.

1. Sayılar count() aggregate sorgularıyla; tüm dokümanları indirme.
2. REP-R1 kabul oranı (payda 0 → "–"), REP-R2 sektör dağılımı, REP-R3 ilk 5 ilan, REP-R4 rol filtresi.
3. Widget'lar: StatCardGrid, PieChartCard, BarChartCard (fl_chart). Veri yoksa EmptyView (REP-R5).
4. Testler: T-REP-01..03.
```

## Kabul Kriterleri
- [ ] Admin sistem geneli, şirket kendi, öğrenci kendi istatistiğini görüyor
- [ ] T-REP testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
