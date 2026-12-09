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
- [ ] 4 rolle giriş yapıldığında her biri kendi ana sayfasını görüyor
- [ ] T-DASH testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
