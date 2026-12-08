# Modül 6 – Mülakatlar (`features/interview`)

## 1. Amaç ve Kapsam
Şirketin `interview` durumundaki başvurular için mülakat planlaması, güncellemesi, iptal etmesi ve
sonuç girmesi; öğrencinin mülakatlarını görüntülemesi.

## 2. İlgili Gereksinimler
FR-INT-01..04, FR-NOT-04

## 3. Veri
`interviews` – `04` §3.15. Yan etki: `notifications`.

## 4. Klasör Yapısı ve Sınıflar
```
features/interview/
├── data/   datasources/interview_remote_data_source · models/interview_model · repositories/interview_repository_impl
├── domain/
│   ├── entities/  interview · interview_type · interview_status · interview_result
│   ├── repositories/interview_repository.dart
│   └── usecases/  schedule_interview · update_interview · cancel_interview · record_interview_result · watch_my_interviews · watch_application_interviews
└── presentation/
    ├── providers/  my_interviews_provider · interview_form_controller
    ├── screens/  my_interviews_screen (S14) · interview_form_screen (S20)
    └── widgets/  interview_card
```

## 5. Ekranlar
S14 Mülakatlarım, S20 Mülakat Planla / Düzenle – `05` §7.

## 6. İş Kuralları
| # | Kural |
|---|---|
| INT-R1 | Mülakat yalnızca başvuru `interview` durumundayken planlanabilir. |
| INT-R2 | `scheduledAt` gelecekte olmalı; süre 15–180 dk. |
| INT-R3 | `online` → `meetingLink` zorunlu (geçerli URL); `onsite` → `location` zorunlu. |
| INT-R4 | Planlama / güncelleme / iptal → öğrenciye bildirim (batch). |
| INT-R5 | Bir başvuru için aynı anda yalnızca bir `scheduled` mülakat bulunabilir. |
| INT-R6 | Sonuç (`result`, `evaluation`) yalnızca `scheduledAt` geçmişse girilebilir; girildiğinde `status = completed`. |
| INT-R7 | Mülakat sonucu başvuru durumunu otomatik değiştirmez; şirket S19'dan kabul/red yapar. |
| INT-R8 | Silme yok; iptal = `status: cancelled`. |

## 7. Yetkilendirme
`06` §6 `interviews` bloğu: şirket kendi şirketinin mülakatlarında C R U; öğrenci kendi mülakatlarını R.

## 8. Validasyon
Tarih/saat seçici geçmiş tarihe izin vermez; link `http(s)://` ile başlamalı; not ≤ 500 karakter.

## 9. İlişkiler
- **Kullandığı:** `application` (başvuru durumu ve bilgileri), `notification`.
- **Kullanan:** `dashboard` (yaklaşan mülakat kartı), `application` (S12'de mülakat bilgisi).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-INT-01 | `reviewing` başvuruya mülakat → `ValidationFailure` | unit |
| T-INT-02 | Online mülakat link'siz → validasyon hatası | unit |
| T-INT-03 | Geçmiş tarihli planlama → validasyon hatası | unit |
| T-INT-04 | Gelecek mülakata sonuç girme → `ValidationFailure` | unit |
| T-INT-05 | Mülakatlarım boşken EmptyView | widget |
