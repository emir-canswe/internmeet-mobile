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

Sabit veriler modülünü yazalım: features/system_data, system-data.md §4'teki gibi.

1. domain + data. LookupRepository sektör, şehir, üniversite ve yetenekleri okusun; admin için ekleme,
   güncelleme ve pasifleştirme metotları da olsun.
2. Riverpod provider'ları keepAlive ile önbellekte kalsın (SYS-R1), sadece isActive olanları göstersin (SYS-R2).
3. Widget'lar: LookupDropdown<T> (arama destekli) ve SkillMultiSelect.
4. S27 ekranı: 4 sekme, ekle/düzenle bottom sheet'i, pasifleştir (ConfirmDialog). Şehirler sadece
   görüntülensin (SYS-R5).
5. Aynı isimde kayıt kontrolü (SYS-R4) use case'in içinde olsun.
6. T-SYS-01..02 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Dropdown'lar seed verisini gösteriyor; ikinci açılışta ağ isteği yapılmıyor
- [ ] Admin yeni sektör ekleyince formlarda görünüyor
- [ ] T-SYS-01..02 geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
