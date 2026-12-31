# Prompt 17 – Rol ve Yetki Yönetimi Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/role-management.md](../../screens/role-management.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/role-management.md](../../../docs/modules/role-management.md)

## Amaç
Merkezi rol/yetki yapısının istemciye bağlanması (`PermissionService` gerçek implementasyonu) ve
admin'in rol yetkilerini yönettiği ekran.

## Bağlam
- `docs/modules/role-management.md`
- `docs/04-database-design.md` §3.2, §3.3
- `docs/06-authentication-authorization.md` §3, §5
- Mevcut `core/services/permission_service.dart`, `core/widgets/role_gate.dart`

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [role-management.md](../../../docs/modules/role-management.md) §1–2 |
| Veri modeli ve koleksiyonlar | `roles`, `permissions` – `04` §3.2, §3.3 |
| Sınıflar, use case'ler | [role-management.md](../../../docs/modules/role-management.md) §4 |
| İş kuralları ve backend işlemleri | [role-management.md](../../../docs/modules/role-management.md) §6 |
| Ekranlar | [screens/role-management.md](../../screens/role-management.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [role-management.md](../../../docs/modules/role-management.md) §8 |
| Diğer modüllerle ilişkiler | [role-management.md](../../../docs/modules/role-management.md) §9 |
| Test senaryoları | [role-management.md](../../../docs/modules/role-management.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
[Ortak Kurallar]

Rol ve yetki yönetimini yazalım: features/role_management, role-management.md §4'teki gibi.

1. RolePermissionsProvider giriş yapan kullanıcının rol dokümanını dinleyip Set<Permission> versin
   (ROLE-R1). Okuyamazsa DefaultPermissions'a dönsün (ROLE-R3).
2. PermissionService'in firestore'dan okuyan halini yaz, DI'da varsayılanın yerine bu geçsin (ROLE-R2).
3. T-ROLE-01..04 testlerini yaz.
```

## Kabul Kriterleri
- [x] Admin, öğrenci rolünden `saved` yetkisini kaldırınca öğrencinin kaydet butonu kayboluyor
- [x] Admin rolünden `role.update` kaldırılamıyor
- [x] T-ROLE testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-28
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kodlandı, testler geçti (sayılar [07-test-report.md](../../../docs/07-test-report.md) içinde). Canlı projede henüz denenmedi.
- **Oluşan dosyalar:** `lib/features/role_management/`; testler `test/features/role_management/`
- **Prompt'tan sapmalar ve nedenleri:**
  - Firestore'dan okuyan servis get_it'e değil Riverpod'a bağlandı (`main.dart`), çünkü rol değişince canlı yenilenmesi gerekiyor.
  - Yetki yalnızca butonlarda değil sayfa yönlendirmesinde, alt menüde ve ana sayfa satırlarında da aranıyor (ROLE-R2).
  - Rolün bütün yetki listesi değil yalnızca değişen yetki yazılıyor; iki admin aynı anda çalışırsa birbirini ezmiyor.
- **Dokümanda yapılan güncellemeler:** `04` §3.22, `05` S26, `06` §4 ve §5, `modules/role-management.md` §4 ve §6
