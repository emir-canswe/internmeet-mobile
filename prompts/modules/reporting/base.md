# Prompt 15 – Raporlar Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/reporting.md](../../screens/reporting.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/reporting.md](../../../docs/modules/reporting.md)

## Amaç
Rol bazlı istatistik ve grafik ekranı (S22).

## Ön Koşul
`fl_chart` paketinin eklenmesi kullanıcı tarafından onaylanmalı ve `03-technical-architecture.md`
teknoloji tablosuna eklenmeli.

## Bağlam
- `docs/modules/reporting.md`
- `docs/05-ui-ux-guidelines.md` §7 S22
- `docs/04-database-design.md` §6

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [reporting.md](../../../docs/modules/reporting.md) §1–2 |
| Veri modeli ve koleksiyonlar | Kendi koleksiyonu yok; `count()` sorgularıyla sayar – `modules/reporting.md` §3 |
| Sınıflar, use case'ler | [reporting.md](../../../docs/modules/reporting.md) §4 |
| İş kuralları ve backend işlemleri | [reporting.md](../../../docs/modules/reporting.md) §6 |
| Ekranlar | [screens/reporting.md](../../screens/reporting.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [reporting.md](../../../docs/modules/reporting.md) §8 |
| Diğer modüllerle ilişkiler | [reporting.md](../../../docs/modules/reporting.md) §9 |
| Test senaryoları | [reporting.md](../../../docs/modules/reporting.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi raporları yapalım, grafik için fl_chart'ı ekledim onu kullan.

Kaç başvuru var, yüzde kaçı kabul edilmiş, ilanlar hangi sektörde, en çok başvuru alan 5 ilan hangisi,
bunlar görünsün. Hiç veri yoksa yüzde yerine "–" yazsın.

Sayıları alırken bütün kayıtları indirme, sadece sayısını al ki hızlı olsun. Testlerini de yaz.
```

## Kabul Kriterleri
_Testlerle doğrulandı; admin raporu 2 Ocak 2027'de telefonda görüldü._
- [x] Admin sistem geneli, şirket kendi, öğrenci kendi istatistiğini görüyor
- [x] T-REP testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-27
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 366 Flutter testi ve 62 güvenlik kuralı testi (1'i yeni: EK-42) geçti, kod analizi temiz, Android
  derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**.
- **Eklenen paket:** `fl_chart` ^1.3.2 (`03` teknoloji tablosuna yazıldı)
- **Oluşan dosyalar:** `lib/features/report/`, `lib/core/theme/chart_colors.dart`, `lib/core/widgets/refreshable_page.dart`;
  testler `test/features/report/`
- **Prompt'tan sapmalar ve nedenleri:**
  - `StatCardGrid` yerine ana sayfadaki `StatCard` ve `StatGrid` `core/widgets/`e taşınıp ortak kullanıldı.
  - `system_stats`, `company_stats` gibi toplu entity'ler yok; her kart kendi verisini okuyor, birinin hatası
    diğerlerini etkilemiyor.
  - Öğrenci raporu `count()` kullanmıyor; öğrencinin zaten okunan başvuru listesinden hesaplanıyor.
  - Çubuklar yatay: ilan adları dikey çubuğun altına sığmıyor. Pastada en büyük 5 sektörden sonrası "Diğer".
- **Dokümanda yapılan güncellemeler:** `03`, `05` §5 (S22'ye bütün roller girer), `modules/reporting.md` §4, `modules/dashboard.md`
