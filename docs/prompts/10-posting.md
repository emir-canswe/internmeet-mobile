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

İlan modülünü yazalım: features/posting, internship-posting.md §4'teki gibi.

1. domain → Posting entity'sinde isOpenForApplication getter'ı olsun (POST-R5), başvuruya açık mı
   hesabı sadece burada yapılsın. SearchKeywordBuilder da yaz (POST-R4), Türkçe küçük harfe çevirirken
   İ→i, I→ı olmasına dikkat et.
2. data → ilan listesi: status == published + deadline > now + filtreler + startAfterDocument ile
   20'şer sayfalama (POST-R11). Sorgular 04 §6'daki indekslere uysun.
3. Yayınla / kapat tek batch: ilan + companies.activePostingCount (POST-R3). POST-R8 ve POST-R9
   kontrollerini de yap.
4. Kariyer merkezi ilan kaldırınca: closed / by_career_center + bildirim + audit log (POST-R10).
5. Kayıtlı ilan aç/kapa (POST-R12).
6. Ekranlar: S06 (arama + filtre bottom sheet'i + sonsuz kaydırma), S07 (05 §7 S07'deki bütün durumlara
   göre alttaki buton değişsin; "Başvur" şimdilik ApplyButton'da placeholder callback olsun), S13,
   S16 (3 sekme) ve S17 (taslak kaydet / yayınla).
7. 09'dan kalan iki iş: S08'de şirketin yayındaki ilanlarını listele; şirket adı değişince (COMP-R7)
   ilanların searchKeywords alanını da yenile.
8. T-POST-01..04, T-POST-06 ve T-POST-07 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Misafir ilan listesini görüyor, filtre ve arama çalışıyor
- [ ] Onaysız şirkette "Yayınla" pasif; onaylıda ilan yayına giriyor ve listede görünüyor
- [ ] 25 ilan varken liste kaydırılınca ikinci sayfa yükleniyor
- [ ] T-POST testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
