# Efes planı: 5 yer, 30 bölüm

Durum: 31 Aralık 2026. 1-4. yerler bitti ve beğenildi. Sırada 5. yer (Artemis Tapınağı).

Efes Roma dönemindeki sağlam hâliyle çizilir, yıkıntı olarak değil. İnsan yoktur. Yazı, dinî sembol, domuz ve gerçek marka çizilmez; Artemis'in tapınma heykeli de gösterilmez. Şehir indirilen paketle gelir (`docs/sehir-paketleri.md`).

## Düzen
Her yer 6 bölümdür: 1 nesne bul (1. sahne), 2 yapboz (kendi resmi), 3 nesne bul (2. sahne), 4 tarihi mahjong (yerin kendi nesnelerinden 32 taş), 5 nesne bul (3. sahne), 6 farkı bul (1. sahne). Haritada yol limandan başlar: Agora, Tiyatro, Kütüphane, Yamaç Evler, Artemis Tapınağı.

Nesnelerin hiçbiri oyundaki 848 nesneyle ya da birbiriyle aynı değildir. Her sahnede ilk 15 nesne kolay, sonraki 6 orta, son 4 zordur.

**Değişmez kural:** Aynı nesne oyunun hiçbir iki arama bölümünde aranmaz. Ölçü ad değil, tür ve görünüştür: serçe bir bölümde varsa başka bölümde serçe olmaz, kartal olabilir. Her yeni liste, çizimden önce bütün şehirlerin listeleriyle `tool/scenes/twins.py` ile karşılaştırılır; `test/content/no_repeated_objects_test.dart` bunu denetler, eş anlamlı nesneler `test/content/same_things.txt` dosyasındadır. Kural yalnız gizli nesne aramayı bağlar. Bu yüzden değişen 68 nesne `tool/scenes/degisen_nesneler.txt` dosyasında.

## Hikâye
Madalyon Efes'i göstermişti. Bu kez Gölge kaçmaz: oyuncuya mektup bırakıp yol gösterir. Ailesinden kalan 5 eser Efes'e dağılmıştır. Her eserin arkasında **Arılı Mühür**'ün bir dilimi vardır; mühür tamamlanınca Kapadokya'nın yolu görünür. Eserler uydurmadır, oyun bunu söyler.

## 1. Ticaret Agorası
Limandan gelen malların satıldığı, kenarı yaklaşık 111 metre olan kare çarşı.
- Eser: **Arılı Terazi**: tunç bir terazi, kefesinde bir arı.
- Yapboz resmi: Çarşı meydanı, gün batımında yukarıdan (liman kapısı E01B ile aynı yer olurdu).

### E01A: Sütunlu avlu ve dükkânlar
- **Kolay (15):** Kantar, Şarap testisi, Zeytin kâsesi, Balık sepeti, Siyah üzüm, Midilli, Sarılı halı, Mandalina, Çörek, Marul, Pişmiş toprak at, Petek bal, Asma yaprağı, Karalahana, Ekmek bıçağı
- **Orta (6):** Kumru, Keçiboynuzu, Anahtar demeti, Deri cüzdan, Kızılcık dalı, Kerevit
- **Zor (4):** Bronz arı, Toga iğnesi, Cam boncuk, Sığırcık

### E01B: Liman kapısı ve mal yığınları
- **Kolay (15):** Kadırga maketi, Tahta sandalye, Katır, Plaj topu, Ton balığı, Sörf tahtası, Deri bavul, Bergamot, Şeker kamışı, Dev midye kabuğu, Çarkıfelek meyvesi, Patates, Bakır külçe, Dalgıç paleti, Megafon
- **Orta (6):** Müren, Kıskaç, Su terazisi, Nohut kesesi, Fener balığı, Morina balığı
- **Zor (4):** Çiyan, Pirinç perçin, Mersin dalı, Dikenli deniz salyangozu

### E01C: Dokumacı ve boyacı dükkânı
- **Kolay (15):** Dokuma tezgâhı, Eşarp, Yastık, Battaniye, Mor kumaş topu, Boya küpü, Tunik, Kasket, Çamaşır tahtası, Kadife kese, Bornoz, Yelek, İp yumağı kutusu, Kökboya kökü, Çiçek sepeti
- **Orta (6):** Terzi kalıbı, Kemik düğme, Bebek patiği, Çizgili gömlek, Papağan tüyü, Püsküllü çanta
- **Zor (4):** Güve, Kol düğmesi, Dikiş iğnesi, Dokuma ağırlığı

## 2. Büyük Tiyatro
Panayır Dağı'nın yamacında, yaklaşık 24.000 kişilik dev tiyatro.
- Eser: **Gümüş Maske**: yarısı gülen, yarısı ağlayan bir oyuncu maskesi.
- Yapboz resmi: Üst sıralardan sahneye ve denize bakış.

### E02A: Seyirci sıraları ve sahne
- **Kolay (15):** Kitara, Çift kaval, Mermer büst, Trampet, Kraliyet pelerini, Tüylü miğfer, Tahta basamak, Akçaağaç yaprağı, Alageyik, Yaban keçisi, Klaket, Tahta kürsü, Güneş diski, Gümüş sürahi, Timbal
- **Orta (6):** Karatavuk, Biberiye dalı, Mermer ayak, Puma, Üç ayaklı sehpa, Bongo
- **Zor (4):** Ateş böceği, Kızılcık yaprağı, İspinoz, Yaban gülü

### E02B: Sahne arkası ve kostüm odası
- **Kolay (15):** Göz bandı, Korsan kancası, Peruk, Kovboy şapkası, Topuklu ayakkabı, Cadı şapkası, Dev burun, Sahte sakal, Zilli bilezik, Soytarı şapkası, Korsan şapkası, Ukulele, Makyaj fırçası, Boy aynası, Kukla sahnesi
- **Orta (6):** Paravan, Tüylü boa, Boya sürahisi, Kimono, Tuba, Pençe eldiveni
- **Zor (4):** Allık kutusu, Sahte bıyık, Halhal, Tırnak törpüsü

### E02C: Liman Caddesi'nden tiyatroya bakış
- **Kolay (15):** Savaş arabası, Banjo, Sokak lambası, Mermer bank, Begonya, Palmiye yaprağı, Emu, Çiçek kemeri, Bayrak direği, Su yalağı, Dalmaçyalı, Pazar tezgâhı, Badminton topu, Glayöl, Alıç
- **Orta (6):** Çöp kovası, Kuyu makarası, Obelisk maketi, Mermer balık, Küpe çiçeği, Yaban mersini
- **Zor (4):** Kumkuat, Karasinek, Deri bileklik, Bozuk para kutusu

## 3. Celsus Kütüphanesi
Yaklaşık 12.000 tomarlık, iki katlı ünlü cephesiyle Efes'in simgesi.
- Eser: **Gizli Tomar Kutusu**: yazısız, sütun desenli mermer bir kutu.
- Yapboz resmi: Akşam ışığında cephenin sütunları.

### E03A: Ünlü cephe
- **Kolay (15):** Mermer aslan başı, Meşe yaprağı, Puhu, Çita, Sardunya, Flüt, Tahta iskele, Sombrero, Mermer deniz kızı, Gitar, İncir yaprağı, Çit kapısı, Çatı oluğu, Mermer küre, Bronz meşalelik
- **Orta (6):** Baştankara, Böğürtlen, Kapı halkası, Taş vazo, Kozalak, Kum kalesi
- **Zor (4):** Mozaik taşı, Kara kaplumbağası, Frenk üzümü, Mayıs böceği

### E03B: Okuma salonu
- **Kolay (15):** Fotoğraf makinesi, Abajur, Kitap sepeti, Komodin, Masa vantilatörü, Satranç veziri, Siyam kedisi, Tunç sfenks, Oyuncak robot, Kol saati, Avize, Sallanan sandalye, Duvar lambası, Evrak çantası, Pufla yastık
- **Orta (6):** Mühür yüzüğü, Pirinç kilit, Cetvel, Okuma taşı, Satranç piyonu, Çalar saat
- **Zor (4):** Kitap ayracı kurdelesi, Raptiye, İnce boyunlu şişe, Ginkgo yaprağı

### E03C: Yazı ve cilt atölyesi
- **Kolay (15):** Papirüs demeti, Papirüs bitkisi, Dolma kalem, Kalemtıraş, Boya rulosu, Cilt mengenesi, Not defteri, Tutkal kabı, Parşömen gergisi, Tahta damga, Mektup kutusu, Suluk, Asılı kâğıtlar, Mürekkep balığı kemiği, Kaz tüyü demeti
- **Orta (6):** Silgi, Ataş, Istampa, Kum serpme kabı, Bıçkı, Zımpara taşı
- **Zor (4):** Pastel boya, Tel zımba, Bant rulosu, Bakır tel

## 4. Yamaç Evler
Zengin Efeslilerin mozaikli, duvar resimli evleri.
- Eser: **Mozaik Yunus**: mavi cam taşlardan bir yunus levhası.
- Yapboz resmi: Mozaik tabanlı, resimli bir salon.

### E04A: Sütunlu avlu
- **Kolay (15):** Fıskiyeli havuz, Aloe vera, Sultan papağanı, Hercai menekşe, Mermer masa, Van kedisi, Ortanca, Nane saksısı, Koi balığı, Gül kemeri, Kedi maması kabı, Üç tekerlekli bisiklet, Sarnıç kovası, Defne dalı, Mermer çeşme aslanı
- **Orta (6):** Karahindiba, Limonata sürahisi, Bahçe hortumu, Hibiskus, Aslanağzı, Kapı zili
- **Zor (4):** Kamelya, Taş kurbağa, Su örümceği, Anemon

### E04B: Duvar resimli yemek salonu
- **Kolay (15):** Yemek kanepesi, Tavuk budu, Halka çörek, Meyve ayaklığı, Pasta dilimi, Peçete halkası, Künefe, Cam tabak, Turta, Kuşkonmaz, Şakayık, Balalayka, Liçi, Kaplıca bardağı, Pipet
- **Orta (6):** Nektarin, Muşmula, Tuz kâsesi, Kürdanlık, Krem karamel, Yenidünya
- **Zor (4):** Mozaik balık, Makaron, Fesleğen, Lolipop

### E04C: Ocaklı mutfak
- **Kolay (15):** Patates ezeceği, Taş fırın kapağı, Oklava, Baget, Şalgam, Rezene, Zeytinyağı şişesi, Tava, Sosis dizisi, Patlamış mısır, Kek kalıbı, Kahve kupası, Izgara, Sandviç, Kaşıklık
- **Orta (6):** Fasulye, Taze soğan, Ispanak, Makarna, Buz kalıbı, Kibrit kutusu
- **Zor (4):** Mercimek kavanozu, Çöl faresi, Maydanoz, Kekik

## 5. Artemis Tapınağı
Dünyanın yedi harikasından biri. Eski yazarlara göre 127 sütunu vardı; bugün tek sütun ayakta.
- Eser: **Altın Geyik**: ince boynuzlu altın bir geyik heykelciği.
- Yapboz resmi: Gün doğumunda kuşbakışı tapınak (koru sahnesinde tapınak zaten suya yansıyor).

### E05A: Sütun ormanı ve ön basamaklar
- **Kolay (15):** Karaca, Dağ keçisi, Bronz okçu yayı, Babun, Mermer kurna, Açelya, Yak, Kaşıkçı kuşu, Taş küp, Sütun kaidesi, Dağ gelinciği, Altın kupa, Kızılağaç dalı, Kütük, Kar leoparı
- **Orta (6):** Ağaç mantarı, Atmaca, Gümüş şamdan, Hanımeli, Taş yumurta, Fulya
- **Zor (4):** İpek kurdele, Kızıl yaprak, Ateş çiçeği, Çakmaktaşı

### E05B: Heykeltıraş atölyesi
- **Kolay (15):** Alçı at başı, Mermer kanat, Taş tokmağı, Demir kaldıraç, Mengene, Kil topağı, Alçı el, Pense, Kazma, Heykel altlığı, Çizim tahtası, Eşek semeri, Cıvata, Tahta manken, Alçı kovası
- **Orta (6):** Tornavida, Keser, Takım çantası, Kil bıçağı, Baret, Kum torbası
- **Zor (4):** Vida, Perçin çekici, Mermer burun, Somun

### E05C: Göletli kutsal koru
- **Kolay (15):** Kuğulu sandal, Koati, Saz kulübe, Gibon, Kapibara, Okapi, Ladin kozalağı, Köprü maketi, Piknik örtüsü, Okaliptüs dalı, Angut, Nilüfer yaprağı, Kamış demeti, Aksolotl, Vombat
- **Orta (6):** Guguk kuşu, Mimoza, Sümüklüböcek, Kaya kristali, Petunya, Frezya
- **Zor (4):** Gergedan böceği, İribaş, Ökse otu, Söğüt yaprağı

## Çizilecek resimler
| Ne | Kaç resim |
|---|---|
| 15 sahne (boş hâli, nesneli hâli, nesne simgeleri) | 45 |
| 5 yapboz | 5 |
| 5 değiştirilmiş resim (Farkı Bul) | 5 |
| 5 eser ve Arılı Mühür | 6 |
| Efes haritası | 1 |
| **Toplam** (düzeltme turları hariç) | **62** |

## Yazılmadan önce doğrulanacaklar
Bölüm sonu bilgileri tek tek kaynaktan doğrulanır. Şimdiden dikkat: tiyatronun kapasitesi kaynaklarda 17.000 ile 25.000 arasında değişir ("yaklaşık" yazılır). Kütüphanedeki çift duvar, evlerin ısıtması, liman caddesinin lambaları, sikkelerdeki arı ve UNESCO yılı bu aramada doğrulanmadı.

Kaynaklar: [Celsus Kütüphanesi](https://www.worldhistory.org/Celsus_Library/), [Büyük Tiyatro](https://ancienttheatrearchive.com/theatre/ephesus-modern-selcuk-turkey), [Yamaç Evler](https://austriaca.at/7355-7), [Ticaret Agorası](https://www.turkisharchaeonews.net/object/commercial-agora-ephesus), [Artemis Tapınağı](https://en.wikipedia.org/wiki/Temple_of_Artemis).

## 2. yer için doğrulanan bilgiler (30 Aralık 2026)
[Büyük Tiyatro](https://turkisharchaeonews.net/object/great-theatre-ephesus):
- Yapımı Hellenistik dönemde başladı. Claudius büyüttü, Nero zamanında iki katlı sahne binası yapıldı, üçüncü kat MS 2. yüzyıl ortasında eklendi.
- En çok 24.000 izleyici. Başka kaynaklar 20.000-25.000 der; "yaklaşık" yazılır.
- MS 2. yüzyıl ortasında güneş ve yağmura karşı tente eklendi; tiyatronun çatısı hiç olmadı.
- 359-366 arasındaki depremler üst sıraları yıktı. 8. yüzyılda tiyatro kentin savunmasının parçası oldu.
- Kente su getiren bir kanal, MS 2. yüzyıl başında üst sıraların içinden geçirildi.

[Liman Caddesi](https://turkisharchaeonews.net/object/arcadiane-harbour-street-ephesus):
- 500 metreden uzun, 11 metre geniş; iki yanında 5'er metrelik, mozaik döşeli, sütunlu yürüyüş yolları ve dükkânlar.
- Bir yazıta göre geceleri 50 lamba yanardı; Roma kentlerinde az görülen bir lükstü. (Yazıt geç dönemden: "2. yüzyılda" denmez.)
- İmparator Arcadius (395-408) depremlerden sonra yeniletti. Taşların altından atık su kanalları geçerdi.

[Salutaris yazıtı](https://www.researchgate.net/publication/333460020_A_Roman_financier's_Version_of_Euergetism_C_Vibius_Salutaris_and_Ephesos): MS 104, tiyatroda 568 satır. Altın ve gümüş heykelcikler alayla tiyatroya taşınırdı. Heykel sayısı kaynaklarda farklıdır, yazılmaz.

## 3. yer için doğrulanan bilgiler (31 Aralık 2026)

- Kütüphaneyi Aquila, babası Celsus için yaptırdı; Celsus salonun altındaki mezara gömüldü.
- Cephede göz yanılması var: ortadaki sütunlar daha uzun. Nişlerdeki dört heykelin asılları Viyana'da.
- Tomarları nemden korumak için duvarlar çift yapıldı. Yaklaşık 12.000 tomar vardı; eski dünyanın üçüncü büyük kütüphanesi sayılır.
- Cephe 1970-1978 arasında yeniden ayağa kaldırıldı; 20 milyon TL ve 20 YTL banknotlarının arkasındaydı.
- Yazılmadı: 25.000 dinarlık vakıf (kaynaklar uyuşmuyor).
- Kaynaklar: https://turkisharchaeonews.net/object/library-celsus-ephesus ve https://en.wikipedia.org/wiki/Library_of_Celsus

## Çizimde öğrenilenler

- Yüklenen resmi düzenleyen Gemini ayrıntıyı bulanıklaştırıyor. Düzeltme, sohbetteki resmin kendi "Düzenle" düğmesiyle yapılmalı.
- Her düzeltmeden sonra 25 nesne yeniden sayılmalı: istenmeden silinen nesne oluyor.
- Gemini bir düzeltmede komşu nesneyi de silebiliyor (rezene, yenidünya, su yürüyeni): her düzeltmeden sonra 25 nesne yeniden sayılır.
- Fark resmi: asıl dolu resim taban alınır, Gemini'nin değiştirdiği resimden yalnız on fark bölgesi taşınır (part2.py). Böylece listede olmayan fark kalmaz.
- Fark olarak suyun altındaki soluk nesne ya da kepenk aralığı seçilmez, oyunun ölçüsüne göre küçük kalır.

## 4. yer için doğrulanan bilgiler (31 Aralık 2026)

- Evler çoğunlukla MS 1-2. yüzyıldan; 2. Yamaç Ev'de üç terasa yayılmış altı konut var. Odalar penceresizdi, ışık iç avludan gelirdi.
- Bütün evlerde akan su, avluda çeşme vardı; yerden ısıtma hamamlardaki gibiydi.
- 6. konutun mermer salonu 178 m²; duvarlarından 120.000 parça bulundu, yaklaşık %90'ı duruyor. Ev, Gaius Flavius Furius Aptus ailesinindi.
- Duvarlarda kazınmış gladyatör ve hayvan çizimleri, şiirler ve yaklaşık 30 fiyat listesi var: soğan 3 as, hamam girişi 12 as.
- MS 262 depremi ve yangını evlerin sonunu getirdi. Depremde duvara takılmayı bekleyen mermer levhalar bulundu.
- Yazılmadı: evlerin 7. yüzyıla kadar kullanılması (kaynaklar uyuşmuyor), çatının yapım yılı.
- Kaynaklar: https://turkisharchaeonews.net/object/terrace-houses-ephesus ve https://world-archaeology.com/features/ephesus-4
- Yeniden doğrulandı: birçok evde kuyu ya da sarnıç; mermer salon Hadrianus'un ilk yıllarında süslendi (yaklaşık MS 119-121) ve yemek salonuydu; listede Karaman kimyonu yarım as; depremden sonra bölge onlarca yıl boş kaldı.

## 5. yer için doğrulanan bilgiler (31 Aralık 2026)

- Dünyanın yedi harikasından biri. Son tapınak yaklaşık 137 x 69 m, 18 m yüksek, 127 sütunlu (Wikipedia); öbür kaynakta 127 sütun, 17,65 m, 13 basamaklı kaide.
- MÖ 356'da Herostratos ünlü olmak için tapınağı yaktı; Efesliler adının anılmasını yasakladı.
- Büyük İskender yeniden yapımın parasını ödemeyi önerdi. Efesliler "Bir tanrının başka bir tanrıya tapınak yapması yakışmaz" diyerek kibarca reddetti.
- Plinius'a göre depreme karşı bataklık zemine kuruldu; temelin altına koyun postu ve dövülmüş kömür serildi.
- Filozof Herakleitos'un tapınakta çocuklarla aşık oynadığı anlatılır. Tapınak, kaçanlara sığınaktı.
- Önceki tapınağın yapımına Lidya kralı Krezüs destek verdi; mimarlar Giritli Khersiphron ile oğlu Metagenes.
- Bugün parçalardan kurulmuş tek bir sütun ayakta. Yeri 1869'da John Turtle Wood'un ekibi buldu.
- Yazılmadı: arama süresi (6 yıl ile 60 yıl diye çelişiyor), sütunların nasıl taşındığı ve banka olduğu (kaynakta yok).
- Kaynaklar: https://en.wikipedia.org/wiki/Temple_of_Artemis ve https://turkisharchaeonews.net/object/temple-artemis-ephesus
