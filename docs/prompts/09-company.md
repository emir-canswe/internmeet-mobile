# Prompt 09 – Şirket Yönetimi Modülü

## Amaç
Şirket profili oluşturma/güncelleme, kariyer merkezi onay/red akışı, herkese açık şirket sayfası.

## Bağlam
- `docs/modules/company-management.md`
- `docs/04-database-design.md` §3.10–3.11
- `docs/05-ui-ux-guidelines.md` §7 (S08, S15, S21)
- `features/notification/domain` (NotificationFactory, addToBatch), `features/user_management/domain` (AuditLogRepository)

## Prompt
```text
[Ortak Kurallar]

Görev: features/company modülünü company-management.md §4'e göre yaz.

1. Şirket oluşturma tek batch: companies + company_members + users.companyId (COMP-R1); COMP-R2 kontrolü.
2. Onay / red tek batch: şirket alanları + bildirim (NOT-R3) + audit log (COMP-R4, COMP-R5).
3. Tekrar gönderme: rejected → pending (COMP-R6).
4. Şirket adı/sektör/şehir değişince ilanlardaki denormalize alanları batch ile güncelle (COMP-R7).
   (internship_postings sorgusu bu modülde data katmanında yapılabilir; posting feature'ına bağımlılık ekleme.)
5. Ekranlar: S15 (durum banner'ı dahil), S08, S21 (3 sekme + inceleme bottom sheet'i).
6. Testler: T-COMP-01..04, T-COMP-06.
```

## Kabul Kriterleri
- [ ] Yeni şirket `pending`; kariyer merkezi onaylayınca şirket sahibine bildirim düşüyor
- [ ] `audit_logs`'ta `company.approved` kaydı var
- [ ] Reddedilen şirket düzenleyip tekrar gönderince `pending` oluyor
- [ ] T-COMP testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
