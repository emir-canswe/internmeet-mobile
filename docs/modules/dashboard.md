# Modül 8 – Ana Sayfa (`features/dashboard`)

## 1. Amaç ve Kapsam
Giriş yapan kullanıcıya rolüne özel özet ve hızlı erişim ekranı sunmak. Kendi verisi yoktur; diğer
modüllerin use case'lerini birleştirir (composition).

## 2. İlgili Gereksinimler
FR-COMP-04, FR-CV-07, FR-NOT-06, FR-REP-03, FR-REP-04

## 3. Veri
Yalnızca okuma: `student_profiles`, `applications`, `interviews`, `internship_postings`, `companies`, `users` (sayılar `count()` aggregate ile).

## 4. Klasör Yapısı ve Sınıflar
```
features/dashboard/
├── domain/usecases/get_latest_open_postings_use_case.dart   # öğrenciye önerilen ilanlar
└── presentation/
    ├── providers/dashboard_providers.dart
    ├── screens/home_screen.dart (S05)                # role göre doğru görünüm
    └── widgets/  student_home_view · company_home_view · career_center_home_view · admin_home_view
                  home_layout · home_section · quick_action_tile
```
Sayı kartı raporlarla ortaktır: `core/widgets/stat_card.dart` ve `report/.../system_stat_card.dart`.

`data/` katmanı yoktur: kartlar diğer modüllerin provider ve use case'lerini kullanır (Open/Closed – yeni rol görünümü eklemek
mevcut görünümleri değiştirmez). Bütün sayfayı tek seferde getiren bir use case yoktur; öyle olsaydı tek hata bütün
sayfayı düşürürdü (DASH-R2). Başvuru özeti ve sistem sayıları `report` modülündendir.

## 5. Ekran
S05 – rol bazlı içerik tablosu `05` §7 S05.

## 6. İş Kuralları
| # | Kural |
|---|---|
| DASH-R1 | `home_screen` rolü `currentUserProvider`'dan alır ve `switch` ile ilgili view'ı gösterir. |
| DASH-R2 | Her kart bağımsız yüklenir; bir kartın hatası diğerlerini engellemez (kart içinde küçük ErrorView). |
| DASH-R3 | Pull-to-refresh tüm kartları yeniler. |
| DASH-R4 | Şirket `pending`/`rejected` ise en üstte banner; "Yeni ilan" butonu pasif. |

## 7. Yetkilendirme
Her view yalnızca kendi rolünün erişebildiği verileri sorgular; rules zaten diğerini reddeder.

## 8. Hata Yönetimi
- Bu modülde form yoktur, validasyon gerekmez.
- Her kart kendi hatasını gösterir: "Yüklenemedi, tekrar dene". Diğer kartlar çalışmaya devam eder (DASH-R2).
- Şirket bilgisi hiç girilmemişse sayılar yerine şirket profiline yönlendiren açıklama görünür.

## 9. İlişkiler
`student_cv`, `application`, `interview`, `posting`, `company`, `report`, `notification`.

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-DASH-01 | Öğrenci rolü → `StudentHomeView` render edilir | widget |
| T-DASH-02 | `pending` şirket → banner görünür, "Yeni ilan" pasif | widget |
| T-DASH-03 | Bir kart hata verir, diğerleri veri gösterir | widget |
