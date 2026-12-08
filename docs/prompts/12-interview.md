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

Görev: features/interview modülünü interview.md §4'e göre yaz.

1. INT-R1..R8 kurallarını use case'lerde uygula; her planlama/güncelleme/iptal öğrenciye bildirim (batch).
2. S20: tarih + saat seçici (geçmiş tarih kapalı), tür seçimine göre link/adres alanı, düzenleme modunda
   "İptal et" ve (tarih geçmişse) "Sonuç gir".
3. S14: yaklaşan / geçmiş ayrımı; link dokununca url_launcher yerine panoya kopyala + SnackBar
   (yeni paket ekleme – dokümanda yok).
4. S19'daki "Mülakata çağır" butonu başvuruyu interview yapıp S20'ye yönlendirsin.
5. Testler: T-INT-01..05.
```

## Kabul Kriterleri
- [ ] Mülakat planlanınca öğrencinin bildirimlerinde ve S14'te görünüyor
- [ ] Online türde link olmadan kaydedilemiyor
- [ ] T-INT testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
