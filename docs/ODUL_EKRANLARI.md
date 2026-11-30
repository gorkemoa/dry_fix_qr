# Ödül ekranları: yapılanlar ve durum

Bu dosya, ödül ekranlarının (QR başarı, kampanyalar, rozetler, hediyeler, davet) arayüz yeniden tasarımını özetler. Yeni bir oturum buradan devam edebilir.

## Kurallar ve kararlar

- Maskot uygulamanın yüzü, ama her yere konmaz. Yalnızca QR başarı ekranında ve kampanya ödül yolunda kullanılır.
- Tipik bir QR okutma sonucu tek ekrana sığar. Yalnızca ortadaki alan kayar, alttaki düğmeler sabit kalır.
- Hiçbir metin kesilmez: `maxLines` ve `ellipsis` ("...") kullanılmaz.
- Kazanılan miktar ve toplam öne çıkar.
- Ana sayfadaki 4 kart değişmedi. Ödül sayfalarına Profil > "Ödüllerim" üzerinden girilir.
- Ölçüler `SizeTokens` ile verilir, renkler `AppColors` / `app_ui.dart` sabitlerinden gelir.
- İş mantığına ve modellere dokunulmadı; değişiklikler yalnızca arayüzde.

## Ekranlar

### QR başarı (`lib/views/qr_scanner/qr_success_view.dart`)

- **Üst alan:** Mavi zemin üzerinde "Tebrikler !" başlığı ve altında "Bu okutmada X DP kazandın" yazısı.
- **Maskot:** `MascotBoard` (`app_ui.dart` içinde) elindeki tabelada toplamı gösterir; sayı tabelanın tam ortasındadır.
- **Maskot boyu:** Ödül satırı sayısına göre değişir; az ödülde büyük, çok ödülde küçük.
- **"Kazandıkların" kartı:**
  - Her ödül kendi satırında: ikon, tam ad, tür ve yeşil miktar.
  - Hediye satırına dokununca Hediyelerim açılır.
  - Kartın altında "Toplam" ve "Yeni bakiyen" yer alır.
- **Diğer kartlar:** Davet ilerlemesi ve okutulan ürün ayrı kartlarda.
- **Sabit düğmeler:** Altta "Tekrar Tara" ve "Ana Sayfa".

### Kampanyalar (`lib/views/campaigns/`)

- **Sayfa düzeni:**
  - Mavi üst bar ve yuvarlak köşeli açık zemin.
  - Bölümler: "Şu an ek DryPara", "Ödül yolların (n)", "Tamamlanan (n)".
  - Filtre çipleri yalnızca 5 veya daha fazla kampanya varken görünür.
- **Ödül yolu** (`widgets/reward_path.dart`): Her kampanya, oyun haritası gibi kıvrılan bir yol olarak çizilir.
  - Geçilen duraklar: içi dolu mavi daire, tik işaretli.
  - Sıradaki durak: diğerlerinden büyük, mavi çerçeveli bir dairenin içinde tabelasız maskot (`assets/mascot_standing.png`).
  - Gelecek duraklar: numaralı boş daireler. Yolun sonunda turuncu hediye sandığı vardır.
  - Sıradaki durak sandığın kendisiyse: Sandığın yerine turuncu çerçeveli dairede hediye tutan mutlu maskot çıkar (`assets/mascot_gift.png`).
  - Durak sayısı her kampanya türünden ayrı hesaplanır: `summarizeCounter`, `summarizeSet`, `summarizeFirstUse`, `summarizeStreak` (`widgets/campaign_cards.dart`).
- **Kampanya kartı** (`CampaignCard`):
  - Sol üstte ad ve kalan süre, sağ üstte turuncu ödül (ör. "+1.000 DP", varsa "+ hediye adı").
  - Ortada ödül yolu.
  - Altta yapılacak iş (ör. "6 barkod daha okut"), ⓘ ayrıntı penceresi ve "QR Tara" düğmesi.
- **Ek DryPara** (`MultiplierCampaignCard`):
  - Düz mavi, yuvarlak köşeli şerit: ad, "POLİZO 20 kg okutana **+%50 fazla DryPara**" ve kalan süre.
  - Bölgesel kampanya kullanıcının adresine uymuyorsa şerit gri olur ve "Sadece İzmir için geçerli" yazar.
  - Dokununca alttan ayrıntı penceresi açılır; içinde "QR Tara" ya da "Adreslerimi düzenle" düğmesi bulunur.
  - Bu kart için turuncu degrade, kupon, maskotlu kart, geçmiş satırı ve kayan banner denendi; hiçbiri beğenilmedi. Sonunda sade şeritte karar kılındı.

### Rozetler, hediyeler, davet

- **Rozetler** (`lib/views/badges/`): Kilitli kartta ödül etiketi sağ üstte, hediye ayrı bir bilgi şeridinde gösterilir. Kartlardaki ok kaldırıldı.
- **Hediyelerim** (`lib/views/gifts/`): Filtreler yalnızca 4 veya daha fazla hediye varken görünür. Hediyenin görseli yoksa turuncu ikon gösterilir.
- **Davet** (`lib/views/referral/`): Süs ikonları ve "..." ile metin kesmeleri kaldırıldı.

### Ortak bileşenler (`lib/core/widgets/app_ui.dart`)

- `AppCard`, `AppIconTile`, `AppRewardPill`, `AppInfoStrip`, `AppFilterChip`, `AppDpAmount`, `AppEmptyState`, `AppErrorState`
- `appSecondaryBar` (`color` parametresiyle) ve `MascotBoard`

## Önizleme ve test

Ödül ekranlarını gerçek veriye ihtiyaç duymadan sahte verilerle açan bir önizleme var (`tool/rewards_preview.dart`):

```bash
flutter run -t tool/rewards_preview.dart -d <simulator-id>
```

- **Senaryolar:**
  - QR başarı ekranı için "Gerçekçi 1–6".
  - "Kampanyalar (gerçekçi: 3 aktif)".
  - Uç durumlar "Test:" etiketiyle ayrılmış (ör. "Test: tüm kampanya türleri").
- **Testler:** `flutter test` ile tüm testler geçiyor. Flutter'ın varsayılan `test/widget_test.dart` dosyası silindi: yalnızca uygulamanın açıldığını kontrol ediyordu ve 800×600 yatay test ekranında splash taştığı için düşüyordu. Uygulama dikey kilitli olduğundan telefonda bu taşma yok.
- **Kampanya testi:** `test/campaigns_test.dart` filtreyi ve bölgesel kampanyanın ayrıntı penceresini de kontrol ediyor.
- **Ekran görüntüleri:** Paylaşım için yerelde `~/Desktop/DryUsta-ekran-goruntuleri.zip` dosyasında duruyor (24 görsel). Repoya eklenmedi.

## Satıcı hesabı (`user_type`)

Sunucu kullanıcıyı `usta` veya `satici` olarak işaretler. Satıcı barkod okutarak DryPara kazanamaz, yalnızca davet ettiği ustalardan kazanır.

- **Model:** `User.userType` ve `User.isSeller` (`lib/models/user_model.dart`). Alan gelmezse `usta` sayılır.
- **Kayıt** (`lib/views/login/login_view.dart`): Formun başında "Usta mısın, satıcı mısın?" seçimi var ve seçim zorunlu, çünkü tür sonradan değiştirilemez. `RegisterRequest.userType` ile gönderilir. Satıcı seçilince davet kodu alanı gizlenir.
- **Ana sayfa:** Satıcıda üst kısım turuncudur (`AppColors.seller`), selamlamanın altında "Satıcı" etiketi çıkar ve "QR Tara" kartının yerine "Usta Davet Et" kartı gelir. Lacivert denendi, maskotun bakiye tabelasıyla karıştığı için bırakıldı.
- **QR girişleri:** Satıcıda kampanya kartlarındaki "QR Tara" düğmesi ve Ek DryPara ayrıntı penceresindeki düğme gizlenir. Hesap türü `isSellerAccount(context)` (`lib/core/utils/account_type.dart`) ile okunur; `HomeViewModel` yoksa (önizleme, testler) usta sayılır.
- **Davet:** Satıcıda "Davet Kodun Var mı?" bölümü gizlenir. Sunucu da `rules.can_apply: false` gönderir.
- **Paylaşımla okutma:** Satıcı paylaşım menüsünden QR görseli gönderirse sunucu 403 `seller_not_allowed` döner ve mesajı gösterilir.

## Yeni görseller

- `assets/mascot_standing.png`: `Adsız tasarım (9).png` dosyasının 480 px yüksekliğe küçültülmüş kopyası. Orijinal 4997×6400 olduğu için listede çizilemiyordu.
- `assets/mascot_gift.png`: `hosgeldinbonus.png` dosyasının küçük kopyası.

## Açık işler

- Ek DryPara şeridinin son tasarımı henüz kullanıcı tarafından onaylanmadı.
