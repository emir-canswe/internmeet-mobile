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

Görev: features/dashboard modülünü dashboard.md §4'e göre yaz. data katmanı OLUŞTURMA;
diğer feature'ların repository arayüzlerini kullan.

1. 3 use case + 3 dashboard entity.
2. HomeScreen rolü currentUserProvider'dan alıp switch ile 4 view'dan birini gösterir (DASH-R1).
3. Her kart ayrı provider – bir kartın hatası diğerini etkilemez (DASH-R2). Pull-to-refresh (DASH-R3).
4. Şirket pending/rejected banner'ı (DASH-R4).
5. Testler: T-DASH-01..03.
```

## Kabul Kriterleri
- [ ] 4 rolle giriş yapıldığında her biri kendi ana sayfasını görüyor
- [ ] T-DASH testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
