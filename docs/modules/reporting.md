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
│   ├── entities/  system_count · student_stats · acceptance_rate · chart_item (label, value)
│   ├── services/chart_items                    # sıralama, "Diğer" dilimi, ilk 5 ilan
│   ├── repositories/report_repository.dart
│   └── usecases/  get_system_count · get_acceptance_rate · get_sector_distribution
│                  get_most_applied_postings · get_company_status_distribution · get_new_application_count
└── presentation/
    ├── providers/report_providers.dart
    ├── screens/reports_screen.dart (S22)
    └── widgets/  system_report_view · company_report_view · student_report_view
                  chart_card · pie_chart_card · bar_chart_card · status_pie_card · system_stat_card
```
Öğrenci raporu yeni sorgu yapmaz; `myApplicationsProvider` ve `myInterviewsProvider` verisinden hesaplanır. Şirketin ilan
başına başvuru sayısı ilandaki `applicationCount` alanından gelir. Sayı kartı (`stat_card`) ana sayfayla ortak olduğu için
`core/widgets/` içindedir. Pasta grafiğinde en büyük 5 sektörden sonrası "Diğer" diliminde toplanır.

Grafik paketi: `fl_chart`.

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

## 8. Hata Yönetimi
- Bu modülde form yoktur, validasyon gerekmez.
- Bir grafik ya da sayı yüklenemezse yalnızca o kart hata gösterir ve tekrar denenebilir.
- Hesapta sıfıra bölme olmaz: sonuçlanan başvuru yoksa kabul oranı "–" yazılır (REP-R1).
- Veri yoksa grafik yerine açıklama görünür (REP-R5). Şirket bilgisi yoksa şirket profiline yönlendirilir.

## 9. İlişkiler
`application`, `posting`, `company`, `system_data`, `dashboard` (aynı istatistik use case'lerini kullanır).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-REP-01 | Kabul oranı: 3 kabul, 1 red → %75; 0/0 → "–" | unit |
| T-REP-02 | Öğrenci rolü yalnızca öğrenci istatistiklerini görür | widget |
| T-REP-03 | Veri yokken EmptyView | widget |
