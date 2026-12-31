# Prompt 14 – Ana Sayfa Modülü

## Amaç
Rol bazlı ana sayfa (S05): öğrenci, şirket, kariyer merkezi ve admin görünümleri.

## Bağlam
- `docs/modules/dashboard.md`
- `docs/05-ui-ux-guidelines.md` §7 S05
- Diğer feature'ların domain katmanları (repository arayüzleri)

## Prompt
```text
[Ortak Kurallar]

Ana sayfayı yapalım: features/dashboard, dashboard.md §4'teki gibi. Bunun data katmanı YOK,
diğer feature'ların repository arayüzlerini kullan.

1. 3 use case + 3 dashboard entity.
2. HomeScreen rolü currentUserProvider'dan alsın, switch ile 4 view'dan birini göstersin (DASH-R1).
3. Her kartın kendi provider'ı olsun, biri hata verirse diğerleri etkilenmesin (DASH-R2).
   Aşağı çekince yenilensin (DASH-R3).
4. Şirket pending ya da rejected ise üstte banner çıksın (DASH-R4).
5. T-DASH-01..03 testlerini yaz.
```

## Kabul Kriterleri
_Testlerle doğrulandı; gerçek Firebase'de henüz denenmedi._
- [x] 4 rolle giriş yapıldığında her biri kendi ana sayfasını görüyor
- [x] T-DASH testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-27
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 350 Flutter testi ve 61 güvenlik kuralı testi (1'i yeni: EK-41) geçti, kod analizi temiz, Android
  derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**; telefon bağlı olmadığı için bu sürüm kurulmadı.
- **Oluşan dosyalar:** `lib/features/dashboard/`, `lib/features/report/` (yalnızca sayılar); testler `test/features/dashboard/`,
  `test/features/report/`
- **Prompt'tan sapmalar ve nedenleri:**
  - 3 use case + 3 entity yerine her kart kendi verisini okuyor. Bütün sayfayı getiren tek use case, bir hata olunca bütün
    kartları düşürürdü (DASH-R2 ile çelişiyor).
  - Sayılar `report` modülüne yazıldı; 15'te aynı sınıflar kullanılacak, tekrar yazılmayacak.
- **Bilinen sınır:** `count()` sayıları canlı değildir; sayfa yeniden açılınca ya da aşağı çekilince yenilenir.
- **Dokümanda yapılan güncellemeler:** `modules/dashboard.md` §4, `modules/reporting.md` §4, `modules/README.md`
