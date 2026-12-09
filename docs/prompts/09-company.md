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

Şirket modülünü yazalım: features/company, company-management.md §4'teki gibi.

1. Şirket oluşturma tek batch'te olsun: companies + company_members + users.companyId (COMP-R1).
   COMP-R2 kontrolünü de yap.
2. Onay ve red de tek batch: şirket alanları + bildirim (NOT-R3) + audit log (COMP-R4, COMP-R5).
3. Reddedilen şirket düzenleyip tekrar gönderebilsin: rejected → pending (COMP-R6).
4. Şirket adı, sektörü ya da şehri değişirse ilanlardaki kopyaları da batch ile güncelle (COMP-R7).
   internship_postings sorgusunu bu modülün data katmanında yap, posting feature'ına bağımlılık ekleme.
5. Ekranlar: S15 (durum banner'ı dahil), S08 ve S21 (3 sekme + inceleme bottom sheet'i).
6. T-COMP-01..04 ve T-COMP-06 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Yeni şirket `pending`; kariyer merkezi onaylayınca şirket sahibine bildirim düşüyor
- [ ] `audit_logs`'ta `company.approved` kaydı var
- [ ] Reddedilen şirket düzenleyip tekrar gönderince `pending` oluyor
- [ ] T-COMP testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
