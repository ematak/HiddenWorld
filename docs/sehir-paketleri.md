# Şehir paketleri (Faz 19)

İstanbul oyunla gelir. Sonraki şehirler, oyuncu sona yaklaşınca (son 12 bölüm) internetten iner. Wi-Fi'da kendiliğinden, yoksa boyutu söyleyip bir kez sorarak. İnen şehir telefonda kalır ve internetsiz oynanır.

## Nasıl çalışır?
- Oyun `https://ematak.github.io/kayip-eser/packs.json` listesine bakar. Liste her paketin adresini, boyutunu ve SHA-256 özetini söyler; paketin kendisi başka bir https adresinde durabilir. Liste yoksa oyun olduğu gibi sürer.
- Paket tek dosyadır (`.pack`) ve açılmadan okunur. Yarım kalan indirme kaldığı yerden sürer; özeti tutmayan dosya atılır.
- İnen şehir ancak haritaya dönünce oyuna katılır; oynanan bölümün altında hiçbir şey değişmez.
- Bir paket oyundaki dosyaların yerine geçemez, yalnızca ekler. Bölümleri çakışan ya da bozuk paket dışarıda kalır.
- Paketler telefon yedeğine girmez; yoksa Android'in 25 MB sınırı oyuncunun ilerlemesinin yedeklenmesini de durdururdu.
- Her şehrin kendi eserleri ve kendi madalyonu vardır; Müze'de alt alta görünür.

## Yeni şehir hazırlamak
1. Klasör: `pack.json`, `content.json`, `files/` (biçimi `tool/packs/build_pack.py` başında).
2. `python tool/packs/build_pack.py <klasör> <çıktı> <adres>` paketi ve listeyi yapar; eksik resim, çakışan bölüm ya da haritaya uymayan sıra varsa reddeder.
3. Yayınlanan sürüm değişmez; düzeltme için `version` artar. Yeni sürüm Wi-Fi'da sessizce iner, bir sonraki açılışta kullanılır.
4. Paket yeni bir oyun türü isterse `format` artar ve önce mağaza güncellemesi gerekir.

## Şehri yayınlamak
1. `HW_CITY` işleri bitince: `python tool/packs/build_pack.py cities/<id> build/packs/<id>_yayin https://github.com/ematak/kayip-eser/releases/download/<id>-<sürüm>`
2. `kayip-eser` deposunda `<id>-<sürüm>` etiketiyle yeni bir Release açılır, `.pack` dosyası eklenir ve yayınlanır.
3. Dosya indirilip özeti kontrol edildikten **sonra** `packs.json` güncellenir. Listede eski şehirler de kalmalıdır; araç yalnız verilen şehri yazar.

## Telefonda denemek
1. `python tool/packs/make_trial.py build/packs/trial`, sonra `build_pack.py build/packs/trial build/packs/out http://127.0.0.1:8000`. Deneme paketi hiçbir zaman yayınlanmaz.
2. `build/packs/out` klasöründe Range destekli bir sunucu, `adb reverse tcp:8000 tcp:8000`.
3. Deneme sürümü: `--dart-define=PACK_LIST=http://127.0.0.1:8000/packs.json --dart-define=NEAR_THE_END=999`. Derlemeye `--android-project-arg=trialApp=true` eklenirse Play sürümünün yanına ayrı bir uygulama ("Kayıp Eser Deneme") kurulur; oyuncunun ilerlemesine dokunmaz. Bu ayarlar yayın paketinde olmaz.

## Yayından önce
- [x] Liste ve paketler için yer (31 Aralık 2026): `ematak/kayip-eser` deposu. `packs.json` GitHub Pages'te, şehir dosyaları Releases'ta (indirme trafiği sınırsız, dosya başına 2 GB). Pages ticari site barındırmak için değildir; oraya yalnız küçük liste konur.
- [x] Gizlilik politikasına, şehir indirirken sunucunun IP adresini gördüğü yazıldı (31 Aralık 2026).
- [ ] Mağazalardaki veri formları buna göre gözden geçirilir.
- [ ] iPhone derlemesi (`AppDelegate.swift` değişti) Codemagic'te denenir.

## Yeni bir şehrin içeriği

Şehrin listeleri ve dosyaları `cities/<id>/` klasöründedir (örnek: `cities/efes/`). Resim kaynakları her zamanki gibi `art_source/drawn/` altındadır. `HW_CITY=<id>` verilince aynı araçlar oyunun yerine bu klasöre çalışır (`tool/scenes/city.py`):

1. `import_drawn.py`, `import_puzzles.py`, `import_differences.py`, `tool/ui/import_treasures.py`
   `import_differences.py` sahnenin içe alınmış halini kullanır: sahne her değiştiğinde ondan sonra yeniden çalıştırılır.
2. `build_map.py -- cities/<id>/map.json`
3. `build_catalog.py` → `cities/<id>/content.json`
4. `build_pack.py cities/<id> <çıktı> <adres>` → indirilen dosya

`test/content/` testleri `cities/` altındaki şehirleri de oyunun kendi bölümleri gibi denetler.

Resimler baştan 1530×2720 çizdirilir (yapbozlar da dikeydir, kare olmaz), küçük resim büyütülmez. İçe aktarmadan önce netlik İstanbul sahneleriyle karşılaştırılır: boyut doğru olsa da büyütülmüş resim yakınlaştırınca bulanık görünür.
