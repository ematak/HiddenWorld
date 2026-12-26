# Devam planı (25 Aralık 2026)

Tamamlanan: Sultanahmet'in 8 bölümü, İstanbul ve Türkiye haritaları, bilgi kartları, yeni açılış ekranı, logo ve simge.

## Adım 1: Oyunu tek konsepte indir (yapıldı, 25 Aralık 2026)
- Eski 20 çizim sahnesi ve 80 bölüm oyundan çıkar.
- Altın, ipuçları ve "reklamları kaldır" satın alımı korunur; yalnızca harita ilerlemesi sıfırlanır. Eski oyuncular bir kez "Yeni macera başladı!" mesajını görür.
- Mini oyunlar ve günlük bulmaca yeni sahnelerden beslenir.
- 8. bölümden sonra "Yeni yerler yakında" ekranı çıkar.

**Bitti sayılması için:** oyunda eski çizimden iz kalmaz, eski kayıtla açılan oyun sorunsuz çalışır.

## Hedef: 200 bölüm, karışık oyun türleri (26 Aralık 2026)
- Bölüm türleri beşli döngüyle gelir: nesne bul, farkı bul, nesne bul, yapboz, tarihi mahjong. İki nesne bulma turunun nesneleri tamamen farklıdır. Farklar nesnelerle dolu sahnededir ve ilk bakışta göze çarpmaz. Tarihi mahjong, üstünde eski eserler olan kalın taşlarla oynanır: dokunulan taş (üstü boş, sağı ya da solu açık) dört kutucuğa gider, orada aynısıyla buluşunca ikisi kaybolur; dört kutucuk dolarsa oyun biter. Taş kaydırılıp altına bakılabilir; ipucu, geri al ve karıştır toplam 4 ortak haktan harcar. Her oyun türünün kendi müziği vardır (`tool/audio/compose.py`). Farkı bulun zorluğu Yerebatan örneğindeki gibidir (kullanıcı onayladı).
- Yer de her bölümde değişir: 8 resimlik bir semtte aynı resim 8 bölüm sonra, başka bir türle döner. Resim sayısı 5'in katıysa sıra kaydırılır.
- Başlangıç kartı, bölüm sonu bilgisi ve merak sorusu her türde aynı kalır. Yer başına her ziyarete yeni bir bilgi yazılır.
- Harita alttan üste tek bir yol izler: Arasta, Dikilitaş, İbrahim Paşa Sarayı, Alman Çeşmesi, Yerebatan, sonra surdan içeri Topkapı. Her turda yol baştan yürünür. Tarih sırası bırakıldı (yollar birbirine karışıyordu); yüzyıl tabelada ve bilgi kartında kalır.
- Haritada ilk ziyaret sisi dağıtır, tabela 1/5, 2/5 diye dolar.
- Bölümlerin sırası ve ziyaret bilgileri `tool/scenes/visits.json` içindedir; resmi hazır olmayan bölüm atlanır. İlk üç turun 24 bölümünün tamamı oyunda. Dördüncü ve beşinci tur yazılmadı.
- Kaybedilen oyunda bir kez reklam izleyip devam edilir (mahjongda kutucuklar boşalır, taşlar karışır).
- El feneri bölümleri geri gelmez (anlaşılması zordu).

### İstanbul semtleri (32 yer, 39 resim, 5 ziyaretle 195 bölüm)
| Semt | Yerler | Resim |
|---|---|---|
| Sultanahmet | Mevcut 5 yer, Ayasofya, Sultanahmet Camii | 10 (8'i hazır) |
| Topkapı Sarayı | Hazine, Harem, Saray Mutfakları, Bağdat Köşkü | 8 |
| Çarşılar ve Eminönü | Kapalıçarşı, Mısır Çarşısı, Süleymaniye, Bozdoğan Kemeri, Sirkeci Garı, Galata Köprüsü | 6 |
| Beyoğlu | Galata Kulesi, Galata Mevlevihanesi, Çiçek Pasajı, Tünel | 4 |
| Boğaz | Dolmabahçe Sarayı, Ortaköy Camii, Rumeli Hisarı, Anadolu Hisarı, Beylerbeyi Sarayı, Kız Kulesi, Haydarpaşa Garı | 7 |
| Surlar ve Haliç | Yedikule Hisarı, Kariye, Tekfur Sarayı, İstanbul Surları | 4 |

- Haritalar: Türkiye, İstanbul (semtler), semt.
- Camiler dışarıdan ya da avludan gösterilir, nesneleri ona uygun seçilir (Kariye dahil).
- Sultanahmet ve Topkapı oyunla gelir. Sonraki semtler, oyuncu yaklaşınca paket olarak iner: Wi-Fi'da arka planda, yoksa boyutu söyleyip sorarak. İnen semt telefonda kalır.

### Sıra
1. Farkı bul, yapboz ve tarihi mahjongun birer örneği; kullanıcı hangilerinin kalacağına karar verir.
2. Sultanahmet'in bölümlerini bu düzene geçirmek, ikinci nesne listeleri.
3. 5-10 kişiyle deneme.
4. Topkapı ve kalan iki Sultanahmet resmi (toplam 18 resim, 90 bölüm).
5. İndirme yapısı ve yayın.
6. Semt semt güncellemeler, sonra Efes ve Kapadokya.

Aşağıdaki adımlar bu sıraya göre okunur; ayrıntıları geçerlidir.

## Adım 2: 5-10 kişiyle deneme
- Bakılacaklar: kaçıncı bölümde bıraktılar, hangi nesnede takıldılar, süre stres mi heyecan mı, bilgi kartlarını okudular mı.
- Zorluk ve süreler bu sonuca göre ayarlanır.

## Adım 3: Topkapı Sarayı (8 bölüm)
- Hazine, Harem, Saray Mutfakları, Bağdat Köşkü; her biri 2 bölüm.
- İstanbul haritasında yerleri hazır olduğu için Efes'ten önce gelir.
- Görselleri Gemini'ye Claude çizdirir ve kontrol eder; kullanıcı biten görselleri kaydeder.

## Adım 4: Geri getiren özellikler
- Müze: bölüm sonu bilgileri koleksiyon kartı olur, yer tamamlanınca ödül verir.
- Keşif noktası: resimdeki ünlü bir ayrıntıya dokununca kısa bilgi ve küçük altın ödülü.

## Adım 5: Yeni sürümü yayınla (16 bölümle)
- Mağaza adı, açıklama, simge ve ekran görüntüleri tarihî konsepte göre yenilenir.
- App Store alt başlığı eklenir.
- Önce Google Play kapalı testi, sonra iki mağaza.

## Adım 6: Yeni şehirler (güncellemelerle)
- Efes, sonra Kapadokya; her biri 8 bölüm ve kendi şehir haritası.
