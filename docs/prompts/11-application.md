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

Görev: features/application modülünü application.md §4'e göre yaz.

1. ApplicationStatusPolicy (saf Dart): canCompanyChange(from, to), canStudentWithdraw(status),
   isFinal(status) – 06 §3.1 tablosuyla birebir.
2. Başvuru doküman ID'si tek yardımcı fonksiyonla: applicationId(postingId, studentId) (APP-R3).
3. apply_to_posting: §6.1'deki 3 ön kontrol + 5 yazmalı batch.
4. change_application_status: §6.2 batch; accepted için §6.3'teki TRANSACTION (kontenjan kontrolü,
   son kontenjanda ilanı closed/quota_full yapma).
5. withdraw: §6.4 (varsa scheduled mülakatı cancelled yap).
6. Ekranlar: S11 (3 sekme), S12 (zaman çizelgesi), S18 (ilan + durum filtresi), S19 (CvReadonlyView +
   yalnızca geçerli geçişlerin butonları + kontenjan doluysa "Kabul et" pasif).
7. posting modülündeki ApplyButton placeholder'ını gerçek apply akışına bağla (cover_letter_sheet).
8. Testler: T-APP-01..08.
```

## Kabul Kriterleri
- [ ] Başvuru sonrası Firestore'da: başvuru, history, `applicationCount+1`, `visibleToCompanyIds`, şirket bildirimi
- [ ] Kontenjanı 1 olan ilanda ikinci kabul "Kontenjan dolu" hatası veriyor ve ilan `closed`
- [ ] Şirket, öğrencinin CV'sini S19'da görüyor
- [ ] T-APP-01..08 geçti; rules testleri (AT-07..AT-15) hâlâ geçiyor

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
