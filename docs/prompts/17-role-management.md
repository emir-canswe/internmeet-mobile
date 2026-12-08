# Prompt 17 – Rol ve Yetki Yönetimi Modülü

## Amaç
Merkezi rol/yetki yapısının istemciye bağlanması (`PermissionService` gerçek implementasyonu) ve
admin'in rol yetkilerini yönettiği ekran.

## Bağlam
- `docs/modules/role-management.md`
- `docs/04-database-design.md` §3.2, §3.3
- `docs/06-authentication-authorization.md` §3, §5
- Mevcut `core/services/permission_service.dart`, `core/widgets/role_gate.dart`

## Prompt
```text
[Ortak Kurallar]

Görev: features/role_management modülünü role-management.md §4'e göre yaz.

1. RolePermissionsProvider: giriş yapan kullanıcının rol dokümanını dinler → Set<Permission> (ROLE-R1).
   Okunamazsa DefaultPermissions'a düş (ROLE-R3).
2. PermissionService'in Firestore destekli implementasyonu; DI'da varsayılanın yerine geçsin (ROLE-R2).
3. S26: rol listesi + modül × işlem checkbox tablosu (PermissionMatrixTable). ROLE-R4 kilitleri;
   değişiklik audit log'a (ROLE-R5).
4. Testler: T-ROLE-01..04.
```

## Kabul Kriterleri
- [ ] Admin, öğrenci rolünden `saved` yetkisini kaldırınca öğrencinin kaydet butonu kayboluyor
- [ ] Admin rolünden `role.update` kaldırılamıyor
- [ ] T-ROLE testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
