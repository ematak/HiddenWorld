# Devam planı (25 Aralık 2026)

Tamamlanan: Sultanahmet'in 8 bölümü, İstanbul ve Türkiye haritaları, bilgi kartları, yeni açılış ekranı, logo ve simge.

## Adım 1: Oyunu tek konsepte indir (yapıldı, 25 Aralık 2026)
- Eski 20 çizim sahnesi ve 80 bölüm oyundan çıkar.
- Altın, ipuçları ve "reklamları kaldır" satın alımı korunur; yalnızca harita ilerlemesi sıfırlanır. Eski oyuncular bir kez "Yeni macera başladı!" mesajını görür.
- Mini oyunlar ve günlük bulmaca yeni sahnelerden beslenir.
- 8. bölümden sonra "Yeni yerler yakında" ekranı çıkar.

**Bitti sayılması için:** oyunda eski çizimden iz kalmaz, eski kayıtla açılan oyun sorunsuz çalışır.

## Hedef: 200 bölüm, karışık oyun türleri (26 Aralık 2026)
- Bölüm türleri karışık gelir: nesne bul, farkı bul, yapboz, tarihi mahjong; aynı tür arka arkaya gelmez. Bir resimde yalnızca bir kez nesne aranır (kullanıcı kararı, 26 Aralık): aynı resimde ikinci arama, nesneler başka olsa da aynı bölüm gibi geliyordu. Farkı bul ve mahjong yerin resimlerini yine kullanır; yapbozun kendi resmi vardır (`assets/images/plays/*_puzzle.jpg`). 200 bölüm için yaklaşık 135 resim gerekir; bunların 35 kadarı nesnesiz, kolay yapboz resmidir. Farklar nesnelerle dolu sahnededir ve ilk bakışta göze çarpmaz. Tarihi mahjong, üstünde eski eserler olan kalın taşlarla oynanır: dokunulan taş (üstü boş, sağı ya da solu açık) dört kutucuğa gider, orada aynısıyla buluşunca ikisi kaybolur; dört kutucuk dolarsa oyun biter. Taş kaydırılıp altına bakılabilir; ipucu, geri al ve karıştır toplam 4 ortak haktan harcar. Her oyun türünün kendi müziği vardır (`tool/audio/compose.py`). Farkı bulda on fark vardır; her biri telefonda rahatça seçilir ve hiçbiri bir diğerinin yanında değildir (kullanıcı kararı, 26 Aralık: küçük ve yan yana farklar çok zordu). Değişen resmi Gemini çizer; `import_differences.py` küçük, silik ya da birbirine yakın farkı reddeder. Yapbozda hiçbir parça başta birleşik gelmez; ipucu bitince her oyunda ipucu alma ekranı açılır.
- Yer yer ilerlenir (kullanıcı kararı, 26 Aralık): bir yerin bütün bölümleri art arda oynanır, bitince yolun sıradaki yeri açılır. Aynı tür art arda gelmez; aynı resim de hiçbir zaman art arda gelmez (kullanıcı kararı, 27 Aralık): aynı resmin bölümleri yerin başına ve sonuna dağıtılır, araya başka resim, tek resimli yerde mahjong girer. Her yerde tam 6 bölüm vardır, 3 nesne bul ve 3 başka oyun, sırayla (kullanıcı kararı, 27 Aralık): 1 nesne bul (1. sahne), 2 yapboz (kendi resmi), 3 nesne bul (2. sahne), 4 tarihi mahjong, 5 nesne bul (3. sahne), 6 farkı bul (1. sahne). Böylece aynı sahne yalnızca 1. ve 6. bölümde görünür. Mahjong listede sahneyi değil, kendi taşlarını gösterir. `build_catalog.py` buna uymayan sırayı reddeder. Her bölümde yer değiştiren eski düzen haritada anlaşılmadı.
- Başlangıç kartı, bölüm sonu bilgisi ve merak sorusu her türde aynı kalır. Yer başına her ziyarete yeni bir bilgi yazılır.
- Harita alttan üste tek bir yol izler: Arasta, Sultanahmet Camii, Dikilitaş, İbrahim Paşa Sarayı, Alman Çeşmesi, Ayasofya, Yerebatan, sonra surdan içeri Topkapı. Yol bir kez, baştan sona yürünür. Tarih sırası bırakıldı (yollar birbirine karışıyordu); yüzyıl tabelada ve bilgi kartında kalır.
- Haritada ilk ziyaret sisi dağıtır; tabelada her bölüm için bir nokta vardır, bitince altın rengine döner.
- Bölümlerin sırası ve ziyaret bilgileri `tool/scenes/visits.json` içindedir; resmi hazır olmayan bölüm atlanır. On bir yerde 66 bölüm oyunda; Sultanahmet ve Topkapı Sarayı tamam (28 Aralık 2026). Kullanılmayan bölümlerin metinleri aynı dosyada `spare` altındadır.
- Kaybedilen oyunda bir kez reklam izleyip devam edilir (mahjongda kutucuklar boşalır, taşlar karışır).
- El feneri bölümleri geri gelmez (anlaşılması zordu).

### İstanbul semtleri (yer başına 6 bölüm: 3 sahne ve 1 yapboz resmi)
| Semt | Yerler | Yer |
|---|---|---|
| Sultanahmet | Mevcut 5 yer, Ayasofya, Sultanahmet Camii | 7 (hazır) |
| Topkapı Sarayı | Hazine, Harem, Saray Mutfakları, Bağdat Köşkü | 4 |
| Çarşılar ve Eminönü | Kapalıçarşı, Mısır Çarşısı, Süleymaniye, Bozdoğan Kemeri, Sirkeci Garı, Galata Köprüsü | 6 |
| Beyoğlu | Galata Kulesi, Galata Mevlevihanesi, Çiçek Pasajı, Tünel | 4 |
| Boğaz | Dolmabahçe Sarayı, Ortaköy Camii, Rumeli Hisarı, Anadolu Hisarı, Beylerbeyi Sarayı, Kız Kulesi, Haydarpaşa Garı | 7 |
| Surlar ve Haliç | Yedikule Hisarı, Kariye, Tekfur Sarayı, İstanbul Surları | 4 |

- Haritalar: Türkiye, İstanbul (semtler), semt.
- Camiler hem dışarıdan (avlu, bahçe) hem içeriden gösterilir (kullanıcı kararı, 26 Aralık). Nesneler camiye, külliyeye ve oradaki zanaatlara aittir. Kur'an, ayet, hat levhası ve dinî sembol aranacak nesne olmaz; mihrap, minber ve kutsal yazı üstüne nesne konmaz (Kariye dahil).
- Sultanahmet Camii ve Ayasofya denemeden önce eklenir. Nesne listeleri:
  - T05A Sultanahmet avlusu: ibrik, bakır leğen, su tası, tahta kova, pirinç musluk, kalıp sabun, kabak lifi, havlu, takunya, tespih, takke, seccade, boş rahle, misvak, mest, gülabdan, buhurdan, cam sürahi, kil küp, hurma, baston, çarık, para kesesi, ayakkabı çekeceği, serçe.
  - T05B Sultanahmet içi (ustalar): pergel, gönye, şakül, çekiç, keski, mala, ahşap tokmak, rende, törpü, kerpeten, dövme çivi, örs, zincir, makara, halat, el arabası, merdiven, kubbe alemi, renkli cam parçası, çini vazo, çini kâse, sedef kutu, lale, karanfil, sümbül.
  - T06A Ayasofya bahçesi (imaret): bakır kazan, kepçe, kevgir, sini, sahan, havan, elek, maşa, bakraç, sefer tası, tuzluk, pide, çorba kâsesi, şerbet bardağı, baklava, lokum, bal kavanozu, zeytin dalı, buğday başağı, incir, kuru kayısı, limon, badem, baharat çuvalı, davul tokmağı.
  - T06B Ayasofya içi (kütüphane): hokka, kamış kalem, tüy kalem, deri cilt, boş tomar, püsküllü ayraç, mühür mumu, altın varak, usturlap, güneş saati, gök küresi, sarık, kaftan, kuşak, gümüş ayna, şamdan, mum makası, minder, kilim, mangal, körük, kapı tokmağı, menteşe, devekuşu yumurtası, yavru kedi.
- Sultanahmet ve Topkapı oyunla gelir. Sonraki semtler, oyuncu yaklaşınca paket olarak iner: Wi-Fi'da arka planda, yoksa boyutu söyleyip sorarak. İnen semt telefonda kalır.

### Sıra
1. Farkı bul, yapboz ve tarihi mahjongun birer örneği; kullanıcı hangilerinin kalacağına karar verir.
2. Sultanahmet'in bölümlerini bu düzene geçirmek, ikinci nesne listeleri.
3. 5-10 kişiyle deneme.
4. Topkapı (4 yer, 24 bölüm). Sultanahmet Camii ve Ayasofya 3. adımdan önce biter.
5. İndirme yapısı ve yayın.
6. Semt semt güncellemeler, sonra Efes ve Kapadokya.

Aşağıdaki adımlar bu sıraya göre okunur; ayrıntıları geçerlidir.

## Adım 2: 5-10 kişiyle deneme
- Bakılacaklar: kaçıncı bölümde bıraktılar, hangi nesnede takıldılar, süre stres mi heyecan mı, bilgi kartlarını okudular mı.
- Zorluk ve süreler bu sonuca göre ayarlanır.

## Adım 3: Topkapı Sarayı (24 bölüm)
- Hazine, Harem, Saray Mutfakları, Bağdat Köşkü; her biri 6 bölüm.
- İstanbul haritasında yerleri hazır olduğu için Efes'ten önce gelir.
- Görselleri Gemini'ye Claude çizdirir ve kontrol eder; kullanıcı biten görselleri kaydeder.

## Adım 4: Geri getiren özellikler
Kullanıcı 27 Aralık 2026'da onayladı. Kalan görseller gelip 66 bölüm tamamlanınca yapılacak. 28 Aralık 2026 kararı: 11 yerin tamamına birden kurulur; ayrıntı `docs/kayip-eser-plani.md`. Aynı gün oyuna kuruldu, telefonda deneme bekliyor.
- Kayıp Eser: her yerin çalınmış bir eseri var. 6 bölümün her biri bir parça ve bir ipucu cümlesi verir; ipucu sonraki yeri merak ettirir. 6. bölümde eser birleşir ve Müze'ye girer. Eserler uydurmadır, oyun bunu söyler; gerçek tarih bilgileriyle karışmaz. Eser başına bir resim (11 resim).
- Altın nesne: bazı bölümlerde listede olmayan bir nesne kısa süre parıldar; yakalayan ek altın alır, kaçıran bir şey kaybetmez.
- Final bölümü: her yerin 6. bölümünde özel giriş, daha büyük ödül ve sandık.
- Yapılmayacaklar: daha sıkı süre, daha az can, oyuncular arası yarış.
- Müze: bölüm sonu bilgileri koleksiyon kartı olur, yer tamamlanınca ödül verir.
- Keşif noktası: resimdeki ünlü bir ayrıntıya dokununca kısa bilgi ve küçük altın ödülü.

## Adım 5: Yeni sürümü yayınla (66 bölümle)
- Oyunun yeni adı **Kayıp Eser** (kullanıcı kararı, 27 Aralık 2026). Mağaza adı: "Kayıp Eser: Tarihi Nesne Avı". Oyunun içine işlendi; mağaza metinleri, gizlilik politikası ve AdMob adı bu sürümle birlikte değişir.
- Yeni adla yayından önce Kayıp Eser 11 yerin hepsinde hazır olur; marka araştırması yapılır.
- Logo: kırık madalyon, üstünde lale (yıldız 28 Aralık 2026'da kullanıcının isteğiyle kaldırıldı); simge ve "KAYIP ESER" açılış yazısı oyunda (`art_source/opening/`). Mağaza görselleri, metinleri ve politika hazır (`docs/store/`, `docs/magaza-metinleri.md`, `docs/app-store-metinleri.md`); yayın günü girilecek (`docs/YAYIN.md`, 7. bölüm).
- 28 Aralık 2026 denetimi: 34 sahnenin 850 nesnesi tek tek görüldü, bozuk 10 nesne düzeltildi; resimler WebP oldu (deneme paketi 176 → yaklaşık 126 MB); eski kayıt yeni sürümle açıldı (altın, satın alma, ayarlar duruyor). Kalan: iPhone derlemesi ve telefonda son tur.
- Mağaza adı, açıklama, simge ve ekran görüntüleri tarihî konsepte göre yenilenir.
- App Store alt başlığı eklenir.
- Önce Google Play kapalı testi, sonra iki mağaza.

## Adım 5b: İndirme altyapısı (Faz 19)
- Kod hazır, telefonda deneme ve yayın yeri bekliyor: `docs/sehir-paketleri.md`. Sonraki güncellemede ayrıca Play'in kenardan kenara ekran önerisine bakılır.

## Adım 6: Yeni şehirler (güncellemelerle)
- Efes, sonra Kapadokya; her biri 8 bölüm ve kendi şehir haritası.
