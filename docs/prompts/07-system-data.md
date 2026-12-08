# Prompt 07 – Sabit Veriler Modülü

## Amaç
Sektör, şehir, üniversite ve yetenek listelerinin okunması (önbellekli), formlarda kullanılacak
dropdown/çoklu seçim widget'ları ve admin yönetim ekranı.

## Bağlam
- `docs/modules/system-data.md`
- `docs/04-database-design.md` §3.18–3.21
- `docs/05-ui-ux-guidelines.md` §7 S27

## Prompt
```text
[Ortak Kurallar]

Görev: features/system_data modülünü system-data.md §4'e göre yaz.

1. domain + data katmanları; LookupRepository sektör/şehir/üniversite/yetenek için okuma ve
   (admin) ekleme/güncelleme/pasifleştirme metotları.
2. Riverpod provider'ları keepAlive ile önbellekli (SYS-R1); yalnızca isActive kayıtlar (SYS-R2).
3. Widget'lar: LookupDropdown<T> (arama destekli), SkillMultiSelect.
4. S27 ekranı: 4 sekme; ekle/düzenle bottom sheet'i; pasifleştir (ConfirmDialog). Şehirler salt okunur (SYS-R5).
5. SYS-R4 isim tekrarı kontrolü use case içinde.
6. Testler: T-SYS-01..02.
```

## Kabul Kriterleri
- [ ] Dropdown'lar seed verisini gösteriyor; ikinci açılışta ağ isteği yapılmıyor
- [ ] Admin yeni sektör ekleyince formlarda görünüyor
- [ ] T-SYS-01..02 geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
