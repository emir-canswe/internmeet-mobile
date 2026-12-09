# Prompt 11 – Başvurular Modülü

## Amaç
Başvuru yapma, geri çekme, şirketin durum yönetimi, durum geçmişi ve **kontenjan koruması**.
Projenin en kritik iş mantığı.

## Bağlam
- `docs/modules/application.md` (tamamı)
- `docs/04-database-design.md` §3.13–3.14, §5 (DB-01..DB-05)
- `docs/06-authentication-authorization.md` §3.1
- `docs/05-ui-ux-guidelines.md` §7 (S11, S12, S18, S19)
- `features/student_cv` (CvReadonlyView, isCvComplete), `features/posting/domain`, `features/notification/domain`

## Prompt
```text
[Ortak Kurallar]

Başvuru modülünü yazalım: features/application, application.md §4'teki gibi. Projenin en önemli
kısmı burası, kontenjan ve durum kurallarına çok dikkat et.

1. ApplicationStatusPolicy (saf dart): canCompanyChange(from, to), canStudentWithdraw(status),
   isFinal(status). 06 §3.1'deki tabloyla birebir aynı olsun.
2. Başvuru ID'si tek bir yardımcı fonksiyondan üretilsin: applicationId(postingId, studentId) (APP-R3).
3. apply_to_posting → §6.1'deki 3 ön kontrol + 5 yazmalı batch.
4. change_application_status → §6.2'deki batch. accepted için §6.3'teki TRANSACTION: kontenjanı kontrol
   et, son kontenjan dolunca ilanı closed / quota_full yap.
5. withdraw → §6.4, planlanmış mülakat varsa onu da cancelled yap.
6. Ekranlar: S11 (3 sekme), S12 (zaman çizelgesi), S18 (ilan + durum filtresi), S19 (CvReadonlyView +
   sadece geçerli geçişlerin butonları; kontenjan doluysa "Kabul et" pasif).
7. posting modülündeki ApplyButton placeholder'ını gerçek başvuru akışına bağla (cover_letter_sheet).
8. T-APP-01..08 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Başvuru sonrası Firestore'da: başvuru, history, `applicationCount+1`, `visibleToCompanyIds`, şirket bildirimi
- [ ] Kontenjanı 1 olan ilanda ikinci kabul "Kontenjan dolu" hatası veriyor ve ilan `closed`
- [ ] Şirket, öğrencinin CV'sini S19'da görüyor
- [ ] T-APP-01..08 geçti; rules testleri (AT-07..AT-15) hâlâ geçiyor

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
