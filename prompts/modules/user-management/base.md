# Prompt 16 – Kullanıcı Yönetimi ve İşlem Kayıtları Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/user-management.md](../../screens/user-management.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/user-management.md](../../../docs/modules/user-management.md)

## Amaç
Admin kullanıcı listesi, arama, rol değiştirme, pasifleştirme; işlem kayıtları ekranı.

## Bağlam
- `docs/modules/user-management.md`
- `docs/04-database-design.md` §3.1, §3.22
- `docs/05-ui-ux-guidelines.md` §7 (S25, S28)
- Mevcut `features/user_management/domain` (03. adımdan)

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [user-management.md](../../../docs/modules/user-management.md) §1–2 |
| Veri modeli ve koleksiyonlar | `users`, `audit_logs` – `04` §3.1, §3.22 |
| Sınıflar, use case'ler | [user-management.md](../../../docs/modules/user-management.md) §4 |
| İş kuralları ve backend işlemleri | [user-management.md](../../../docs/modules/user-management.md) §6 |
| Ekranlar | [screens/user-management.md](../../screens/user-management.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [user-management.md](../../../docs/modules/user-management.md) §8 |
| Diğer modüllerle ilişkiler | [user-management.md](../../../docs/modules/user-management.md) §9 |
| Test senaryoları | [user-management.md](../../../docs/modules/user-management.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi kullanıcı yönetimini bitirelim.

Admin bütün kullanıcıları görsün, arasın, rolünü değiştirsin, istediğinin hesabını kapatsın.

Ama kendi rolünü değiştiremesin, kendi hesabını da kapatamasın. Sistemde en az bir tane admin kalsın,
son admini de kimse kaldıramasın.

Kim kimin rolünü değiştirdi, kimi kapattı hepsi işlem kayıtlarına yazılsın.

Testlerini de yaz.
```

## Kabul Kriterleri
_İşaretliler testlerle doğrulandı; canlıda yalnızca ekranlar açıldı, işlemler denenmedi._
- [x] Admin bir öğrenciyi `career_center` yapınca kullanıcının menüsü anında değişiyor
- [x] Pasifleştirilen kullanıcı oturumdan atılıyor
- [x] Her işlem `audit_logs`'ta görünüyor
- [x] T-USR testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-28
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 391 Flutter testi ve 64 güvenlik kuralı testi (2'si yeni: EK-43, EK-44) geçti, kod analizi temiz,
  Android derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**.
- **Oluşan dosyalar:** `lib/features/user_management/` (ekranlar, use case'ler, repository'ler);
  testler `test/features/user_management/`
- **Prompt'tan sapmalar ve nedenleri:**
  - İlan listesindeki sayfalama kodu kopyalanmadı; `PagedListNotifier`, `PagedListView` ve `ListPage` olarak `core/`a
    taşındı, ilan ve kullanıcı listesi aynı kodu kullanıyor. `PostingTag` da `AppTag` adıyla `core/widgets/`a taşındı.
  - Rol ve pasifleştirme use case'leri aynı kontrolleri yaptığı için kontroller `UserChangeGuard` sınıfında.
  - İşlem kaydında yalnızca ID tutulduğundan, yapanın adı `GetUserByIdUseCase` ile okunuyor; hedefin adı kayda yazılıyor.
- **Dokümanda yapılan güncellemeler:** `04` §3.22 ve §6 (iki yeni indeks), `05` §2.2, §3, S05, S25,
  `modules/user-management.md` §4 ve §6, `modules/internship-posting.md` §4
