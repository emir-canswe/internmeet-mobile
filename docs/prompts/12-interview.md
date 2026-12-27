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
- [ ] Mülakat planlanınca öğrencinin bildirimlerinde ve S14'te görünüyor – _S14 ve bildirim kaydı tamam; bildirim ekranı 13'te_
- [x] Online türde link olmadan kaydedilemiyor
- [x] T-INT testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-27
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 322 Flutter testi ve 58 güvenlik kuralı testi (5'i yeni: EK-34..38) geçti, kod analizi temiz, Android
  derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**; telefon bağlı olmadığı için bu sürüm kurulmadı.
- **Oluşan dosyalar:** `lib/features/interview/`, `lib/core/widgets/app_time_field.dart`; testler `test/features/interview/`
- **Prompt'tan sapmalar ve nedenleri:**
  - Batch yerine transaction kullanıldı; başvuru bu arada geri çekildiyse mülakat planlanmıyor.
  - S12 ve S19'a "Mülakat" bölümü eklendi. Bölüm router'da veriliyor; başvuru modülü mülakat modülünü tanımıyor.
  - S14'e S11'in üstündeki ikondan gidiliyor; ana sayfa (14) henüz yok.
- **Güvenlik kuralları:** Şirket mülakatın her alanını her an değiştirebiliyordu. Tarih, süre, link/adres, sonuç zamanı ve
  sonuçlanmış mülakat denetimi `firestore.rules`'a eklendi. Gerçek projeye **henüz yüklenmedi**.
- **Bilinen sınır:** Başvuru kabul ya da reddedilince planlanmış mülakat kendiliğinden iptal olmuyor; şirket S19'dan iptal eder.
- **Dokümanda yapılan güncellemeler:** `04` §3.15, `05` §2.2 ve S14, `06` §6, `modules/interview.md`
