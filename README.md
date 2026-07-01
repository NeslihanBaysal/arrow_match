# Bus Jam

SwiftUI ile yazılmış, sadece iOS hedefleyen bir "Bus Jam" tarzı bulmaca oyunu.

## Nasıl açılır

```bash
open BusJam.xcodeproj
```

Xcode'da `BusJam` şemasını seçip bir simülatörde çalıştırman yeterli. Proje dosyası [XcodeGen](https://github.com/yonaskolb/XcodeGen) ile `project.yml`'den üretiliyor; kaynak dosyalarını (klasör ekleme/çıkarma) değiştirirsen yeniden üretmek için:

```bash
xcodegen generate
```

## Oynanış

- Her araç bir renk ve bir ok yönü taşır. Aracın ok yönünde ızgara kenarına kadar önü boşsa dokunulabilir.
- Dokunulan araç **bekleme rafına** (7 slot) gider.
- Sıradaki otobüsün rengiyle eşleşen araçlar rafta otomatik olarak otobüse biner; otobüs dolunca bir sonraki otobüs sıraya gelir.
- Raf tamamen dolup ızgarada hâlâ araç kalırsa level kaybedilir.
- Izgara boşalıp raf da boşalınca level kazanılır ve bir sonraki level otomatik üretilir (level arttıkça ızgara büyür, renk çeşidi artar).

## Peron / Garaj kartları

Üstte 5 araç kartı var: 2'si varsayılan olarak açık, diğer 3'ü kilitli. Kilitli bir karta dokunmak ödüllü reklamı (rewarded video) tetikler; reklam tamamlanınca **tam olarak o bir kart** açılır. Kartlar kozmetiktir, oynanışı etkilemez; UserDefaults'ta kalıcıdır.

## Reklamlar (AdMob)

Proje şu an Google'ın herkese açık **test** ID'lerini kullanıyor, böylece kendi AdMob hesabın olmadan build alıp test edebilirsin:

- `GADApplicationIdentifier` → `project.yml` içinde
- Rewarded ad unit ID → `BusJam/Ads/RewardedAdManager.swift` içindeki `adUnitID`

**App Store'a göndermeden önce** yapman gerekenler:
1. [admob.google.com](https://admob.google.com) üzerinden bir uygulama ve rewarded ad unit oluştur.
2. Yukarıdaki iki test ID'sini kendi gerçek ID'lerinle değiştir.
3. `project.yml`'deki `SKAdNetworkItems` listesini Google'ın güncel [SKAdNetwork listesi](https://developers.google.com/admob/ios/choose-networks) ile karşılaştırıp genişlet.
4. `xcodegen generate` çalıştırıp projeyi yeniden üret.

## Proje yapısı

```
BusJam/
  Models/      CarColor, Direction, CarTile, Bus, Level
  Game/        LevelGenerator (prosedürel level üretimi), GameViewModel (oyun mantığı)
  Views/       Tüm SwiftUI ekranları
  Ads/         RewardedAdManager (AdMob)
  Persistence/ GarageStore (kart kilidi/seçimi, UserDefaults)
```
