# ❄︎ Kar Fırtınası++ (SnowTale)

![macOS](https://img.shields.io/badge/macOS-13.0%2B-blue?logo=apple)
![Architecture](https://img.shields.io/badge/Arch-Universal%20(Apple%20Silicon%20%2B%20Intel)-brightgreen)
![Tech](https://img.shields.io/badge/Built%20With-Swift%20%2B%20SpriteKit-orange?logo=swift)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

Mac masaüstünüze etkileşimli bir kış ve Noel atmosferi ekler. Kar taneleri uygulama pencerelerinin, tam ekran içeriklerin ve Dock'un üzerinde süzülür; yüzeylerde birikir. Kartopu yapabilir, kardan adam oluşturabilir, masaüstü karakterleriyle etkileşebilir ve Noel Baba'nın ren geyikli kızağından düşen hediyeleri ağaçlara asabilirsiniz.

> Bu depo, açık kaynaklı [SnowTale](https://github.com/zeyu-snowtale/SnowTale) projesinin Türkçe geliştirme sürümüdür. Orijinal lisans ve üçüncü taraf içerik atıfları korunmuştur.

## ✨ Özellikler

- **Canlı kar yağışı:** Üç derinlik katmanında kar, kar tanesi boyutu, rüzgâr yönü ve kar yoğunluğu ayarları.
- **Fizik tabanlı kar birikimi:** Pencere üstlerinde, Dock'ta ve ekranın alt kenarında kar birikir.
- **Kartopu ve kardan adam:** Karları fareyle yuvarlayın; üç kartopunu üst üste getirerek kardan adam yapın.
- **Masaüstü karakterleri:** Köpek, penguen, ren geyiği, zencefilli kurabiye, kutup ayısı ve elf karakterleri.
- **Otomatik kar temizleme:** Farklı tasarımlara sahip kar temizleme araçları, hız ve çalışma aralığı ayarları.
- **Noel ağacı tasarım stüdyosu:** Ağaç boyutunu, ışık paletini, süs biçimini ve tepe yıldızını ayrı ayrı özelleştirin. Ağaçlar rüzgârda sallanır; hediyeler asıldıkça büyür ve özel efektlerle açılır.
- **Işık zincirleri:** Dört renk teması ve ayarlanabilir ışık ritmi.
- **Noel Baba ve ren geyikleri:** Ekrandan geçen kızak, zil sesleri ve hediye animasyonları.
- **Müzik kutusu:** Bilgisayarınızdan MP3 / M4A / WAV dosyası ekleyin.
- **Noel ekran koruyucusu:** Saat, tarih ve Noel'e kalan günleri gösteren kış temalı ekran.
- **Pil tasarrufu ve tam ekran algılama:** Animasyon yoğunluğunu azaltın veya tam ekran içeriklerin üzerinde kar yağışını kapatın.
- **Kar profilleri:** Hafif kar, normal kar, yoğun kar ve tipi arasında tek dokunuşla geçiş yapın.
- **Noel Gecesi modu:** Kar, ışıklar, ağaçlar, Noel Baba, müzik ve havai fişekleri tek tuşla etkinleştirin.
- **Etkileşimli kar küresi:** Masaüstündeki kar küresine dokunarak içindeki karı fizik animasyonlarıyla sallayın.
- **Sezonluk etkinlikler ve mini oyunlar:** Kış Festivali, 30 saniyelik Hediye Avı ve Kartopu Kapışması.
- **Yeni etkinlik karakteri:** Noel Baba'nın yardımcısı masaüstünüzde dolaşır.
- **Türkçe arayüz:** Kontrol paneli, bildirimler, hata mesajları, kurulum yönergeleri ve müzik bilgileri Türkçeleştirilmiştir.

> Not: Depo boyutunu makul tutmak için büyük ses dosyaları bu sürüme eklenmemiştir. Müzik kutusuna kendi MP3 / M4A / WAV dosyalarınızı ekleyebilirsiniz.

## 💻 Sistem gereksinimleri

- macOS 13.0 (Ventura) veya üzeri
- Apple Silicon (M serisi) veya Intel Mac
- Kaynak kodundan derlemek için Apple Xcode Command Line Tools

## 📦 Kurulum

### Intel Mac için hazır uygulama

Intel işlemcili Mac için yalnızca x86_64 mimarisinde derlenmiş DMG ve ZIP dosyalarını [Releases](https://github.com/emirex564-cyber/Kar-Firtinasi-Plus-Plus/releases/latest) sayfasından indirebilirsiniz. Apple Silicon ve Intel'i birlikte destekleyen evrensel sürüm için aşağıdaki kaynak kodu derleme adımlarını kullanın.

### Kaynak kodundan derleme

Önce Xcode Command Line Tools'u kurun:

```sh
xcode-select --install
```

Ardından depo klasöründe:

```sh
zsh make-app.sh
```

Uygulama varsayılan olarak `~/Applications/SnowTale.app` konumuna oluşturulur. Çalıştırmak için:

```sh
open ~/Applications/SnowTale.app
```

Hızlı derleme ve test için:

```sh
zsh build.sh
```

DMG kurulum dosyası oluşturmak için önce uygulamayı derleyin, ardından:

```sh
bash make-dmg.sh
```

## 🕹️ Kullanım

Uygulama çalıştığında menü çubuğunda kar tanesi simgesi görünür. Simgeye tıklayarak kontrol panelini açabilirsiniz.

Panelden kar yoğunluğu profillerini, rüzgârı, kar birikimini, Noel ağacı tasarımını, masaüstü karakterlerini, ışıkları ve müziği yönetebilirsiniz. Noel Gecesi, Kar Küresi, Hediye Avı, Kartopu Kapışması ve Kış Festivali kontrolleri de aynı paneldedir.

Noel ağacı bölümünde:
- **Ağaç ekle:** Masaüstüne yeni bir ağaç ekler.
- **Temizle:** Ağaçları animasyonla kaldırır.
- **Ağaç stili:** Klasik yeşil, buz mavisi ve altın temaları arasında geçiş yapar.
- **Yerleşim:** Dock, ekran altı veya her iki konumu seçer.

## 🛠️ Geliştirme

Proje Swift, AppKit ve SpriteKit ile geliştirilmiştir. Temel kaynak dosyaları `Sources/` klasöründedir; uygulama simgeleri, ekran koruyucu görseli ve müzikler `assets/` altında bulunur.

## 📜 Lisans ve atıflar

Bu proje MIT Lisansı ile dağıtılır. Orijinal SnowTale projesinin lisans koşulları ve telif bildirimleri `LICENSE` dosyasında korunmuştur.

- Orijinal proje: [zeyu-snowtale/SnowTale](https://github.com/zeyu-snowtale/SnowTale)
- Masaüstü kar yağışı fikri ve temel fizik yaklaşımı: [yike-shi/WINTER_IS_COMING](https://github.com/yike-shi/WINTER_IS_COMING)
- Orijinal SnowTale sürümündeki Noel müziklerinin bestecisi Kevin MacLeod — [incompetech.com](https://incompetech.com/), Creative Commons Attribution 4.0 (CC BY 4.0).

