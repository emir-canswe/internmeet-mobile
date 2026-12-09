# Prompt 16 – Kullanıcı Yönetimi ve İşlem Kayıtları Modülü

## Amaç
Admin kullanıcı listesi, arama, rol değiştirme, pasifleştirme; işlem kayıtları ekranı.

## Bağlam
- `docs/modules/user-management.md`
- `docs/04-database-design.md` §3.1, §3.22
- `docs/05-ui-ux-guidelines.md` §7 (S25, S28)
- Mevcut `features/user_management/domain` (03. adımdan)

## Prompt
```text
[Ortak Kurallar]

Kullanıcı yönetimini tamamlayalım: features/user_management, user-management.md §4'teki gibi.

1. USR-R1'den R6'ya kadar kuralları use case'lerde uygula. Rol değiştirme ve pasifleştirme
   audit log ile aynı batch'te yazılsın.
2. USR-R5 için aktif admin sayısını count() ile al.
3. S25: e-postanın başına göre arama + rol filtresi + sayfalama; kullanıcıya dokununca bottom sheet
   (rol değiştir, pasifleştir). Admin kendi kartında bu butonları görmesin.
4. S28: işlem türüne göre filtre, sadece okunur liste.
5. T-USR-01..03 ve T-USR-05 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Admin bir öğrenciyi `career_center` yapınca kullanıcının menüsü anında değişiyor
- [ ] Pasifleştirilen kullanıcı oturumdan atılıyor
- [ ] Her işlem `audit_logs`'ta görünüyor
- [ ] T-USR testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
