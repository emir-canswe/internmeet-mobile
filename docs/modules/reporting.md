# Modül 9 – Raporlar ve İstatistik (`features/report`)

## 1. Amaç ve Kapsam
Rol bazlı istatistik ve grafik ekranı: sistem geneli (admin, kariyer merkezi), şirket bazlı, öğrenci bazlı.

## 2. İlgili Gereksinimler
FR-REP-01..04

## 3. Veri
Yalnızca okuma. Sayılar Firestore **aggregate sorguları** (`count()`) ile hesaplanır; tüm dokümanlar indirilmez.

## 4. Klasör Yapısı ve Sınıflar
```
features/report/
├── data/   datasources/report_remote_data_source · repositories/report_repository_impl
├── domain/
│   ├── entities/  system_count · company_stats · student_stats · chart_item (label, value)
│   ├── repositories/report_repository.dart
│   └── usecases/  get_system_count · get_new_application_count · get_company_stats
└── presentation/
    ├── providers/report_provider.dart
    ├── screens/reports_screen.dart (S22)
    └── widgets/  stat_card_grid · pie_chart_card · bar_chart_card
```
Grafik paketi: `fl_chart` (ekran geliştirilirken eklenecek).

## 5. Ekran
S22 – içerik tablosu `05` §7 S22.

## 6. İş Kuralları
| # | Kural |
|---|---|
| REP-R1 | Kabul oranı = `accepted` başvuru / (`accepted` + `rejected`); payda 0 ise "–". |
| REP-R2 | Sektör dağılımı: aktif sektörler için `count()` where `sectorId == x`, `status == published`. |
| REP-R3 | En çok başvuru alan 5 ilan: `orderBy(applicationCount, desc).limit(5)`. |
| REP-R4 | Şirket istatistiği yalnızca kendi `companyId`'si; öğrenci yalnızca kendi `studentId`'si ile sorgular. |
| REP-R5 | Veri yoksa grafik yerine EmptyView. |

## 7. Yetkilendirme
Sistem geneli rapor: admin, career_center. Şirket / öğrenci raporu: yalnızca kendi verisi (rules sorgu filtresini zorunlu kılar).

## 8. İlişkiler
`application`, `posting`, `company`, `system_data`, `dashboard` (aynı istatistik use case'lerini kullanır).

## 9. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-REP-01 | Kabul oranı: 3 kabul, 1 red → %75; 0/0 → "–" | unit |
| T-REP-02 | Öğrenci rolü yalnızca öğrenci istatistiklerini görür | widget |
| T-REP-03 | Veri yokken EmptyView | widget |
