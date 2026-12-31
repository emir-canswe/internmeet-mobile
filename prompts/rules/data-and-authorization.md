# Kural – Veri ve Yetki

```text
- Veritabanındaki isimleri veritabanı dokümanından aynen al, kendin isim uydurma. Bu isimler kodda da tek
  yerde dursun.
- Kim ne yapabilir yetki dokümanında yazıyor, ona uy.
```

**Kodda karşılığı:** `lib/core/constants/firestore_collections.dart`, `lib/core/services/permission_service.dart`,
`firestore.rules`. Modül modül ayrıntı: her modülün `authz.md` dosyası.
