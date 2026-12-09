# Prompt 12 – Mülakatlar Modülü

## Amaç
Mülakat planlama, güncelleme, iptal, sonuç girme; öğrencinin mülakat listesi.

## Bağlam
- `docs/modules/interview.md`
- `docs/04-database-design.md` §3.15
- `docs/05-ui-ux-guidelines.md` §7 (S14, S20)
- `features/application/domain`, `features/notification/domain`

## Prompt
```text
[Ortak Kurallar]

Mülakat modülünü yazalım: features/interview, interview.md §4'teki gibi.

1. INT-R1'den R8'e kadar kuralları use case'lerde uygula. Her planlama, güncelleme ve iptalde öğrenciye
   bildirim gitsin (aynı batch'te).
2. S20: tarih ve saat seçici (geçmiş tarih seçilemesin), türe göre link ya da adres alanı, düzenlerken
   "İptal et" ve tarih geçmişse "Sonuç gir".
3. S14: yaklaşan / geçmiş diye ayır. Linke dokununca panoya kopyalasın + SnackBar göstersin
   (url_launcher ekleme, dokümanda yok).
4. S19'daki "Mülakata çağır" butonu başvuruyu interview yapıp S20'ye götürsün.
5. T-INT-01..05 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Mülakat planlanınca öğrencinin bildirimlerinde ve S14'te görünüyor
- [ ] Online türde link olmadan kaydedilemiyor
- [ ] T-INT testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
