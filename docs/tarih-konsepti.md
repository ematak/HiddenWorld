# Gizli Dünya: Tarihin İzinde (Faz 18 konsepti)

## Hikâye
Arkeolog Nuri Dede'nin yarım kalmış defteri torununun eline geçer. Defterin her sayfası bir tarihi yere götürür. Oyuncu her bölümde o yerin nesnelerini bulur, bölüm sonunda bir **eser kartı** kazanır ve defterin sayfasını tamamlar.

## Yapı
| Yer | Noktalar | Bölüm |
|---|---|---|
| 1. Sultanahmet | Hipodrom, Yerebatan Sarnıcı, Arasta Çarşısı, İbrahim Paşa Sarayı | 8 |
| 2. Efes | Celsus Kütüphanesi, Büyük Tiyatro, Yamaç Evler, Ticaret Agorası | 8 |
| 3. Kapadokya | Peri Bacaları, Yer Altı Şehri, Avanos Çömlekçisi, Mağara Ev | 8 |
| 4. Topkapı Sarayı | Saray Mutfakları, Hazine Odası, Harem, Bağdat Köşkü | 8 |

- **1 nokta = 1 sahne = 2 bölüm.** 1. bölüm A listesinden, 2. bölüm B listesinden. A ve B'de ortak nesne yok, yani **her bölümün nesneleri tamamen farklı.** Eski aynalanmış tekrarlar kalkıyor.
- Toplam **32 bölüm**. Sonraki güncellemelerde yeni yerler eklenir (Göbeklitepe, Truva, Pamukkale, Mısır, Roma…).
- **Dönem:** Sultanahmet ve Kapadokya bugünkü hâliyle ama insansız ve zamansız. Efes Roma dönemindeki canlı hâliyle (yıkıntı değil). Topkapı Osmanlı döneminde, saray kullanılırken.
- **Camiler ve ibadet alanları sahne yapılmadı.** İçlerine oyuncak ve eşya saklamak hoş karşılanmayabilir. Sultanahmet'te bu yüzden Hipodrom, Sarnıç, Arasta ve İbrahim Paşa Sarayı seçildi.

## Zorluk (her listede 25 nesne)
- **1-15 kolay (%60):** Dikkatli bakınca bulunur ama sırıtmaz: doğal yerinde, merkezde değil, sahnenin renklerinde.
- **16-21 orta (%25):** Daha küçük, gölgede, dörtte biri bir şeyin arkasında ya da yan yatmış.
- **22-25 zor (%15):** Gerçekten dikkat ister: küçük, rengi çevresine yakın ya da yarısı saklı. Şekli yine tanınır.
- **Her bölümde 25 nesnenin hepsi aranır.** Oyuncu akışa girer, son 3-4 nesnede takılır ve ipucu tam o anda işe yarar.
- **Nesneler kesinlikle yan yana olmaz:** aynı masada, rafta, tepside, sandıkta ya da sepette iki nesne bulunmaz; aralarında en az resim genişliğinin 1/8'i kadar mesafe olur. İçe alma aracı da mesafeyi ölçer, kuralı bozan görseli reddeder.
- Bir nesne resimde iki kez çizilmişse o görsel kullanılmaz, düzeltilir.

## Oyunun akışı
1. **Yer girişi:** Yerin ilk bölümünde kısa bir tanıtım ("Defterin bir sonraki sayfası…").
2. **Bölüm girişi:** Noktanın 2 cümlelik bilgi kartı, ardından "Başla". Zorlu ve Usta'da süre kartı bununla birleşir.
3. **Oyun:** Belirli bir süre hiçbir nesne bulunamazsa 1 can gider; her bulunan nesne süreyi baştan başlatır. Normal 45, Zorlu 30, Usta 25 saniye; ilk 2 bölümde ve el feneri bölümlerinde süre yok. İpucu, ipucu baloncuğu, yanlış dokunuş cezası ve el feneri bölümleri aynen kalıyor.
4. **Bölüm sonu:** Yıldızlar ve ödülün yanında **eser kartı** ("Biliyor muydun?"). Kart Müze'ye eklenir.
5. **Müze ekranı:** Toplanan eser kartları yer yer dizilir. Bir yerin 8 kartı tamamlanınca altın ve ipucu ödülü verilir.

## Kodda yapılacaklar (`phase-18-history` dalı)
- `history_plan.json` dosyasını uygulamanın içerik kaynağı yapmak: yerler, noktalar, giriş metinleri, eser kartları.
- Görsel içe alma aracını `images\tarihNN` klasörleri ve zorluk sırasına uygun hale getirmek (her bölüm 25 nesnenin hepsini sorar; yan yana nesne ve kopya kontrolü yapar).
- Haritayı yerlere göre yeniden düzenlemek (her yer bir dünya).
- Bölüm giriş kartı, bölüm sonu eser kartı ve Müze ekranı.
- **İlerleme taşıma:** Eski 20 sahne ve 80 bölüm kaldırılır. Oyuncunun **altını, ipuçları ve "reklamları kaldır" satın alımı korunur**, yalnızca harita ilerlemesi sıfırlanır. Açılışta bir kez "Yeni macera başladı!" mesajı gösterilir.
- Günlük bulmaca, hazine avı gibi mini oyunlar yeni sahnelerden beslenir; mantıkları değişmez.
- Mağaza metinleri, ekran görüntüleri ve ikon yeni temaya göre (görseller geldikten sonra).

## Senin yapacakların
1. `tool\scenes\GEMINI_TARIH_V6.md` dosyasındaki kurulum mesajıyla Gemini'de yeni sohbet aç.
2. **Önce yalnızca T01 (Hipodrom)** için önce sadece FULL'u üret ve bana göster; uygunsa kalan 4 görseli üret ve `images\tarih01` klasörüne koy. Tarzı ve zorluğu birlikte değerlendirip promptu gerekirse düzeltiriz. Sonra T02-T04 gelir.
3. `tool\scenes\TARIH_ICERIK.md` dosyasındaki bilgi metinlerini bir kez gözden geçir. Tarih ve rakamları dikkatle yazdım ama ikinci bir göz iyi olur.

## Açık kalanlar
- **Oyunun adı:** "Gizli Dünya: Tarihin İzinde" öneriyorum. Mağaza adı değişikliği yeni sürümle yapılır.
- Efes, Kapadokya ve Topkapı'nın nesne listeleri, o yerlere sıra gelince aynı kurallarla hazırlanır.

## Yeni görsel kuralı (23 Aralık 2026, T01 ile deneniyor)
- **Yapı başrolde:** Resmin en az üçte ikisi tarihi yapının kendisi, dıştan ya da içten; ilk bakışta tanınır. Tezgâh ve eşya yığını yok.
- **Her bölümün kendi resmi var:** 1 nokta = 2 görünüm. Hipodrom: Dikilitaş / Alman Çeşmesi. Yerebatan: ana salon / Medusa başları. Arasta: çarşı sokağı / çini dükkânı. İbrahim Paşa: cephe ve avlu / halı salonu. Nokta başına 6 görsel (her görünüm için FULL, EMPTY, ICONS).
- **Nesneler mimariye saklanır:** basamak, niş, çatlak, sütun dibi, sarmaşık. 25 nesne ve ayrı yer kuralı aynen kalır.
- **Keşif noktası:** Oyunda resmin ünlü bir ayrıntısına dokununca kısa bilgi ve küçük altın ödülü; bilgi açıkken süre durur.
- Deneme promptu: `tool/scenes/GEMINI_T01_YENI.md`. Onaylanınca `history_plan.json` ve üretici bu kurala göre değişir; eski prompt `ESKI_KULLANMA_TARIH_V6.md` adıyla duruyor, kullanılmaz.
- **Kamuflaj (T01 ilk deneme sonrası):** Yapı onaylandı ama nesneler çıplak taşta sergileniyordu. Artık önce **boş ve bol sarmaşıklı/yapraklı mekân** (EMPTY), sonra onun içine nesneler (FULL) çizdirilir. Her nesne çevresinin renginde ve şeklinde seçilir (parmaklıkta siyah şemsiye, mermerde beyaz güvercin); parlak renk yok, bir kısmı örtülü. Mesajlar: `T01_MESAJ_1_BOS.txt`, `T01_MESAJ_2_NESNELER.txt`.
