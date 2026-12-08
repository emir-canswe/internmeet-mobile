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

Görev: features/user_management modülünü user-management.md §4'e göre tamamla.

1. USR-R1..R6 kurallarını use case'lerde uygula (rol değişikliği ve pasifleştirme audit log ile aynı batch).
2. USR-R5 için "aktif admin sayısı" count() sorgusu.
3. S25: e-posta önek araması + rol filtresi + sayfalama; kullanıcı bottom sheet'i (rol değiştir, pasifleştir).
   Admin kendi kartında aksiyonları görmez.
4. S28: işlem türü filtresi, salt okunur liste.
5. Testler: T-USR-01..03, T-USR-05.
```

## Kabul Kriterleri
- [ ] Admin bir öğrenciyi `career_center` yapınca kullanıcının menüsü anında değişiyor
- [ ] Pasifleştirilen kullanıcı oturumdan atılıyor
- [ ] Her işlem `audit_logs`'ta görünüyor
- [ ] T-USR testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
