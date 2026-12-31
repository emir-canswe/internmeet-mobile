# Prompt 09 – Şirket Yönetimi Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/company.md](../../screens/company.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/company-management.md](../../../docs/modules/company-management.md)

## Amaç
Şirket profili oluşturma/güncelleme, kariyer merkezi onay/red akışı, herkese açık şirket sayfası.

## Bağlam
- `docs/modules/company-management.md`
- `docs/04-database-design.md` §3.10–3.11
- `docs/05-ui-ux-guidelines.md` §7 (S08, S15, S21)
- `features/notification/domain` (NotificationFactory, addToBatch), `features/user_management/domain` (AuditLogRepository)

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [company-management.md](../../../docs/modules/company-management.md) §1–2 |
| Veri modeli ve koleksiyonlar | `companies`, `company_members` – `04` §3.10–3.11 |
| Sınıflar, use case'ler | [company-management.md](../../../docs/modules/company-management.md) §4 |
| İş kuralları ve backend işlemleri | [company-management.md](../../../docs/modules/company-management.md) §6 |
| Ekranlar | [screens/company.md](../../screens/company.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [company-management.md](../../../docs/modules/company-management.md) §8 |
| Diğer modüllerle ilişkiler | [company-management.md](../../../docs/modules/company-management.md) §9 |
| Test senaryoları | [company-management.md](../../../docs/modules/company-management.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
[Ortak Kurallar]

Şirket modülünü yazalım: features/company, company-management.md §4'teki gibi.

1. Şirket oluşturma tek batch'te olsun: companies + company_members + users.companyId (COMP-R1).
   COMP-R2 kontrolünü de yap.
2. Onay ve red de tek batch: şirket alanları + bildirim (NOT-R3) + audit log (COMP-R4, COMP-R5).
3. Reddedilen şirket düzenleyip tekrar gönderebilsin: rejected → pending (COMP-R6).
4. Şirket adı, sektörü ya da şehri değişirse ilanlardaki kopyaları da batch ile güncelle (COMP-R7).
   internship_postings sorgusunu bu modülün data katmanında yap, posting feature'ına bağımlılık ekleme.
5. T-COMP-01..04 ve T-COMP-06 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Yeni şirket `pending`; kariyer merkezi onaylayınca şirket sahibine bildirim düşüyor (testte doğrulandı; gerçek
  projede denenmedi, bildirim ekranı 13'te)
- [ ] `audit_logs`'ta `company.approved` kaydı var (testte doğrulandı; gerçek projede denenmedi)
- [x] Reddedilen şirket düzenleyip tekrar gönderince `pending` oluyor (widget ve kural testi)
- [x] T-COMP testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-26
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 208 Flutter testi (32'si yeni) ve 45 güvenlik kuralı testi (2'si yeni) geçti, `flutter analyze`
  kontrolü temiz, Android derlemesi başarılı. Gerçek Firebase ile telefonda **henüz denenmedi**.
- **Oluşan dosyalar:** `lib/features/company/`, `notification_writer(_impl).dart`, `audit_log_repository_impl.dart`,
  `lib/core/widgets/form_page_layout.dart`, `lib/core/widgets/info_row.dart`; testler `test/features/company/`
- **Prompt'tan sapmalar ve nedenleri:**
  - Şehir ve sektör, yalnızca şirketin eski değerini taşıyan ilanlarda güncelleniyor. Her ilanın kendi şehri var; hepsini
    değiştirmek, Ankara'daki şirketin İstanbul ilanını bozardı.
  - `FirestoreBatchWriter` artık işlemleri biriktirip transaction ile yazıyor: yine "ya hepsi ya hiçbiri", ama bağlantı
    yokken beklemek yerine hata veriyor.
  - `addToBatch`, `NotificationRepository`'den ayrılıp `NotificationWriter` arayüzü oldu.
  - Logo yok (dosya yükleme kapsam dışı); şirketin baş harfi gösteriliyor.
- **Sonraki prompt'a kalan:** Şirket sayfasındaki ilan listesi ve ad değişince arama kelimelerinin yenilenmesi (10).
- **Bilinen sınır:** Herkese açık sayfa vergi no ve adresi göstermiyor, ama ikisi de aynı dokümanda olduğu için onaylı
  şirketin dokümanını doğrudan okuyan biri görebilir. Firestore kuralları alan bazında okuma kısıtlayamaz.
- **Dokümanda yapılan güncellemeler:** `05` §3, S08, S15; `modules/company-management.md` §4, §6, §8;
  `modules/notification.md` §4; prompt 10 ve prompt 13
