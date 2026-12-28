# Günlük oyunlar planı: her gün başka oyunlar

Durum: 1.-4. maddeler yapıldı (27 Aralık 2026); 5. madde yayından sonra.

## Bugün neden hep aynı geliyor
- Her gün aynı 7 oyun, aynı sırada, aynı kurallarla duruyor. Yalnız içindeki resimler değişiyor.
- Günün Bulmacası her gün "nesne bul". Sahneyi yalnız bitirilen bölümlerden seçiyor; yeni oyuncuda bir iki sahne dönüp duruyor.

## Yeni düzen
1. **Günün Bulmacası'nın türü her gün değişir:** Nesne Bul, Yapboz, Farkı Bul, Tarihi Mahjong. Aynı tür iki gün üst üste gelmez. Seri ve ödülü aynı kalır.
2. **Her gün 3 küçük oyun açılır**, diğerleri o gün görünmez. Havuz: Hafıza Kartları, Kelime Tahmini, Resimli Sudoku, Kayıp Nesne, Hazine Avı, Gölge Eşleştirme ve iki yeni: mini Yapboz, mini Mahjong. Bir oyun iki gün üst üste gelmez, o günün bulmacasıyla da aynı olmaz.
3. **Günün yeri:** küçük oyunların resimleri o gün bir yerden gelir (ör. "Bugün Ayasofya günü"). Nesneler zaten yerlere göre ayrılı, yeni resim gerekmez. Oyuncu en az 3 yer gördükten sonra başlar; önce bütün nesneler karışık gelir.
4. **Yarın ne var:** ekranın altında yarının oyunları görünür, geri gelmek için sebep olur.
5. **Kural çeşitleri (ikinci adım):** her oyunun 2-3 çeşidi olur ve sırayla gelir. Örnek: Hafıza'da resim ile adını eşleştirme, Kelime'de yer adları, Sudoku'da daha az ipucu.

## Nasıl programlanır
- Günün programı tarihten hesaplanır: gün numarası karıştırmanın tohumu olur. İnternet ve sunucu gerekmez, aynı gün herkes aynı oyunları görür, ekran yeniden açılınca değişmez.
- Küçük oyunlar: dünün 3 oyunu elenir, kalanlardan en uzun süredir gelmeyenler öne alınarak 3'ü karışık seçilir. Havuz 6'da kalsaydı aynı iki üçlü sırayla dönerdi; 8 oyunla üçlüler sürekli değişir.
- Sahne, bitirilen bölümler arasından en uzun süredir gelmeyendir. Hiç yer görmemiş oyuncuya Farkı Bul günü yerine başka bir tür gelir; görmediği yerin sahnesi gösterilmez.
- Yeni bir oyun ya da yer eklenince havuza kendiliğinden girer.
- Test: 365 gün hesaplanır; üst üste tekrar olmadığı ve her oyunun birbirine yakın sıklıkta geldiği denetlenir.

## Değişmeyenler
- İlk oyun ücretsiz, 2. ve 3. oyun reklamla. Seri ödülleri aynı.

## Bilinmesi gereken
- Küçük oyun sayısı 6'dan 3'e inince günde en çok 18 yerine 9 ödüllü oyun olur; reklamla açılan oyun da 12'den 6'ya iner. Günlük altın düşmesin diye küçük oyunların ödülü 1,5 katına çıkarılır.

## Sıra
1. Günün programı, 3 küçük oyun, günün yeri, "yarın" satırı (yayından önce).
2. Günün Bulmacası'nın dört türü (yayından önce).
3. Kural çeşitleri (yayından sonraki güncelleme).
