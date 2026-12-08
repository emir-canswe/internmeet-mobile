# Prompt 10 – Staj İlanları, Arama ve Kayıtlı İlanlar Modülü

## Amaç
İlan CRUD, yayınlama/kapatma, arama + filtre + sayfalama, ilan detayı, kayıtlı ilanlar, kariyer merkezi kaldırma.

## Bağlam
- `docs/modules/internship-posting.md`
- `docs/04-database-design.md` §3.12, §3.16, §6
- `docs/05-ui-ux-guidelines.md` §7 (S06, S07, S13, S16, S17)
- `features/system_data`, `features/company/domain`

## Prompt
```text
[Ortak Kurallar]

Görev: features/posting modülünü internship-posting.md §4'e göre yaz.

1. domain: Posting entity'sinde isOpenForApplication getter'ı (POST-R5) – tek hesaplama yeri.
   SearchKeywordBuilder (POST-R4, Türkçe küçük harf dönüşümü: İ→i, I→ı).
2. data: get_published_postings → status == published + deadline > now + filtreler + startAfterDocument
   ile 20'şer sayfalama (POST-R11). Sorgular 04 §6 indeksleriyle uyumlu olsun.
3. Yayınla/kapat batch: ilan + companies.activePostingCount (POST-R3). POST-R8, POST-R9 validasyonları.
4. Kariyer merkezi kaldırma: closed/by_career_center + bildirim + audit log (POST-R10).
5. Kayıtlı ilan toggle (POST-R12).
6. Ekranlar: S06 (SearchFilterBar + filtre bottom sheet + sonsuz kaydırma), S07 (rol ve duruma göre
   alt buton – 05 §7 S07'deki tüm durumlar; "Başvur" butonu şimdilik ApplyButton placeholder callback'i),
   S13, S16 (3 sekme), S17 (taslak/yayınla).
7. Testler: T-POST-01..04, T-POST-06, T-POST-07.
```

## Kabul Kriterleri
- [ ] Misafir ilan listesini görüyor, filtre ve arama çalışıyor
- [ ] Onaysız şirkette "Yayınla" pasif; onaylıda ilan yayına giriyor ve listede görünüyor
- [ ] 25 ilan varken liste kaydırılınca ikinci sayfa yükleniyor
- [ ] T-POST testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
