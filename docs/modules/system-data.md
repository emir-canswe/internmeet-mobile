# Modül 12 – Sabit Veriler (`features/system_data`)

## 1. Amaç ve Kapsam
Formlarda ve filtrelerde kullanılan sabit listelerin (sektör, şehir, üniversite, yetenek) okunması ve
admin tarafından yönetilmesi; ilk kurulumda seed verilerinin yüklenmesi.

## 2. İlgili Gereksinimler
FR-ADM-05, FR-SRCH-03

## 3. Veri
`sectors`, `cities`, `universities`, `skills`, `app_settings` – `04` §3.18–3.21, §3.23.

## 4. Klasör Yapısı ve Sınıflar
```
features/system_data/
├── data/   datasources/lookup_remote_data_source · models/lookup_models (dört model)
│           repositories/lookup_repository_impl
├── domain/
│   ├── entities/  lookup_item (ortak üst sınıf) · sector · city · university · skill
│   ├── repositories/lookup_repository.dart
│   └── usecases/  get_sectors · get_cities · get_universities · get_skills · save_lookup_item · set_lookup_item_active
└── presentation/
    ├── providers/  lookup_providers              # sectorsProvider, citiesProvider ...; uygulama boyunca önbellekli
    │               lookup_admin_controller       # kaydet, pasifleştir; bitince önbelleği yeniler
    ├── screens/system_data_screen.dart (S27)
    └── widgets/  lookup_dropdown · skill_multi_select · lookup_picker_sheet     # diğer modüllerin formları kullanır
                  lookup_list_tab · lookup_form_sheet                           # S27
tool/
└── seed/  seed_data.json + seed_firestore.dart      # ilk kurulum verisi (81 il, sektörler, üniversiteler, yetenekler, roller, yetkiler)
```

## 5. Ekran
S27 – sekmeli liste (Sektörler / Şehirler / Üniversiteler / Yetenekler) + ekle / düzenle / pasifleştir.

## 6. İş Kuralları
| # | Kural |
|---|---|
| SYS-R1 | Her liste ilk ihtiyaç duyulduğunda bir kez okunur ve uygulama kapanana kadar Riverpod'da önbellekte kalır; her formda tekrar sorgulanmaz. |
| SYS-R2 | Formlarda yalnızca `isActive == true` kayıtlar gösterilir. |
| SYS-R3 | Kayıt silinmez, pasifleştirilir (eski ilan/CV kayıtları bozulmasın). |
| SYS-R4 | Aynı isimde ikinci kayıt eklenemez (büyük/küçük harf ve i/ı farkı sayılmaz). Aynı isim pasif bir kayıttaysa onu aktifleştirmesi söylenir. |
| SYS-R5 | Şehirler 81 il olarak seed edilir; admin ekleyemez/silemez, yalnızca görüntüler. |
| SYS-R6 | Seed script'i idempotent'tir: tekrar çalıştırıldığında var olan kayıtları çoğaltmaz (sabit doküman ID'leri). |

## 7. Yetkilendirme
Okuma: herkes (misafir dahil – filtreler için). Yazma: yalnızca admin.

## 8. Validasyon ve Hata Yönetimi
| Kontrol | Mesaj |
|---|---|
| Ad 1–100 karakter | "Ad 1-100 karakter olmalıdır." |
| Üniversitede şehir zorunlu | "Şehir seçin." |
| Aynı isimde aktif kayıt (SYS-R4) | "Bu isimde bir kayıt zaten var." |
| Aynı isimde pasif kayıt (SYS-R4) | "Bu isimde pasif bir kayıt var. Yenisini eklemek yerine onu aktifleştirin." |
| Şehir kaydetme denemesi (SYS-R5) | "Şehirler yalnızca görüntülenebilir." |

Seçim alanında liste yüklenemezse alan bunu söyler, dokununca yeniden dener.

## 9. İlişkiler
**Kullanan:** `student_cv`, `company`, `posting` (formlar ve filtreler), `report` (sektör dağılımı).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-SYS-01 | Pasif sektör dropdown'da görünmez | unit |
| T-SYS-02 | Aynı isimle ikinci yetenek → `ValidationFailure` | unit |
| T-SYS-03 | Öğrenci sektör eklemeye çalışır → reddedilir | rules |
