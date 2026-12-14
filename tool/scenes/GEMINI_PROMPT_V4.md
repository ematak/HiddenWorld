# Gemini: 50 sahne, 200 bölüm (V4.3)

Bu prompt öncekilerin yerine geçer.

**Plan:** 50 sahne çizilir, her sahne 4 bölümde kullanılır. Her sahneye 25
nesne saklanır. Her bölüm bunlardan farklı bir seçimi arar (15, 18, 21 ve 25
nesne). Bir bölümde aranmayan nesneler, o bölümde sıradan eşya gibi durur.

Oyuncunun gördüğü sahne, Gemini'nin dolu resminin kendisidir. Nesneleri
Gemini saklar, ışığını ve gölgesini de o verir. Bulunan nesnenin yerini boş
resim doldurur. Tepside ise ikon sayfasındaki temiz, bütün çizim görünür.

**V4.3 (14 Aralık 2026, S11 denemesinden):** Gemini bazı nesneleri iki kez
çizdi: biri sahnenin eşyası gibi (raftaki ceviz, yan yana iki süt şişesi),
biri FULL B'de eski yerinde unutulmuş. FULL ve FULL B komutları artık
"aynı türden süs eşyası koyma" diyor ve son adımda her nesneyi saydırıyor.

**Nesne listeleri yenilendi (14 Aralık 2026, S11–S50):** Eski listelerde
altın anahtar, pusula, cep saati, taç gibi aynı nesneler 30–44 sahnede
tekrar ediyordu. Artık her sahnenin nesneleri çoğunlukla o ortama ait;
birkaç tane de sürpriz "yabancı" nesne var. 40 sahnede 821 farklı nesne
var ve hiçbir nesne 5 sahneden fazlasında geçmiyor. S01–S10 çizildiği için
değişmedi.

**V4.2 değişiklikleri (S01–S05 denemesinden):**
- Her FULL mesajının sonunda 25 nesnenin kontrol listesi var: Gemini bazı
  nesneleri hiç çizmiyordu.
- EMPTY mesajı silinecek 25 nesneyi tek tek sayıyor: bazı nesneler boş
  resimde kalıyordu.
- Aynı türden ikinci bir eşya yasak (iki çift terlik, iki taç gibi).
- FULL B: hiçbir nesne eski yerinde kalmıyor ve hiçbiri iki kez çizilmiyor.

**İlk denemeden öğrendiklerimiz (V4.1 değişiklikleri):**
- **Sıra değişti.** Önce sahne çizilir, sonra boş hâli, en son ikonlar.
  Gemini ikonları kendi çizdiği sahneye bakarak çizince ikon ile sahne birbirine
  daha çok benziyor.
- **Nesne sayısı 25'e indi.** Gemini 40 nesneyi tek resimde takip edemedi.
- **Mesajlar kendi başına yeterli.** Her komut, kuralların kısa bir özetini
  içinde taşıyor. Gemini kurulum mesajını unutsa bile doğru çizer.

## Nasıl kullanılır

Her sahne için dört mesaj gönderin, her mesajda bir blok:

1. **`SNN FULL` bloğu:** Sahne, nesneler saklanarak çizilir. Oyuncu bu resmi görür.
2. **`SNN EMPTY` bloğu:** Aynı resimden nesneler silinir.
3. **`SNN ICONS` bloğu:** Sahnedeki nesneler tek tek, macenta zemine çizilir.
4. **`SNN FULL B` bloğu:** Aynı oda, aynı nesneler başka yerlere saklanır.
   Sahne oyunda geri geldiğinde bu çizim kullanılır.

Dört görseli gönderdiğiniz sırayla tek bir klasöre kaydedin. Adlar önemli değil.

Başlarken:
1. Gemini'de **yeni bir sohbet** açın ve görsel üreten en iyi modeli seçin.
2. Aşağıdaki **kurulum mesajını** gönderin. Gemini yalnızca "Ready" demeli.
3. Her 3 sahnede bir yeni sohbet açın ve kurulum mesajını yeniden gönderin.

**Çözünürlük:**
- Görseli "indir / tam boyut" seçeneğiyle kaydedin. Ekran görüntüsü almayın.
- Gemini 1530 × 2720 civarında veriyor; bu yeterli. Araç resmi 2 kat büyütüp
  netleştiriyor.

**FULL gelince bakın:**
- **Konu doğru mu?** Bakkal istendiyse bakkal mı? Değilse:
  `This is not a corner grocery. Redraw S01 FULL as described in its brief.`
  (S01 ve konu adını sahneye göre değiştirin.)
- **Nesneler var mı?** Listedeki nesnelerin çoğu yoksa:
  `Many listed objects are missing. Redraw it with all 25 objects hidden in the picture.`
- **Nesneler fazla belli mi?** Hepsi en önde, açıkta ve tek başınaysa:
  `Hide the objects better: tuck some half behind other things, match their colors to what is around them, put some in shadow.`
- **Bir nesne iki kez mi çizilmiş?** (iki ceviz, iki limon sıkacağı gibi)
  Fazla olanı söyleyip sildirin:
  `There are two walnuts. Remove the one on the upper shelf, keep the other. Change nothing else.`
  (Nesneyi ve yerini değiştirin. FULL B için de aynısı geçerli.) Gözden
  kaçarsa sorun değil, içe aktarırken boş resimden yamayla silinir.
- **Renkler soluk mu?** Resim sararmış ya da kahverengi tek tonluysa:
  `Make the colors vivid and saturated, like a polished mobile game.`

**EMPTY gelince bakın:** Oda aynı oda mı, nesneler silinmiş mi? Değilse:
`Edit the S01 FULL image instead: remove only the hidden objects, change nothing else.`

**ICONS gelince bakın:**
- Zemin düz macenta mı, nesneler tek tek ve ayrı mı? Gemini yine bir sahne
  çizdiyse aynı ICONS bloğunu tekrar gönderin.

**Telif hakkı:** Gerçek karakterler, gerçek film afişleri, markalar ve logolar
kullanılmaz.

## Kurulum mesajı (tamamını kopyalayın)

```
You are my illustrator for a mobile hidden-object game. For each scene I
send four commands, one per message, and you draw exactly one image per
command. NN is the scene number.

- "SNN FULL" (with a brief and a numbered list of 25 objects): draw the
  scene with all 25 objects HIDDEN in it.
- "SNN EMPTY": edit the SNN FULL image and remove the 25 objects.
- "SNN ICONS": draw each of the 25 objects alone on a flat magenta
  background, as a grid: an icon sheet, never a scene.
- "SNN FULL B": edit the SNN EMPTY image and hide the same 25 objects
  again, every one in a new spot.

FULL SCENE RULES
Format: TALL VERTICAL PORTRAIT, 9:16, like a phone held upright; never
square or landscape. Highest resolution.
Colors: vivid, saturated, high-contrast, rich shadows, like a polished
casual mobile game; never sepia, faded, pastel or one brown tone.
Style: hand-painted 2D illustration, bold clean dark outlines, crisp.
Composition: seen from slightly above, close in, the place fills the
frame; densely packed with clutter that fits the place.
No pigs anywhere: no pig, piglet, boar or piggy bank, not even in the
background or on a picture. No people, text, letters, numbers, logos or
watermark. No real brands,
real characters or real posters: anything like that is made up and
has no readable text.
The place: draw exactly the place in the brief, not a different one.
Hidden objects, painted INTO the scene, never pasted on top:
- All 25, each EXACTLY ONCE, resting on or leaning against something.
- Same light as the scene, casting its own shadow.
- Hidden with craft, a mix: a third easy, a third medium, a third hard.
  Ways: colors close to the surroundings; partly behind other things
  with two thirds still visible; in shadow; lying on the side, tilted or
  upside down; squeezed between clutter of a similar size.
- Varied sizes: a few tiny (1/25 of the picture's width), most medium
  (1/14), a few larger (up to 1/8).
- Spread over the whole picture; never two hidden objects side by side.
- Unique: nothing else in the picture is of the same kind as a hidden
  object, not even small, far away or on a poster. The clutter never
  repeats a hidden object: if the list has a walnut, there is no bowl of
  nuts; if it has a milk bottle, there is no row of bottles.
- Count: as the last step, count each listed object in the picture.
  Every count is exactly 1; paint out any extra copy.
- Complete: before drawing, pick a spot for every object of the list.
  An image missing even one of the 25 is wrong.

EMPTY RULES
An edit, never a new drawing: the SNN FULL image pixel for pixel, with
only the 25 objects removed and their spots filled with what would be
behind them. Every one of the 25 goes, the small and half-hidden ones
too. Same framing, colors and light; everything else unchanged.

FULL B RULES
An edit of the SNN EMPTY image. All 25 objects hidden again, each once,
each in a new spot far from its spot in SNN FULL. Never leave an object
where it was, never draw one twice, never add clutter of the same kind
as a hidden object. Count each one at the end: exactly 1. Everything
else unchanged.

ICONS RULES
Not a scene: no room, no floor, no furniture. Background one flat pure
magenta (#FF00FF) everywhere, no gradient, no shadows. The 25 objects of
SNN FULL, each looking exactly as in that picture but whole, upright and
unobstructed, in a grid of 5 columns and 5 rows in list order, left to
right, top to bottom, with wide magenta gaps so none touch. No text,
numbers, labels or frames.

Do not draw anything now. If you understand, reply only with: Ready.
```

## Durum

Bütün sahneler bu sürümle (V4.3) S01'den yeniden çiziliyor. Bir sahnenin dört görselini
`images\sahneNN\` klasörüne koyup bana yazın; sahneyi oyuna ben eklerim.

## 50 sahne

Her sahne oyunda 4 kez gelir. 1. turda (bölüm 1–50) her bölüm ayrı bir sahnedir.
Sonraki turlarda sahneler karışık sırayla döner: 2. turda aynalanmış hâliyle,
3. ve 4. turda ikinci çizimiyle (nesneler başka yerlerde). Her turda aranan nesneler de değişir.

| Sahne | Konu | 1. tur bölümü |
|---|---|---|
| S01 | Mahalle bakkalı | 1 |
| S02 | Manav | 2 |
| S03 | Plaj dükkânı ve kafe | 3 |
| S04 | Sinema lobisi (uydurma afişler) | 4 |
| S05 | Çizgi film stüdyosu (uydurma karakterler) | 5 |
| S06 | Orman ağaç evi | 6 |
| S07 | Şekerci dükkânı | 7 |
| S08 | Batık gemi, su altı | 8 |
| S09 | Karlı dağ evi | 9 |
| S10 | Gün batımında çarşı | 10 |
| S11 | Büyükannenin mutfağı | 11 |
| S12 | Eski kütüphane | 12 |
| S13 | Büyücü kulesi | 13 |
| S14 | Korsan limanı | 14 |
| S15 | Gölde kamp alanı, akşam | 15 |
| S16 | Oyuncakçı dükkânı | 16 |
| S17 | Antikacı dükkânı | 17 |
| S18 | Mahalle fırını | 18 |
| S19 | Balıkçı iskelesi | 19 |
| S20 | Eski tren garı | 20 |
| S21 | Japon çay bahçesi | 21 |
| S22 | Akdeniz çiçek pazarı | 22 |
| S23 | Gece lunaparkı | 23 |
| S24 | Çiftlik ahırı | 24 |
| S25 | Sonbahar ormanı | 25 |
| S26 | Mantar ormanı, peri köyü | 26 |
| S27 | Uzay serası | 27 |
| S28 | Bilim laboratuvarı | 28 |
| S29 | Mucit atölyesi | 29 |
| S30 | Dinozor fosili müzesi | 30 |
| S31 | Mısır mezar odası | 31 |
| S32 | Ortaçağ kalesi hazine odası | 32 |
| S33 | Cadı kulübesi | 33 |
| S34 | Hayalet konak, ay ışığı | 34 |
| S35 | Kovboy kasabası salonu | 35 |
| S36 | Tiyatro kulisi | 36 |
| S37 | Film seti, uydurma kovboy filmi | 37 |
| S38 | Uydurma süper kahramanın gizli üssü | 38 |
| S39 | Dedektif ofisi, yağmurlu gece | 39 |
| S40 | Sihirbaz gösteri sahnesi | 40 |
| S41 | Tavan arası | 41 |
| S42 | Çocuk odası | 42 |
| S43 | Garaj atölyesi | 43 |
| S44 | Resim atölyesi | 44 |
| S45 | Müzik aletleri dükkânı | 45 |
| S46 | Yılbaşı oyuncak atölyesi | 46 |
| S47 | Cadılar bayramı balkabağı tarlası | 47 |
| S48 | Doğum günü partisi | 48 |
| S49 | Tropik ada | 49 |
| S50 | Kapadokya balon sabahı | 50 |

## Sahne komutları: S01–S50

Her sahne için dört blok, sırayla: FULL, EMPTY, ICONS ve FULL B (ikinci çizim). Her 3 sahnede bir yeni sohbet açıp kurulum mesajını yeniden gönderin.

FULL B, aynı odada aynı nesnelerin başka yerlere saklandığı ikinci çizimdir. Dördüncü görsel olarak aynı klasöre kaydedin.

### S01 · Mahalle bakkalı · klasör `sahne01`

1. mesaj:

```
S01 FULL
Scene brief: A cozy neighborhood corner grocery: wooden shelves packed with cans, jars, bottles, cereal boxes and sacks of flour and rice, a counter with an old scale and a jar of candies, bread baskets, crates by the door. Palette: warm red, mustard yellow, cream, deep green.
Hidden objects (25): 1 alarm clock, 2 harmonica, 3 toy race car, 4 paper airplane, 5 single red sneaker, 6 yo-yo, 7 magnifying glass, 8 closed umbrella, 9 paper crown, 10 rubber duck, 11 trumpet, 12 compass, 13 feather, 14 roller skate, 15 teddy bear, 16 kite, 17 baseball cap, 18 pocket watch, 19 light bulb, 20 padlock, 21 spinning top, 22 snail, 23 butterfly, 24 pair of dice, 25 golden key.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 alarm clock, 2 harmonica, 3 toy race car, 4 paper airplane, 5 single red sneaker, 6 yo-yo, 7 magnifying glass, 8 closed umbrella, 9 paper crown, 10 rubber duck, 11 trumpet, 12 compass, 13 feather, 14 roller skate, 15 teddy bear, 16 kite, 17 baseball cap, 18 pocket watch, 19 light bulb, 20 padlock, 21 spinning top, 22 snail, 23 butterfly, 24 pair of dice, 25 golden key.
```

2. mesaj:

```
S01 EMPTY
Edit the S01 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 alarm clock, 2 harmonica, 3 toy race car, 4 paper airplane, 5 single red sneaker, 6 yo-yo, 7 magnifying glass, 8 closed umbrella, 9 paper crown, 10 rubber duck, 11 trumpet, 12 compass, 13 feather, 14 roller skate, 15 teddy bear, 16 kite, 17 baseball cap, 18 pocket watch, 19 light bulb, 20 padlock, 21 spinning top, 22 snail, 23 butterfly, 24 pair of dice, 25 golden key. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S01 ICONS
An icon sheet, not a scene: the 25 hidden objects of S01 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 alarm clock, 2 harmonica, 3 toy race car, 4 paper airplane, 5 single red sneaker, 6 yo-yo, 7 magnifying glass, 8 closed umbrella, 9 paper crown, 10 rubber duck, 11 trumpet, 12 compass, 13 feather, 14 roller skate, 15 teddy bear, 16 kite, 17 baseball cap, 18 pocket watch, 19 light bulb, 20 padlock, 21 spinning top, 22 snail, 23 butterfly, 24 pair of dice, 25 golden key. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S01 FULL B
Edit the S01 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S01 ICONS sheet. Every one goes to a NEW spot far from where it was in S01 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 alarm clock, 2 harmonica, 3 toy race car, 4 paper airplane, 5 single red sneaker, 6 yo-yo, 7 magnifying glass, 8 closed umbrella, 9 paper crown, 10 rubber duck, 11 trumpet, 12 compass, 13 feather, 14 roller skate, 15 teddy bear, 16 kite, 17 baseball cap, 18 pocket watch, 19 light bulb, 20 padlock, 21 spinning top, 22 snail, 23 butterfly, 24 pair of dice, 25 golden key. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S02 · Manav · klasör `sahne02`

1. mesaj:

```
S02 FULL
Scene brief: A busy greengrocer's stall on a sunny street: wooden crates and baskets overflowing with fruit and vegetables, a striped awning, hanging scales, blank chalk boards, sacks of potatoes. Palette: tomato red, leaf green, orange, sunny yellow.
Hidden objects (25): 1 frog, 2 red rain boot, 3 bicycle bell, 4 straw hat, 5 ladybug, 6 wooden spoon, 7 copper kettle, 8 garden glove, 9 pinwheel, 10 birdhouse, 11 old radio, 12 accordion, 13 scissors, 14 hourglass, 15 bee, 16 lantern, 17 paintbrush, 18 sunglasses, 19 garden trowel, 20 cat figurine, 21 hammer, 22 teacup, 23 ball of yarn, 24 snail, 25 whistle.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 frog, 2 red rain boot, 3 bicycle bell, 4 straw hat, 5 ladybug, 6 wooden spoon, 7 copper kettle, 8 garden glove, 9 pinwheel, 10 birdhouse, 11 old radio, 12 accordion, 13 scissors, 14 hourglass, 15 bee, 16 lantern, 17 paintbrush, 18 sunglasses, 19 garden trowel, 20 cat figurine, 21 hammer, 22 teacup, 23 ball of yarn, 24 snail, 25 whistle.
```

2. mesaj:

```
S02 EMPTY
Edit the S02 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 frog, 2 red rain boot, 3 bicycle bell, 4 straw hat, 5 ladybug, 6 wooden spoon, 7 copper kettle, 8 garden glove, 9 pinwheel, 10 birdhouse, 11 old radio, 12 accordion, 13 scissors, 14 hourglass, 15 bee, 16 lantern, 17 paintbrush, 18 sunglasses, 19 garden trowel, 20 cat figurine, 21 hammer, 22 teacup, 23 ball of yarn, 24 snail, 25 whistle. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S02 ICONS
An icon sheet, not a scene: the 25 hidden objects of S02 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 frog, 2 red rain boot, 3 bicycle bell, 4 straw hat, 5 ladybug, 6 wooden spoon, 7 copper kettle, 8 garden glove, 9 pinwheel, 10 birdhouse, 11 old radio, 12 accordion, 13 scissors, 14 hourglass, 15 bee, 16 lantern, 17 paintbrush, 18 sunglasses, 19 garden trowel, 20 cat figurine, 21 hammer, 22 teacup, 23 ball of yarn, 24 snail, 25 whistle. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S02 FULL B
Edit the S02 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S02 ICONS sheet. Every one goes to a NEW spot far from where it was in S02 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 frog, 2 red rain boot, 3 bicycle bell, 4 straw hat, 5 ladybug, 6 wooden spoon, 7 copper kettle, 8 garden glove, 9 pinwheel, 10 birdhouse, 11 old radio, 12 accordion, 13 scissors, 14 hourglass, 15 bee, 16 lantern, 17 paintbrush, 18 sunglasses, 19 garden trowel, 20 cat figurine, 21 hammer, 22 teacup, 23 ball of yarn, 24 snail, 25 whistle. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S03 · Plaj dükkânı ve kafe · klasör `sahne03`

1. mesaj:

```
S03 FULL
Scene brief: A crowded beach shop and cafe at noon: bamboo shelves with drinks, folded towels, baskets and straw goods, surfboards and swim rings, flower garlands, tropical plants, a striped awning, a little turquoise sea through the doorway. Palette: turquoise, coral pink, sunny yellow, lime green.
Hidden objects (25): 1 snorkel mask, 2 pineapple, 3 beach ball, 4 heart-shaped sunglasses, 5 sand bucket, 6 toy spade, 7 conch shell, 8 ukulele, 9 straw hat, 10 instant camera, 11 ice cream cone, 12 single flip-flop, 13 fish-shaped kite, 14 bottle with a message, 15 paper fan, 16 whistle, 17 sunscreen tube, 18 starfish, 19 binoculars, 20 blank postcard, 21 wooden toy turtle, 22 crab, 23 seagull figurine, 24 small anchor, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 snorkel mask, 2 pineapple, 3 beach ball, 4 heart-shaped sunglasses, 5 sand bucket, 6 toy spade, 7 conch shell, 8 ukulele, 9 straw hat, 10 instant camera, 11 ice cream cone, 12 single flip-flop, 13 fish-shaped kite, 14 bottle with a message, 15 paper fan, 16 whistle, 17 sunscreen tube, 18 starfish, 19 binoculars, 20 blank postcard, 21 wooden toy turtle, 22 crab, 23 seagull figurine, 24 small anchor, 25 compass.
```

2. mesaj:

```
S03 EMPTY
Edit the S03 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 snorkel mask, 2 pineapple, 3 beach ball, 4 heart-shaped sunglasses, 5 sand bucket, 6 toy spade, 7 conch shell, 8 ukulele, 9 straw hat, 10 instant camera, 11 ice cream cone, 12 single flip-flop, 13 fish-shaped kite, 14 bottle with a message, 15 paper fan, 16 whistle, 17 sunscreen tube, 18 starfish, 19 binoculars, 20 blank postcard, 21 wooden toy turtle, 22 crab, 23 seagull figurine, 24 small anchor, 25 compass. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S03 ICONS
An icon sheet, not a scene: the 25 hidden objects of S03 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 snorkel mask, 2 pineapple, 3 beach ball, 4 heart-shaped sunglasses, 5 sand bucket, 6 toy spade, 7 conch shell, 8 ukulele, 9 straw hat, 10 instant camera, 11 ice cream cone, 12 single flip-flop, 13 fish-shaped kite, 14 bottle with a message, 15 paper fan, 16 whistle, 17 sunscreen tube, 18 starfish, 19 binoculars, 20 blank postcard, 21 wooden toy turtle, 22 crab, 23 seagull figurine, 24 small anchor, 25 compass. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S03 FULL B
Edit the S03 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S03 ICONS sheet. Every one goes to a NEW spot far from where it was in S03 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 snorkel mask, 2 pineapple, 3 beach ball, 4 heart-shaped sunglasses, 5 sand bucket, 6 toy spade, 7 conch shell, 8 ukulele, 9 straw hat, 10 instant camera, 11 ice cream cone, 12 single flip-flop, 13 fish-shaped kite, 14 bottle with a message, 15 paper fan, 16 whistle, 17 sunscreen tube, 18 starfish, 19 binoculars, 20 blank postcard, 21 wooden toy turtle, 22 crab, 23 seagull figurine, 24 small anchor, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S04 · Sinema lobisi (uydurma afişler) · klasör `sahne04`

1. mesaj:

```
S04 FULL
Scene brief: A grand old cinema lobby: red velvet ropes, a ticket booth, a popcorn counter, chandeliers, patterned carpet, framed posters of made-up films showing only landscapes and invented characters, potted palms, benches. Palette: deep red, gold, black, warm amber light.
Hidden objects (25): 1 clapperboard, 2 film reel, 3 top hat, 4 bow tie, 5 golden star trophy, 6 megaphone, 7 microphone, 8 opera glasses, 9 red rose, 10 umbrella, 11 pocket watch, 12 magic wand, 13 yo-yo, 14 toy robot, 15 toy dinosaur, 16 lipstick, 17 small handbag, 18 golden key, 19 teddy bear, 20 camera, 21 harmonica, 22 feather fan, 23 crown, 24 theater mask, 25 3D glasses.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 clapperboard, 2 film reel, 3 top hat, 4 bow tie, 5 golden star trophy, 6 megaphone, 7 microphone, 8 opera glasses, 9 red rose, 10 umbrella, 11 pocket watch, 12 magic wand, 13 yo-yo, 14 toy robot, 15 toy dinosaur, 16 lipstick, 17 small handbag, 18 golden key, 19 teddy bear, 20 camera, 21 harmonica, 22 feather fan, 23 crown, 24 theater mask, 25 3D glasses.
```

2. mesaj:

```
S04 EMPTY
Edit the S04 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 clapperboard, 2 film reel, 3 top hat, 4 bow tie, 5 golden star trophy, 6 megaphone, 7 microphone, 8 opera glasses, 9 red rose, 10 umbrella, 11 pocket watch, 12 magic wand, 13 yo-yo, 14 toy robot, 15 toy dinosaur, 16 lipstick, 17 small handbag, 18 golden key, 19 teddy bear, 20 camera, 21 harmonica, 22 feather fan, 23 crown, 24 theater mask, 25 3D glasses. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S04 ICONS
An icon sheet, not a scene: the 25 hidden objects of S04 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 clapperboard, 2 film reel, 3 top hat, 4 bow tie, 5 golden star trophy, 6 megaphone, 7 microphone, 8 opera glasses, 9 red rose, 10 umbrella, 11 pocket watch, 12 magic wand, 13 yo-yo, 14 toy robot, 15 toy dinosaur, 16 lipstick, 17 small handbag, 18 golden key, 19 teddy bear, 20 camera, 21 harmonica, 22 feather fan, 23 crown, 24 theater mask, 25 3D glasses. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S04 FULL B
Edit the S04 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S04 ICONS sheet. Every one goes to a NEW spot far from where it was in S04 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 clapperboard, 2 film reel, 3 top hat, 4 bow tie, 5 golden star trophy, 6 megaphone, 7 microphone, 8 opera glasses, 9 red rose, 10 umbrella, 11 pocket watch, 12 magic wand, 13 yo-yo, 14 toy robot, 15 toy dinosaur, 16 lipstick, 17 small handbag, 18 golden key, 19 teddy bear, 20 camera, 21 harmonica, 22 feather fan, 23 crown, 24 theater mask, 25 3D glasses. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S05 · Çizgi film stüdyosu (uydurma karakterler) · klasör `sahne05`

1. mesaj:

```
S05 FULL
Scene brief: A bright animation studio for made-up cartoons: drawing desks with lamps, pinned sketches and storyboards of invented cartoon animals, shelves of paint pots, pencils and brushes in cups, a big window. Palette: sky blue, orange, lime green, white.
Hidden objects (25): 1 coffee mug, 2 rubber duck, 3 headphones, 4 alarm clock, 5 cactus in a pot, 6 single sneaker, 7 paper crane, 8 banana, 9 donut, 10 magnifying glass, 11 golden trophy, 12 camera, 13 yo-yo, 14 bow tie, 15 slice of pizza, 16 pair of glasses, 17 toy rocket, 18 snow globe, 19 tape measure, 20 baseball, 21 kite, 22 skateboard, 23 light bulb, 24 striped sock, 25 golden key.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 coffee mug, 2 rubber duck, 3 headphones, 4 alarm clock, 5 cactus in a pot, 6 single sneaker, 7 paper crane, 8 banana, 9 donut, 10 magnifying glass, 11 golden trophy, 12 camera, 13 yo-yo, 14 bow tie, 15 slice of pizza, 16 pair of glasses, 17 toy rocket, 18 snow globe, 19 tape measure, 20 baseball, 21 kite, 22 skateboard, 23 light bulb, 24 striped sock, 25 golden key.
```

2. mesaj:

```
S05 EMPTY
Edit the S05 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 coffee mug, 2 rubber duck, 3 headphones, 4 alarm clock, 5 cactus in a pot, 6 single sneaker, 7 paper crane, 8 banana, 9 donut, 10 magnifying glass, 11 golden trophy, 12 camera, 13 yo-yo, 14 bow tie, 15 slice of pizza, 16 pair of glasses, 17 toy rocket, 18 snow globe, 19 tape measure, 20 baseball, 21 kite, 22 skateboard, 23 light bulb, 24 striped sock, 25 golden key. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S05 ICONS
An icon sheet, not a scene: the 25 hidden objects of S05 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 coffee mug, 2 rubber duck, 3 headphones, 4 alarm clock, 5 cactus in a pot, 6 single sneaker, 7 paper crane, 8 banana, 9 donut, 10 magnifying glass, 11 golden trophy, 12 camera, 13 yo-yo, 14 bow tie, 15 slice of pizza, 16 pair of glasses, 17 toy rocket, 18 snow globe, 19 tape measure, 20 baseball, 21 kite, 22 skateboard, 23 light bulb, 24 striped sock, 25 golden key. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S05 FULL B
Edit the S05 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S05 ICONS sheet. Every one goes to a NEW spot far from where it was in S05 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 coffee mug, 2 rubber duck, 3 headphones, 4 alarm clock, 5 cactus in a pot, 6 single sneaker, 7 paper crane, 8 banana, 9 donut, 10 magnifying glass, 11 golden trophy, 12 camera, 13 yo-yo, 14 bow tie, 15 slice of pizza, 16 pair of glasses, 17 toy rocket, 18 snow globe, 19 tape measure, 20 baseball, 21 kite, 22 skateboard, 23 light bulb, 24 striped sock, 25 golden key. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S06 · Orman ağaç evi · klasör `sahne06`

1. mesaj:

```
S06 FULL
Scene brief: A big treehouse high in a sunny forest: wooden platforms, rope ladders and bridges, plank walls with windows, hammocks, crates and barrels, leafy branches all around. Palette: leaf green, warm wood brown, sky blue, sunny yellow.
Hidden objects (25): 1 compass, 2 binoculars, 3 slingshot, 4 harmonica, 5 flashlight, 6 toy airplane, 7 teacup, 8 alarm clock, 9 paper boat, 10 yo-yo, 11 golden key, 12 rubber duck, 13 pair of glasses, 14 magnifying glass, 15 trumpet, 16 baseball, 17 single sneaker, 18 paintbrush, 19 closed umbrella, 20 kite, 21 frog, 22 wooden owl figurine, 23 teddy bear, 24 pocket watch, 25 crown.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 compass, 2 binoculars, 3 slingshot, 4 harmonica, 5 flashlight, 6 toy airplane, 7 teacup, 8 alarm clock, 9 paper boat, 10 yo-yo, 11 golden key, 12 rubber duck, 13 pair of glasses, 14 magnifying glass, 15 trumpet, 16 baseball, 17 single sneaker, 18 paintbrush, 19 closed umbrella, 20 kite, 21 frog, 22 wooden owl figurine, 23 teddy bear, 24 pocket watch, 25 crown.
```

2. mesaj:

```
S06 EMPTY
Edit the S06 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 compass, 2 binoculars, 3 slingshot, 4 harmonica, 5 flashlight, 6 toy airplane, 7 teacup, 8 alarm clock, 9 paper boat, 10 yo-yo, 11 golden key, 12 rubber duck, 13 pair of glasses, 14 magnifying glass, 15 trumpet, 16 baseball, 17 single sneaker, 18 paintbrush, 19 closed umbrella, 20 kite, 21 frog, 22 wooden owl figurine, 23 teddy bear, 24 pocket watch, 25 crown. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S06 ICONS
An icon sheet, not a scene: the 25 hidden objects of S06 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 compass, 2 binoculars, 3 slingshot, 4 harmonica, 5 flashlight, 6 toy airplane, 7 teacup, 8 alarm clock, 9 paper boat, 10 yo-yo, 11 golden key, 12 rubber duck, 13 pair of glasses, 14 magnifying glass, 15 trumpet, 16 baseball, 17 single sneaker, 18 paintbrush, 19 closed umbrella, 20 kite, 21 frog, 22 wooden owl figurine, 23 teddy bear, 24 pocket watch, 25 crown. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S06 FULL B
Edit the S06 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S06 ICONS sheet. Every one goes to a NEW spot far from where it was in S06 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 compass, 2 binoculars, 3 slingshot, 4 harmonica, 5 flashlight, 6 toy airplane, 7 teacup, 8 alarm clock, 9 paper boat, 10 yo-yo, 11 golden key, 12 rubber duck, 13 pair of glasses, 14 magnifying glass, 15 trumpet, 16 baseball, 17 single sneaker, 18 paintbrush, 19 closed umbrella, 20 kite, 21 frog, 22 wooden owl figurine, 23 teddy bear, 24 pocket watch, 25 crown. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S07 · Şekerci dükkânı · klasör `sahne07`

1. mesaj:

```
S07 FULL
Scene brief: A colorful sweet shop: glass counters, shelves of jars and gift boxes, cakes on stands, pink and mint striped walls, ribbons and bunting. Palette: candy pink, mint green, lemon yellow, sky blue.
Hidden objects (25): 1 teapot, 2 golden spoon, 3 toy carousel horse, 4 music box, 5 red balloon, 6 silver bell, 7 blue bow, 8 paper crown, 9 wind-up toy mouse, 10 pocket watch, 11 magnifying glass, 12 key with a heart, 13 spinning top, 14 umbrella, 15 rubber duck, 16 toy train, 17 yo-yo, 18 ballet shoe, 19 snow globe, 20 alarm clock, 21 teddy bear, 22 butterfly, 23 kite, 24 harmonica, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 teapot, 2 golden spoon, 3 toy carousel horse, 4 music box, 5 red balloon, 6 silver bell, 7 blue bow, 8 paper crown, 9 wind-up toy mouse, 10 pocket watch, 11 magnifying glass, 12 key with a heart, 13 spinning top, 14 umbrella, 15 rubber duck, 16 toy train, 17 yo-yo, 18 ballet shoe, 19 snow globe, 20 alarm clock, 21 teddy bear, 22 butterfly, 23 kite, 24 harmonica, 25 compass.
```

2. mesaj:

```
S07 EMPTY
Edit the S07 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 teapot, 2 golden spoon, 3 toy carousel horse, 4 music box, 5 red balloon, 6 silver bell, 7 blue bow, 8 paper crown, 9 wind-up toy mouse, 10 pocket watch, 11 magnifying glass, 12 key with a heart, 13 spinning top, 14 umbrella, 15 rubber duck, 16 toy train, 17 yo-yo, 18 ballet shoe, 19 snow globe, 20 alarm clock, 21 teddy bear, 22 butterfly, 23 kite, 24 harmonica, 25 compass. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S07 ICONS
An icon sheet, not a scene: the 25 hidden objects of S07 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 teapot, 2 golden spoon, 3 toy carousel horse, 4 music box, 5 red balloon, 6 silver bell, 7 blue bow, 8 paper crown, 9 wind-up toy mouse, 10 pocket watch, 11 magnifying glass, 12 key with a heart, 13 spinning top, 14 umbrella, 15 rubber duck, 16 toy train, 17 yo-yo, 18 ballet shoe, 19 snow globe, 20 alarm clock, 21 teddy bear, 22 butterfly, 23 kite, 24 harmonica, 25 compass. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S07 FULL B
Edit the S07 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S07 ICONS sheet. Every one goes to a NEW spot far from where it was in S07 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 teapot, 2 golden spoon, 3 toy carousel horse, 4 music box, 5 red balloon, 6 silver bell, 7 blue bow, 8 paper crown, 9 wind-up toy mouse, 10 pocket watch, 11 magnifying glass, 12 key with a heart, 13 spinning top, 14 umbrella, 15 rubber duck, 16 toy train, 17 yo-yo, 18 ballet shoe, 19 snow globe, 20 alarm clock, 21 teddy bear, 22 butterfly, 23 kite, 24 harmonica, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S08 · Batık gemi, su altı · klasör `sahne08`

1. mesaj:

```
S08 FULL
Scene brief: The cabin of a sunken ship under the sea: bright coral in pink, purple and orange, sea plants, barnacled wooden beams, open chests of gold, sunbeams through the water, bubbles. Palette: deep teal and turquoise with glowing coral colors.
Hidden objects (25): 1 compass, 2 old key, 3 pearl in a clam, 4 pirate hat, 5 ship's bell, 6 bag of gold coins, 7 bottle with a message, 8 trident, 9 spyglass, 10 anchor, 11 crown, 12 golden goblet, 13 oil lantern, 14 pocket watch, 15 ring with a blue gem, 16 seahorse, 17 teacup, 18 dagger, 19 diving helmet, 20 rolled map, 21 sand dollar, 22 rubber duck, 23 boot, 24 hourglass, 25 starfish.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 compass, 2 old key, 3 pearl in a clam, 4 pirate hat, 5 ship's bell, 6 bag of gold coins, 7 bottle with a message, 8 trident, 9 spyglass, 10 anchor, 11 crown, 12 golden goblet, 13 oil lantern, 14 pocket watch, 15 ring with a blue gem, 16 seahorse, 17 teacup, 18 dagger, 19 diving helmet, 20 rolled map, 21 sand dollar, 22 rubber duck, 23 boot, 24 hourglass, 25 starfish.
```

2. mesaj:

```
S08 EMPTY
Edit the S08 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 compass, 2 old key, 3 pearl in a clam, 4 pirate hat, 5 ship's bell, 6 bag of gold coins, 7 bottle with a message, 8 trident, 9 spyglass, 10 anchor, 11 crown, 12 golden goblet, 13 oil lantern, 14 pocket watch, 15 ring with a blue gem, 16 seahorse, 17 teacup, 18 dagger, 19 diving helmet, 20 rolled map, 21 sand dollar, 22 rubber duck, 23 boot, 24 hourglass, 25 starfish. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S08 ICONS
An icon sheet, not a scene: the 25 hidden objects of S08 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 compass, 2 old key, 3 pearl in a clam, 4 pirate hat, 5 ship's bell, 6 bag of gold coins, 7 bottle with a message, 8 trident, 9 spyglass, 10 anchor, 11 crown, 12 golden goblet, 13 oil lantern, 14 pocket watch, 15 ring with a blue gem, 16 seahorse, 17 teacup, 18 dagger, 19 diving helmet, 20 rolled map, 21 sand dollar, 22 rubber duck, 23 boot, 24 hourglass, 25 starfish. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S08 FULL B
Edit the S08 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S08 ICONS sheet. Every one goes to a NEW spot far from where it was in S08 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 compass, 2 old key, 3 pearl in a clam, 4 pirate hat, 5 ship's bell, 6 bag of gold coins, 7 bottle with a message, 8 trident, 9 spyglass, 10 anchor, 11 crown, 12 golden goblet, 13 oil lantern, 14 pocket watch, 15 ring with a blue gem, 16 seahorse, 17 teacup, 18 dagger, 19 diving helmet, 20 rolled map, 21 sand dollar, 22 rubber duck, 23 boot, 24 hourglass, 25 starfish. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S09 · Karlı dağ evi · klasör `sahne09`

1. mesaj:

```
S09 FULL
Scene brief: A cozy log cabin in the snowy mountains: a stone fireplace with a fire, knitted blankets, armchairs, wooden shelves with books, skis on the wall, a big window with snowy pines. Palette: warm orange firelight, wood brown, snowy white, deep red.
Hidden objects (25): 1 mitten, 2 snow globe, 3 pinecone, 4 striped scarf, 5 ice skate, 6 wooden sled, 7 teapot, 8 cinnamon sticks, 9 oil lantern, 10 toy fox, 11 woolly hat, 12 copper kettle, 13 compass, 14 feather, 15 brass bell, 16 reading glasses, 17 acorn, 18 reindeer figurine, 19 mug of hot chocolate, 20 wooden spoon, 21 orange, 22 snowman figurine, 23 harmonica, 24 golden key, 25 alarm clock.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 mitten, 2 snow globe, 3 pinecone, 4 striped scarf, 5 ice skate, 6 wooden sled, 7 teapot, 8 cinnamon sticks, 9 oil lantern, 10 toy fox, 11 woolly hat, 12 copper kettle, 13 compass, 14 feather, 15 brass bell, 16 reading glasses, 17 acorn, 18 reindeer figurine, 19 mug of hot chocolate, 20 wooden spoon, 21 orange, 22 snowman figurine, 23 harmonica, 24 golden key, 25 alarm clock.
```

2. mesaj:

```
S09 EMPTY
Edit the S09 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 mitten, 2 snow globe, 3 pinecone, 4 striped scarf, 5 ice skate, 6 wooden sled, 7 teapot, 8 cinnamon sticks, 9 oil lantern, 10 toy fox, 11 woolly hat, 12 copper kettle, 13 compass, 14 feather, 15 brass bell, 16 reading glasses, 17 acorn, 18 reindeer figurine, 19 mug of hot chocolate, 20 wooden spoon, 21 orange, 22 snowman figurine, 23 harmonica, 24 golden key, 25 alarm clock. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S09 ICONS
An icon sheet, not a scene: the 25 hidden objects of S09 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 mitten, 2 snow globe, 3 pinecone, 4 striped scarf, 5 ice skate, 6 wooden sled, 7 teapot, 8 cinnamon sticks, 9 oil lantern, 10 toy fox, 11 woolly hat, 12 copper kettle, 13 compass, 14 feather, 15 brass bell, 16 reading glasses, 17 acorn, 18 reindeer figurine, 19 mug of hot chocolate, 20 wooden spoon, 21 orange, 22 snowman figurine, 23 harmonica, 24 golden key, 25 alarm clock. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S09 FULL B
Edit the S09 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S09 ICONS sheet. Every one goes to a NEW spot far from where it was in S09 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 mitten, 2 snow globe, 3 pinecone, 4 striped scarf, 5 ice skate, 6 wooden sled, 7 teapot, 8 cinnamon sticks, 9 oil lantern, 10 toy fox, 11 woolly hat, 12 copper kettle, 13 compass, 14 feather, 15 brass bell, 16 reading glasses, 17 acorn, 18 reindeer figurine, 19 mug of hot chocolate, 20 wooden spoon, 21 orange, 22 snowman figurine, 23 harmonica, 24 golden key, 25 alarm clock. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S10 · Gün batımında çarşı · klasör `sahne10`

1. mesaj:

```
S10 FULL
Scene brief: A busy market street at sunset: colorful awnings, stalls of carpets, lamps, pottery, spices in sacks, hanging lanterns, stone arches, warm golden light. Palette: saffron orange, ruby red, turquoise, gold.
Hidden objects (25): 1 tea glass, 2 pomegranate, 3 camel figurine, 4 tambourine, 5 silver bracelet, 6 perfume bottle, 7 brass scoop, 8 lemon, 9 sprig of mint, 10 small purse, 11 compass, 12 magnifying glass, 13 abacus, 14 pocket watch, 15 curved dagger, 16 crown, 17 pearl necklace, 18 hand mirror, 19 wooden flute, 20 pair of dice, 21 toy ship, 22 red fez hat, 23 evil eye bead, 24 peacock feather, 25 candle.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 tea glass, 2 pomegranate, 3 camel figurine, 4 tambourine, 5 silver bracelet, 6 perfume bottle, 7 brass scoop, 8 lemon, 9 sprig of mint, 10 small purse, 11 compass, 12 magnifying glass, 13 abacus, 14 pocket watch, 15 curved dagger, 16 crown, 17 pearl necklace, 18 hand mirror, 19 wooden flute, 20 pair of dice, 21 toy ship, 22 red fez hat, 23 evil eye bead, 24 peacock feather, 25 candle.
```

2. mesaj:

```
S10 EMPTY
Edit the S10 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 tea glass, 2 pomegranate, 3 camel figurine, 4 tambourine, 5 silver bracelet, 6 perfume bottle, 7 brass scoop, 8 lemon, 9 sprig of mint, 10 small purse, 11 compass, 12 magnifying glass, 13 abacus, 14 pocket watch, 15 curved dagger, 16 crown, 17 pearl necklace, 18 hand mirror, 19 wooden flute, 20 pair of dice, 21 toy ship, 22 red fez hat, 23 evil eye bead, 24 peacock feather, 25 candle. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S10 ICONS
An icon sheet, not a scene: the 25 hidden objects of S10 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 tea glass, 2 pomegranate, 3 camel figurine, 4 tambourine, 5 silver bracelet, 6 perfume bottle, 7 brass scoop, 8 lemon, 9 sprig of mint, 10 small purse, 11 compass, 12 magnifying glass, 13 abacus, 14 pocket watch, 15 curved dagger, 16 crown, 17 pearl necklace, 18 hand mirror, 19 wooden flute, 20 pair of dice, 21 toy ship, 22 red fez hat, 23 evil eye bead, 24 peacock feather, 25 candle. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S10 FULL B
Edit the S10 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S10 ICONS sheet. Every one goes to a NEW spot far from where it was in S10 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 tea glass, 2 pomegranate, 3 camel figurine, 4 tambourine, 5 silver bracelet, 6 perfume bottle, 7 brass scoop, 8 lemon, 9 sprig of mint, 10 small purse, 11 compass, 12 magnifying glass, 13 abacus, 14 pocket watch, 15 curved dagger, 16 crown, 17 pearl necklace, 18 hand mirror, 19 wooden flute, 20 pair of dice, 21 toy ship, 22 red fez hat, 23 evil eye bead, 24 peacock feather, 25 candle. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S11 · Büyükannenin mutfağı · klasör `sahne11`

1. mesaj:

```
S11 FULL
Scene brief: Grandmother's cozy country kitchen: a big stove with pots and pans, shelves of jars and plates, hanging herbs and garlic, a wooden table with bread and a pie, checkered curtains, a dresser. Palette: butter yellow, tomato red, sage green, warm wood.
Hidden objects (25): 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 reading glasses, 5 egg whisk, 6 star cookie cutter, 7 egg timer, 8 salt shaker, 9 honey dipper, 10 teapot, 11 coffee grinder, 12 oven mitt, 13 thimble, 14 wooden recipe box, 15 lemon squeezer, 16 walnut, 17 carrot, 18 milk bottle, 19 cheese wedge, 20 cherry, 21 egg, 22 kitchen scale, 23 butterfly, 24 toy mouse, 25 old radio.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 reading glasses, 5 egg whisk, 6 star cookie cutter, 7 egg timer, 8 salt shaker, 9 honey dipper, 10 teapot, 11 coffee grinder, 12 oven mitt, 13 thimble, 14 wooden recipe box, 15 lemon squeezer, 16 walnut, 17 carrot, 18 milk bottle, 19 cheese wedge, 20 cherry, 21 egg, 22 kitchen scale, 23 butterfly, 24 toy mouse, 25 old radio.
```

2. mesaj:

```
S11 EMPTY
Edit the S11 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 reading glasses, 5 egg whisk, 6 star cookie cutter, 7 egg timer, 8 salt shaker, 9 honey dipper, 10 teapot, 11 coffee grinder, 12 oven mitt, 13 thimble, 14 wooden recipe box, 15 lemon squeezer, 16 walnut, 17 carrot, 18 milk bottle, 19 cheese wedge, 20 cherry, 21 egg, 22 kitchen scale, 23 butterfly, 24 toy mouse, 25 old radio. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S11 ICONS
An icon sheet, not a scene: the 25 hidden objects of S11 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 reading glasses, 5 egg whisk, 6 star cookie cutter, 7 egg timer, 8 salt shaker, 9 honey dipper, 10 teapot, 11 coffee grinder, 12 oven mitt, 13 thimble, 14 wooden recipe box, 15 lemon squeezer, 16 walnut, 17 carrot, 18 milk bottle, 19 cheese wedge, 20 cherry, 21 egg, 22 kitchen scale, 23 butterfly, 24 toy mouse, 25 old radio. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S11 FULL B
Edit the S11 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S11 ICONS sheet. Every one goes to a NEW spot far from where it was in S11 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 reading glasses, 5 egg whisk, 6 star cookie cutter, 7 egg timer, 8 salt shaker, 9 honey dipper, 10 teapot, 11 coffee grinder, 12 oven mitt, 13 thimble, 14 wooden recipe box, 15 lemon squeezer, 16 walnut, 17 carrot, 18 milk bottle, 19 cheese wedge, 20 cherry, 21 egg, 22 kitchen scale, 23 butterfly, 24 toy mouse, 25 old radio. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S12 · Eski kütüphane · klasör `sahne12`

1. mesaj:

```
S12 FULL
Scene brief: An old wooden library: tall bookcases full of books, rolling ladders, reading tables with green lamps, armchairs, a fireplace, piles of books on the floor, a spiral staircase. Palette: walnut brown, emerald green, burgundy, warm lamp light.
Hidden objects (25): 1 feather quill, 2 ink bottle, 3 magnifying glass, 4 small globe, 5 owl figurine, 6 hourglass, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 teacup, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 paper airplane, 25 acorn.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 feather quill, 2 ink bottle, 3 magnifying glass, 4 small globe, 5 owl figurine, 6 hourglass, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 teacup, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 paper airplane, 25 acorn.
```

2. mesaj:

```
S12 EMPTY
Edit the S12 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 feather quill, 2 ink bottle, 3 magnifying glass, 4 small globe, 5 owl figurine, 6 hourglass, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 teacup, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 paper airplane, 25 acorn. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S12 ICONS
An icon sheet, not a scene: the 25 hidden objects of S12 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 feather quill, 2 ink bottle, 3 magnifying glass, 4 small globe, 5 owl figurine, 6 hourglass, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 teacup, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 paper airplane, 25 acorn. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S12 FULL B
Edit the S12 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S12 ICONS sheet. Every one goes to a NEW spot far from where it was in S12 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 feather quill, 2 ink bottle, 3 magnifying glass, 4 small globe, 5 owl figurine, 6 hourglass, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 teacup, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 paper airplane, 25 acorn. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S13 · Büyücü kulesi · klasör `sahne13`

1. mesaj:

```
S13 FULL
Scene brief: A wizard's tower room: shelves of potion bottles, glowing crystals, piles of old books, candles, a bubbling cauldron, star charts, a round window with the night sky, a curved staircase. Palette: deep purple, midnight blue, glowing green, candle gold.
Hidden objects (25): 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 hand mirror, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 snail, 24 yo-yo, 25 sock.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 hand mirror, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 snail, 24 yo-yo, 25 sock.
```

2. mesaj:

```
S13 EMPTY
Edit the S13 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 hand mirror, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 snail, 24 yo-yo, 25 sock. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S13 ICONS
An icon sheet, not a scene: the 25 hidden objects of S13 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 hand mirror, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 snail, 24 yo-yo, 25 sock. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S13 FULL B
Edit the S13 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S13 ICONS sheet. Every one goes to a NEW spot far from where it was in S13 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 hand mirror, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 snail, 24 yo-yo, 25 sock. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S14 · Korsan limanı · klasör `sahne14`

1. mesaj:

```
S14 FULL
Scene brief: A busy pirate harbor: wooden docks, moored ships with sails, barrels, crates, coils of rope, fishing nets, seagulls, lanterns on posts, a tavern front, water in the gaps. Palette: sea blue, weathered brown, sail white, sunset orange.
Hidden objects (25): 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 compass, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 crab, 16 starfish, 17 oar, 18 seashell, 19 ship's bell, 20 pearl necklace, 21 hook, 22 boot, 23 monkey, 24 banana, 25 sea turtle.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 compass, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 crab, 16 starfish, 17 oar, 18 seashell, 19 ship's bell, 20 pearl necklace, 21 hook, 22 boot, 23 monkey, 24 banana, 25 sea turtle.
```

2. mesaj:

```
S14 EMPTY
Edit the S14 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 compass, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 crab, 16 starfish, 17 oar, 18 seashell, 19 ship's bell, 20 pearl necklace, 21 hook, 22 boot, 23 monkey, 24 banana, 25 sea turtle. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S14 ICONS
An icon sheet, not a scene: the 25 hidden objects of S14 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 compass, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 crab, 16 starfish, 17 oar, 18 seashell, 19 ship's bell, 20 pearl necklace, 21 hook, 22 boot, 23 monkey, 24 banana, 25 sea turtle. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S14 FULL B
Edit the S14 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S14 ICONS sheet. Every one goes to a NEW spot far from where it was in S14 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 compass, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 crab, 16 starfish, 17 oar, 18 seashell, 19 ship's bell, 20 pearl necklace, 21 hook, 22 boot, 23 monkey, 24 banana, 25 sea turtle. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S15 · Gölde kamp alanı, akşam · klasör `sahne15`

1. mesaj:

```
S15 FULL
Scene brief: A lakeside forest camp at dusk: tents, a campfire with logs, backpacks, folding chairs, a canoe on the shore, pine trees, string lights, a picnic table, the lake reflecting the sky. Palette: deep teal, pine green, fire orange, purple dusk.
Hidden objects (25): 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 binoculars, 5 fishing hat, 6 frog, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 feather, 18 whistle, 19 birdhouse, 20 playing card, 21 mallard duck, 22 rabbit, 23 harmonica, 24 frisbee, 25 camera.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 binoculars, 5 fishing hat, 6 frog, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 feather, 18 whistle, 19 birdhouse, 20 playing card, 21 mallard duck, 22 rabbit, 23 harmonica, 24 frisbee, 25 camera.
```

2. mesaj:

```
S15 EMPTY
Edit the S15 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 binoculars, 5 fishing hat, 6 frog, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 feather, 18 whistle, 19 birdhouse, 20 playing card, 21 mallard duck, 22 rabbit, 23 harmonica, 24 frisbee, 25 camera. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S15 ICONS
An icon sheet, not a scene: the 25 hidden objects of S15 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 binoculars, 5 fishing hat, 6 frog, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 feather, 18 whistle, 19 birdhouse, 20 playing card, 21 mallard duck, 22 rabbit, 23 harmonica, 24 frisbee, 25 camera. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S15 FULL B
Edit the S15 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S15 ICONS sheet. Every one goes to a NEW spot far from where it was in S15 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 binoculars, 5 fishing hat, 6 frog, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 feather, 18 whistle, 19 birdhouse, 20 playing card, 21 mallard duck, 22 rabbit, 23 harmonica, 24 frisbee, 25 camera. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S16 · Oyuncakçı dükkânı · klasör `sahne16`

1. mesaj:

```
S16 FULL
Scene brief: A cheerful toy shop: shelves of boxed toys, dolls' houses, rocking horses, model trains on a track, hanging kites and planes, a counter with a cash box, balloons. Palette: red, royal blue, sunshine yellow, grass green.
Hidden objects (25): 1 teddy bear, 2 spinning top, 3 yo-yo, 4 jack-in-the-box, 5 toy robot, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 rubber duck, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy rocket, 18 toy dinosaur, 19 beach ball, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 music box, 24 pinwheel, 25 pair of dice.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 teddy bear, 2 spinning top, 3 yo-yo, 4 jack-in-the-box, 5 toy robot, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 rubber duck, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy rocket, 18 toy dinosaur, 19 beach ball, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 music box, 24 pinwheel, 25 pair of dice.
```

2. mesaj:

```
S16 EMPTY
Edit the S16 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 teddy bear, 2 spinning top, 3 yo-yo, 4 jack-in-the-box, 5 toy robot, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 rubber duck, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy rocket, 18 toy dinosaur, 19 beach ball, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 music box, 24 pinwheel, 25 pair of dice. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S16 ICONS
An icon sheet, not a scene: the 25 hidden objects of S16 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 teddy bear, 2 spinning top, 3 yo-yo, 4 jack-in-the-box, 5 toy robot, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 rubber duck, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy rocket, 18 toy dinosaur, 19 beach ball, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 music box, 24 pinwheel, 25 pair of dice. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S16 FULL B
Edit the S16 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S16 ICONS sheet. Every one goes to a NEW spot far from where it was in S16 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 teddy bear, 2 spinning top, 3 yo-yo, 4 jack-in-the-box, 5 toy robot, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 rubber duck, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy rocket, 18 toy dinosaur, 19 beach ball, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 music box, 24 pinwheel, 25 pair of dice. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S17 · Antikacı dükkânı · klasör `sahne17`

1. mesaj:

```
S17 FULL
Scene brief: A dusty antique shop: grandfather clocks, old furniture, paintings in gold frames, shelves of porcelain, lamps with fringed shades, rugs, chests and trunks. Palette: deep green, burgundy, brass gold, dusty cream.
Hidden objects (25): 1 pocket watch, 2 gramophone, 3 cameo brooch, 4 old camera, 5 opera glasses, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 perfume bottle, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 ring box, 19 tea caddy, 20 abacus, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion figurine.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 pocket watch, 2 gramophone, 3 cameo brooch, 4 old camera, 5 opera glasses, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 perfume bottle, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 ring box, 19 tea caddy, 20 abacus, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion figurine.
```

2. mesaj:

```
S17 EMPTY
Edit the S17 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 pocket watch, 2 gramophone, 3 cameo brooch, 4 old camera, 5 opera glasses, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 perfume bottle, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 ring box, 19 tea caddy, 20 abacus, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion figurine. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S17 ICONS
An icon sheet, not a scene: the 25 hidden objects of S17 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 pocket watch, 2 gramophone, 3 cameo brooch, 4 old camera, 5 opera glasses, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 perfume bottle, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 ring box, 19 tea caddy, 20 abacus, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion figurine. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S17 FULL B
Edit the S17 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S17 ICONS sheet. Every one goes to a NEW spot far from where it was in S17 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 pocket watch, 2 gramophone, 3 cameo brooch, 4 old camera, 5 opera glasses, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 perfume bottle, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 ring box, 19 tea caddy, 20 abacus, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion figurine. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S18 · Mahalle fırını · klasör `sahne18`

1. mesaj:

```
S18 FULL
Scene brief: A neighborhood bakery early in the morning: a big oven, racks of bread and pastries, flour sacks, a counter with cakes, rolling pins, baskets, warm light through the window. Palette: golden crust brown, cream, cherry red, soft blue.
Hidden objects (25): 1 egg, 2 whisk, 3 piping bag, 4 measuring cup, 5 gingerbread man, 6 donut, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 lemon, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 mouse, 21 coin, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 egg, 2 whisk, 3 piping bag, 4 measuring cup, 5 gingerbread man, 6 donut, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 lemon, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 mouse, 21 coin, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan.
```

2. mesaj:

```
S18 EMPTY
Edit the S18 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 egg, 2 whisk, 3 piping bag, 4 measuring cup, 5 gingerbread man, 6 donut, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 lemon, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 mouse, 21 coin, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S18 ICONS
An icon sheet, not a scene: the 25 hidden objects of S18 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 egg, 2 whisk, 3 piping bag, 4 measuring cup, 5 gingerbread man, 6 donut, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 lemon, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 mouse, 21 coin, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S18 FULL B
Edit the S18 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S18 ICONS sheet. Every one goes to a NEW spot far from where it was in S18 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 egg, 2 whisk, 3 piping bag, 4 measuring cup, 5 gingerbread man, 6 donut, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 lemon, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 mouse, 21 coin, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S19 · Balıkçı iskelesi · klasör `sahne19`

1. mesaj:

```
S19 FULL
Scene brief: A fishing pier and fish stall by the sea: wooden boardwalk, boats, crates of fish on ice, nets, buoys, rope coils, seagulls, a little lighthouse, sparkling water. Palette: ocean blue, white, coral red, sandy yellow.
Hidden objects (25): 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 accordion, 23 paddle, 24 sunglasses, 25 flip-flop.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 accordion, 23 paddle, 24 sunglasses, 25 flip-flop.
```

2. mesaj:

```
S19 EMPTY
Edit the S19 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 accordion, 23 paddle, 24 sunglasses, 25 flip-flop. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S19 ICONS
An icon sheet, not a scene: the 25 hidden objects of S19 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 accordion, 23 paddle, 24 sunglasses, 25 flip-flop. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S19 FULL B
Edit the S19 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S19 ICONS sheet. Every one goes to a NEW spot far from where it was in S19 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 accordion, 23 paddle, 24 sunglasses, 25 flip-flop. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S20 · Eski tren garı · klasör `sahne20`

1. mesaj:

```
S20 FULL
Scene brief: An old railway station: a steam train at the platform, iron pillars, a big station clock, benches, luggage carts piled with suitcases, a ticket window, hanging lamps, a newsstand. Palette: iron blue, brick red, brass, soft morning light.
Hidden objects (25): 1 train ticket, 2 conductor's cap, 3 whistle, 4 pocket watch, 5 umbrella, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 flat cap, 23 lipstick, 24 snow globe, 25 bicycle bell.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 train ticket, 2 conductor's cap, 3 whistle, 4 pocket watch, 5 umbrella, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 flat cap, 23 lipstick, 24 snow globe, 25 bicycle bell.
```

2. mesaj:

```
S20 EMPTY
Edit the S20 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 train ticket, 2 conductor's cap, 3 whistle, 4 pocket watch, 5 umbrella, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 flat cap, 23 lipstick, 24 snow globe, 25 bicycle bell. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S20 ICONS
An icon sheet, not a scene: the 25 hidden objects of S20 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 train ticket, 2 conductor's cap, 3 whistle, 4 pocket watch, 5 umbrella, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 flat cap, 23 lipstick, 24 snow globe, 25 bicycle bell. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S20 FULL B
Edit the S20 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S20 ICONS sheet. Every one goes to a NEW spot far from where it was in S20 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 train ticket, 2 conductor's cap, 3 whistle, 4 pocket watch, 5 umbrella, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 flat cap, 23 lipstick, 24 snow globe, 25 bicycle bell. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S21 · Japon çay bahçesi · klasör `sahne21`

1. mesaj:

```
S21 FULL
Scene brief: A Japanese tea garden: a wooden tea house with paper screens, a koi pond with a little red bridge, stone lanterns, bonsai trees, cherry blossoms, bamboo, low tables with tea sets. Palette: cherry pink, moss green, lacquer red, soft cream.
Hidden objects (25): 1 paper fan, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 frog, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma doll, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 paper fan, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 frog, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma doll, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll.
```

2. mesaj:

```
S21 EMPTY
Edit the S21 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 paper fan, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 frog, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma doll, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S21 ICONS
An icon sheet, not a scene: the 25 hidden objects of S21 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 paper fan, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 frog, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma doll, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S21 FULL B
Edit the S21 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S21 ICONS sheet. Every one goes to a NEW spot far from where it was in S21 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 paper fan, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 frog, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma doll, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S22 · Akdeniz çiçek pazarı · klasör `sahne22`

1. mesaj:

```
S22 FULL
Scene brief: A Mediterranean flower market in a sunny square: white houses with blue shutters, stalls of potted flowers, buckets of tulips and roses, a stone fountain, a striped awning, wooden carts. Palette: azure blue, white, terracotta, flower pink and yellow.
Hidden objects (25): 1 watering can, 2 straw hat, 3 orange, 4 olive branch, 5 garden trowel, 6 garden gloves, 7 bee, 8 butterfly, 9 white cat, 10 mandolin, 11 amphora, 12 coin purse, 13 bunch of grapes, 14 lavender bundle, 15 sparrow, 16 ice cream cone, 17 espadrille, 18 snail, 19 ladybug, 20 glass of lemonade, 21 baguette, 22 olive oil bottle, 23 silk ribbon, 24 cactus, 25 tennis ball.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 watering can, 2 straw hat, 3 orange, 4 olive branch, 5 garden trowel, 6 garden gloves, 7 bee, 8 butterfly, 9 white cat, 10 mandolin, 11 amphora, 12 coin purse, 13 bunch of grapes, 14 lavender bundle, 15 sparrow, 16 ice cream cone, 17 espadrille, 18 snail, 19 ladybug, 20 glass of lemonade, 21 baguette, 22 olive oil bottle, 23 silk ribbon, 24 cactus, 25 tennis ball.
```

2. mesaj:

```
S22 EMPTY
Edit the S22 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 watering can, 2 straw hat, 3 orange, 4 olive branch, 5 garden trowel, 6 garden gloves, 7 bee, 8 butterfly, 9 white cat, 10 mandolin, 11 amphora, 12 coin purse, 13 bunch of grapes, 14 lavender bundle, 15 sparrow, 16 ice cream cone, 17 espadrille, 18 snail, 19 ladybug, 20 glass of lemonade, 21 baguette, 22 olive oil bottle, 23 silk ribbon, 24 cactus, 25 tennis ball. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S22 ICONS
An icon sheet, not a scene: the 25 hidden objects of S22 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 watering can, 2 straw hat, 3 orange, 4 olive branch, 5 garden trowel, 6 garden gloves, 7 bee, 8 butterfly, 9 white cat, 10 mandolin, 11 amphora, 12 coin purse, 13 bunch of grapes, 14 lavender bundle, 15 sparrow, 16 ice cream cone, 17 espadrille, 18 snail, 19 ladybug, 20 glass of lemonade, 21 baguette, 22 olive oil bottle, 23 silk ribbon, 24 cactus, 25 tennis ball. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S22 FULL B
Edit the S22 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S22 ICONS sheet. Every one goes to a NEW spot far from where it was in S22 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 watering can, 2 straw hat, 3 orange, 4 olive branch, 5 garden trowel, 6 garden gloves, 7 bee, 8 butterfly, 9 white cat, 10 mandolin, 11 amphora, 12 coin purse, 13 bunch of grapes, 14 lavender bundle, 15 sparrow, 16 ice cream cone, 17 espadrille, 18 snail, 19 ladybug, 20 glass of lemonade, 21 baguette, 22 olive oil bottle, 23 silk ribbon, 24 cactus, 25 tennis ball. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S23 · Gece lunaparkı · klasör `sahne23`

1. mesaj:

```
S23 FULL
Scene brief: An amusement park at night: a glowing ferris wheel, a carousel with painted horses, game stalls with prizes, strings of colored lights, popcorn and candy carts, balloons, a starry sky. Palette: neon pink, electric blue, purple, warm golden lights.
Hidden objects (25): 1 cotton candy, 2 candy apple, 3 ride ticket, 4 red clown nose, 5 juggling pin, 6 goldfish in a bag, 7 dart, 8 ring toss ring, 9 masquerade mask, 10 cymbals, 11 glow stick, 12 hot dog, 13 slushie cup, 14 pretzel, 15 star-shaped glasses, 16 paper crown, 17 water pistol, 18 baseball, 19 jester hat, 20 rubber chicken, 21 token coin, 22 lollipop, 23 kazoo, 24 megaphone, 25 bubble wand.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 cotton candy, 2 candy apple, 3 ride ticket, 4 red clown nose, 5 juggling pin, 6 goldfish in a bag, 7 dart, 8 ring toss ring, 9 masquerade mask, 10 cymbals, 11 glow stick, 12 hot dog, 13 slushie cup, 14 pretzel, 15 star-shaped glasses, 16 paper crown, 17 water pistol, 18 baseball, 19 jester hat, 20 rubber chicken, 21 token coin, 22 lollipop, 23 kazoo, 24 megaphone, 25 bubble wand.
```

2. mesaj:

```
S23 EMPTY
Edit the S23 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 cotton candy, 2 candy apple, 3 ride ticket, 4 red clown nose, 5 juggling pin, 6 goldfish in a bag, 7 dart, 8 ring toss ring, 9 masquerade mask, 10 cymbals, 11 glow stick, 12 hot dog, 13 slushie cup, 14 pretzel, 15 star-shaped glasses, 16 paper crown, 17 water pistol, 18 baseball, 19 jester hat, 20 rubber chicken, 21 token coin, 22 lollipop, 23 kazoo, 24 megaphone, 25 bubble wand. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S23 ICONS
An icon sheet, not a scene: the 25 hidden objects of S23 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 cotton candy, 2 candy apple, 3 ride ticket, 4 red clown nose, 5 juggling pin, 6 goldfish in a bag, 7 dart, 8 ring toss ring, 9 masquerade mask, 10 cymbals, 11 glow stick, 12 hot dog, 13 slushie cup, 14 pretzel, 15 star-shaped glasses, 16 paper crown, 17 water pistol, 18 baseball, 19 jester hat, 20 rubber chicken, 21 token coin, 22 lollipop, 23 kazoo, 24 megaphone, 25 bubble wand. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S23 FULL B
Edit the S23 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S23 ICONS sheet. Every one goes to a NEW spot far from where it was in S23 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 cotton candy, 2 candy apple, 3 ride ticket, 4 red clown nose, 5 juggling pin, 6 goldfish in a bag, 7 dart, 8 ring toss ring, 9 masquerade mask, 10 cymbals, 11 glow stick, 12 hot dog, 13 slushie cup, 14 pretzel, 15 star-shaped glasses, 16 paper crown, 17 water pistol, 18 baseball, 19 jester hat, 20 rubber chicken, 21 token coin, 22 lollipop, 23 kazoo, 24 megaphone, 25 bubble wand. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S24 · Çiftlik ahırı · klasör `sahne24`

1. mesaj:

```
S24 FULL
Scene brief: A big red barn on a farm: hay bales, stalls with a cow and a horse, chickens, a tractor, milk cans, buckets, wooden ladders to the hayloft, tools on the walls, sunlight through the doors. Palette: barn red, straw yellow, sky blue, grass green.
Hidden objects (25): 1 egg, 2 horseshoe, 3 cowbell, 4 farmer's cap, 5 oil lantern, 6 kitten, 7 puppy, 8 duckling, 9 rabbit, 10 baby goat, 11 barn owl, 12 mouse, 13 pear, 14 carrot, 15 turnip, 16 butter churn, 17 saddle, 18 banjo, 19 corn doll, 20 honey pot, 21 lamb, 22 seed bag, 23 slingshot, 24 beetle, 25 padlock.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 egg, 2 horseshoe, 3 cowbell, 4 farmer's cap, 5 oil lantern, 6 kitten, 7 puppy, 8 duckling, 9 rabbit, 10 baby goat, 11 barn owl, 12 mouse, 13 pear, 14 carrot, 15 turnip, 16 butter churn, 17 saddle, 18 banjo, 19 corn doll, 20 honey pot, 21 lamb, 22 seed bag, 23 slingshot, 24 beetle, 25 padlock.
```

2. mesaj:

```
S24 EMPTY
Edit the S24 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 egg, 2 horseshoe, 3 cowbell, 4 farmer's cap, 5 oil lantern, 6 kitten, 7 puppy, 8 duckling, 9 rabbit, 10 baby goat, 11 barn owl, 12 mouse, 13 pear, 14 carrot, 15 turnip, 16 butter churn, 17 saddle, 18 banjo, 19 corn doll, 20 honey pot, 21 lamb, 22 seed bag, 23 slingshot, 24 beetle, 25 padlock. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S24 ICONS
An icon sheet, not a scene: the 25 hidden objects of S24 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 egg, 2 horseshoe, 3 cowbell, 4 farmer's cap, 5 oil lantern, 6 kitten, 7 puppy, 8 duckling, 9 rabbit, 10 baby goat, 11 barn owl, 12 mouse, 13 pear, 14 carrot, 15 turnip, 16 butter churn, 17 saddle, 18 banjo, 19 corn doll, 20 honey pot, 21 lamb, 22 seed bag, 23 slingshot, 24 beetle, 25 padlock. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S24 FULL B
Edit the S24 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S24 ICONS sheet. Every one goes to a NEW spot far from where it was in S24 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 egg, 2 horseshoe, 3 cowbell, 4 farmer's cap, 5 oil lantern, 6 kitten, 7 puppy, 8 duckling, 9 rabbit, 10 baby goat, 11 barn owl, 12 mouse, 13 pear, 14 carrot, 15 turnip, 16 butter churn, 17 saddle, 18 banjo, 19 corn doll, 20 honey pot, 21 lamb, 22 seed bag, 23 slingshot, 24 beetle, 25 padlock. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S25 · Sonbahar ormanı · klasör `sahne25`

1. mesaj:

```
S25 FULL
Scene brief: An autumn forest clearing: golden and red trees, piles of fallen leaves, a little stream with stones, mushrooms, a fallen log, a wooden bench, a woven picnic basket. Palette: pumpkin orange, crimson, golden yellow, moss green.
Hidden objects (25): 1 acorn, 2 pinecone, 3 squirrel, 4 hedgehog, 5 fox, 6 woodpecker, 7 chestnut, 8 apple, 9 wool hat, 10 mittens, 11 mug of cocoa, 12 small pumpkin, 13 fawn, 14 snail, 15 spider, 16 bunch of berries, 17 pheasant feather, 18 hazelnut, 19 sketchbook, 20 kite, 21 bird nest, 22 badger, 23 caterpillar, 24 cookie, 25 paper boat.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 acorn, 2 pinecone, 3 squirrel, 4 hedgehog, 5 fox, 6 woodpecker, 7 chestnut, 8 apple, 9 wool hat, 10 mittens, 11 mug of cocoa, 12 small pumpkin, 13 fawn, 14 snail, 15 spider, 16 bunch of berries, 17 pheasant feather, 18 hazelnut, 19 sketchbook, 20 kite, 21 bird nest, 22 badger, 23 caterpillar, 24 cookie, 25 paper boat.
```

2. mesaj:

```
S25 EMPTY
Edit the S25 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 acorn, 2 pinecone, 3 squirrel, 4 hedgehog, 5 fox, 6 woodpecker, 7 chestnut, 8 apple, 9 wool hat, 10 mittens, 11 mug of cocoa, 12 small pumpkin, 13 fawn, 14 snail, 15 spider, 16 bunch of berries, 17 pheasant feather, 18 hazelnut, 19 sketchbook, 20 kite, 21 bird nest, 22 badger, 23 caterpillar, 24 cookie, 25 paper boat. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S25 ICONS
An icon sheet, not a scene: the 25 hidden objects of S25 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 acorn, 2 pinecone, 3 squirrel, 4 hedgehog, 5 fox, 6 woodpecker, 7 chestnut, 8 apple, 9 wool hat, 10 mittens, 11 mug of cocoa, 12 small pumpkin, 13 fawn, 14 snail, 15 spider, 16 bunch of berries, 17 pheasant feather, 18 hazelnut, 19 sketchbook, 20 kite, 21 bird nest, 22 badger, 23 caterpillar, 24 cookie, 25 paper boat. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S25 FULL B
Edit the S25 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S25 ICONS sheet. Every one goes to a NEW spot far from where it was in S25 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 acorn, 2 pinecone, 3 squirrel, 4 hedgehog, 5 fox, 6 woodpecker, 7 chestnut, 8 apple, 9 wool hat, 10 mittens, 11 mug of cocoa, 12 small pumpkin, 13 fawn, 14 snail, 15 spider, 16 bunch of berries, 17 pheasant feather, 18 hazelnut, 19 sketchbook, 20 kite, 21 bird nest, 22 badger, 23 caterpillar, 24 cookie, 25 paper boat. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S26 · Mantar ormanı, peri köyü · klasör `sahne26`

1. mesaj:

```
S26 FULL
Scene brief: A fairy village of giant mushrooms in a glowing forest at twilight: mushroom houses with tiny doors and windows, lanterns, moss, flowers, fireflies, a little stream with stepping stones. Palette: glowing teal, magenta, warm lantern gold, deep green.
Hidden objects (25): 1 fairy wings, 2 acorn cup, 3 thimble, 4 ladybug, 5 dandelion, 6 dragonfly, 7 flower crown, 8 bumblebee, 9 tree frog, 10 spool of thread, 11 button, 12 silver bell, 13 tiny harp, 14 pearl, 15 moth, 16 walnut boat, 17 chipmunk, 18 raspberry, 19 sewing needle, 20 honeycomb, 21 leaf umbrella, 22 pan flute, 23 cricket, 24 gemstone, 25 baby bird.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 fairy wings, 2 acorn cup, 3 thimble, 4 ladybug, 5 dandelion, 6 dragonfly, 7 flower crown, 8 bumblebee, 9 tree frog, 10 spool of thread, 11 button, 12 silver bell, 13 tiny harp, 14 pearl, 15 moth, 16 walnut boat, 17 chipmunk, 18 raspberry, 19 sewing needle, 20 honeycomb, 21 leaf umbrella, 22 pan flute, 23 cricket, 24 gemstone, 25 baby bird.
```

2. mesaj:

```
S26 EMPTY
Edit the S26 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 fairy wings, 2 acorn cup, 3 thimble, 4 ladybug, 5 dandelion, 6 dragonfly, 7 flower crown, 8 bumblebee, 9 tree frog, 10 spool of thread, 11 button, 12 silver bell, 13 tiny harp, 14 pearl, 15 moth, 16 walnut boat, 17 chipmunk, 18 raspberry, 19 sewing needle, 20 honeycomb, 21 leaf umbrella, 22 pan flute, 23 cricket, 24 gemstone, 25 baby bird. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S26 ICONS
An icon sheet, not a scene: the 25 hidden objects of S26 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 fairy wings, 2 acorn cup, 3 thimble, 4 ladybug, 5 dandelion, 6 dragonfly, 7 flower crown, 8 bumblebee, 9 tree frog, 10 spool of thread, 11 button, 12 silver bell, 13 tiny harp, 14 pearl, 15 moth, 16 walnut boat, 17 chipmunk, 18 raspberry, 19 sewing needle, 20 honeycomb, 21 leaf umbrella, 22 pan flute, 23 cricket, 24 gemstone, 25 baby bird. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S26 FULL B
Edit the S26 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S26 ICONS sheet. Every one goes to a NEW spot far from where it was in S26 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 fairy wings, 2 acorn cup, 3 thimble, 4 ladybug, 5 dandelion, 6 dragonfly, 7 flower crown, 8 bumblebee, 9 tree frog, 10 spool of thread, 11 button, 12 silver bell, 13 tiny harp, 14 pearl, 15 moth, 16 walnut boat, 17 chipmunk, 18 raspberry, 19 sewing needle, 20 honeycomb, 21 leaf umbrella, 22 pan flute, 23 cricket, 24 gemstone, 25 baby bird. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S27 · Uzay serası · klasör `sahne27`

1. mesaj:

```
S27 FULL
Scene brief: A greenhouse on a space station: glass domes with stars and a ringed planet outside, rows of glowing alien plants, pipes and screens, robot arms, water tanks, metal walkways. Palette: cosmic purple, neon green, silver, glowing blue.
Hidden objects (25): 1 astronaut helmet, 2 spray bottle, 3 seed capsule, 4 little robot, 5 tomato, 6 space glove, 7 wrench, 8 walkie-talkie, 9 food tube, 10 water pouch, 11 flying saucer toy, 12 little alien, 13 meteorite, 14 satellite model, 15 drone, 16 gardening fork, 17 chili pepper, 18 robot bee, 19 star badge, 20 goggles, 21 battery, 22 lunch box, 23 headphones, 24 hamster, 25 planet ball.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 astronaut helmet, 2 spray bottle, 3 seed capsule, 4 little robot, 5 tomato, 6 space glove, 7 wrench, 8 walkie-talkie, 9 food tube, 10 water pouch, 11 flying saucer toy, 12 little alien, 13 meteorite, 14 satellite model, 15 drone, 16 gardening fork, 17 chili pepper, 18 robot bee, 19 star badge, 20 goggles, 21 battery, 22 lunch box, 23 headphones, 24 hamster, 25 planet ball.
```

2. mesaj:

```
S27 EMPTY
Edit the S27 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 astronaut helmet, 2 spray bottle, 3 seed capsule, 4 little robot, 5 tomato, 6 space glove, 7 wrench, 8 walkie-talkie, 9 food tube, 10 water pouch, 11 flying saucer toy, 12 little alien, 13 meteorite, 14 satellite model, 15 drone, 16 gardening fork, 17 chili pepper, 18 robot bee, 19 star badge, 20 goggles, 21 battery, 22 lunch box, 23 headphones, 24 hamster, 25 planet ball. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S27 ICONS
An icon sheet, not a scene: the 25 hidden objects of S27 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 astronaut helmet, 2 spray bottle, 3 seed capsule, 4 little robot, 5 tomato, 6 space glove, 7 wrench, 8 walkie-talkie, 9 food tube, 10 water pouch, 11 flying saucer toy, 12 little alien, 13 meteorite, 14 satellite model, 15 drone, 16 gardening fork, 17 chili pepper, 18 robot bee, 19 star badge, 20 goggles, 21 battery, 22 lunch box, 23 headphones, 24 hamster, 25 planet ball. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S27 FULL B
Edit the S27 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S27 ICONS sheet. Every one goes to a NEW spot far from where it was in S27 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 astronaut helmet, 2 spray bottle, 3 seed capsule, 4 little robot, 5 tomato, 6 space glove, 7 wrench, 8 walkie-talkie, 9 food tube, 10 water pouch, 11 flying saucer toy, 12 little alien, 13 meteorite, 14 satellite model, 15 drone, 16 gardening fork, 17 chili pepper, 18 robot bee, 19 star badge, 20 goggles, 21 battery, 22 lunch box, 23 headphones, 24 hamster, 25 planet ball. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S28 · Bilim laboratuvarı · klasör `sahne28`

1. mesaj:

```
S28 FULL
Scene brief: A bright science laboratory: lab benches with glassware, bubbling flasks, microscopes, shelves of jars and specimens, a blackboard with drawings and no letters, a skeleton model, computers. Palette: clean white, lab blue, bubbling green, orange.
Hidden objects (25): 1 horseshoe magnet, 2 rubber gloves, 3 lab coat, 4 stopwatch, 5 tweezers, 6 petri dish, 7 light bulb, 8 DNA model, 9 atom model, 10 prism, 11 crystal geode, 12 sprouting bean, 13 thermometer, 14 pipette, 15 white mouse, 16 solar system model, 17 volcano model, 18 funnel, 19 tuning fork, 20 clipboard, 21 eraser, 22 mug, 23 bouncy ball, 24 rubber duck, 25 periscope.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 horseshoe magnet, 2 rubber gloves, 3 lab coat, 4 stopwatch, 5 tweezers, 6 petri dish, 7 light bulb, 8 DNA model, 9 atom model, 10 prism, 11 crystal geode, 12 sprouting bean, 13 thermometer, 14 pipette, 15 white mouse, 16 solar system model, 17 volcano model, 18 funnel, 19 tuning fork, 20 clipboard, 21 eraser, 22 mug, 23 bouncy ball, 24 rubber duck, 25 periscope.
```

2. mesaj:

```
S28 EMPTY
Edit the S28 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 horseshoe magnet, 2 rubber gloves, 3 lab coat, 4 stopwatch, 5 tweezers, 6 petri dish, 7 light bulb, 8 DNA model, 9 atom model, 10 prism, 11 crystal geode, 12 sprouting bean, 13 thermometer, 14 pipette, 15 white mouse, 16 solar system model, 17 volcano model, 18 funnel, 19 tuning fork, 20 clipboard, 21 eraser, 22 mug, 23 bouncy ball, 24 rubber duck, 25 periscope. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S28 ICONS
An icon sheet, not a scene: the 25 hidden objects of S28 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 horseshoe magnet, 2 rubber gloves, 3 lab coat, 4 stopwatch, 5 tweezers, 6 petri dish, 7 light bulb, 8 DNA model, 9 atom model, 10 prism, 11 crystal geode, 12 sprouting bean, 13 thermometer, 14 pipette, 15 white mouse, 16 solar system model, 17 volcano model, 18 funnel, 19 tuning fork, 20 clipboard, 21 eraser, 22 mug, 23 bouncy ball, 24 rubber duck, 25 periscope. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S28 FULL B
Edit the S28 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S28 ICONS sheet. Every one goes to a NEW spot far from where it was in S28 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 horseshoe magnet, 2 rubber gloves, 3 lab coat, 4 stopwatch, 5 tweezers, 6 petri dish, 7 light bulb, 8 DNA model, 9 atom model, 10 prism, 11 crystal geode, 12 sprouting bean, 13 thermometer, 14 pipette, 15 white mouse, 16 solar system model, 17 volcano model, 18 funnel, 19 tuning fork, 20 clipboard, 21 eraser, 22 mug, 23 bouncy ball, 24 rubber duck, 25 periscope. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S29 · Mucit atölyesi · klasör `sahne29`

1. mesaj:

```
S29 FULL
Scene brief: An inventor's workshop: workbenches covered with gears, springs and tools, half-built machines, pipes and valves on the walls, blueprints pinned up, a big window, copper lamps. Palette: copper, brass, steel blue, warm orange.
Hidden objects (25): 1 aviator goggles, 2 wind-up key, 3 mechanical owl, 4 propeller, 5 vacuum tube, 6 oil can, 7 mechanical spider, 8 jetpack, 9 parachute, 10 ear trumpet, 11 hot air balloon model, 12 glider model, 13 jeweler's loupe, 14 measuring tape, 15 drawing compass, 16 film reel, 17 coffee pot, 18 toaster, 19 bicycle wheel, 20 crank handle, 21 metronome, 22 hamster wheel, 23 teddy bear, 24 bellows, 25 pocket watch.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 aviator goggles, 2 wind-up key, 3 mechanical owl, 4 propeller, 5 vacuum tube, 6 oil can, 7 mechanical spider, 8 jetpack, 9 parachute, 10 ear trumpet, 11 hot air balloon model, 12 glider model, 13 jeweler's loupe, 14 measuring tape, 15 drawing compass, 16 film reel, 17 coffee pot, 18 toaster, 19 bicycle wheel, 20 crank handle, 21 metronome, 22 hamster wheel, 23 teddy bear, 24 bellows, 25 pocket watch.
```

2. mesaj:

```
S29 EMPTY
Edit the S29 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 aviator goggles, 2 wind-up key, 3 mechanical owl, 4 propeller, 5 vacuum tube, 6 oil can, 7 mechanical spider, 8 jetpack, 9 parachute, 10 ear trumpet, 11 hot air balloon model, 12 glider model, 13 jeweler's loupe, 14 measuring tape, 15 drawing compass, 16 film reel, 17 coffee pot, 18 toaster, 19 bicycle wheel, 20 crank handle, 21 metronome, 22 hamster wheel, 23 teddy bear, 24 bellows, 25 pocket watch. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S29 ICONS
An icon sheet, not a scene: the 25 hidden objects of S29 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 aviator goggles, 2 wind-up key, 3 mechanical owl, 4 propeller, 5 vacuum tube, 6 oil can, 7 mechanical spider, 8 jetpack, 9 parachute, 10 ear trumpet, 11 hot air balloon model, 12 glider model, 13 jeweler's loupe, 14 measuring tape, 15 drawing compass, 16 film reel, 17 coffee pot, 18 toaster, 19 bicycle wheel, 20 crank handle, 21 metronome, 22 hamster wheel, 23 teddy bear, 24 bellows, 25 pocket watch. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S29 FULL B
Edit the S29 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S29 ICONS sheet. Every one goes to a NEW spot far from where it was in S29 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 aviator goggles, 2 wind-up key, 3 mechanical owl, 4 propeller, 5 vacuum tube, 6 oil can, 7 mechanical spider, 8 jetpack, 9 parachute, 10 ear trumpet, 11 hot air balloon model, 12 glider model, 13 jeweler's loupe, 14 measuring tape, 15 drawing compass, 16 film reel, 17 coffee pot, 18 toaster, 19 bicycle wheel, 20 crank handle, 21 metronome, 22 hamster wheel, 23 teddy bear, 24 bellows, 25 pocket watch. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S30 · Dinozor fosili müzesi · klasör `sahne30`

1. mesaj:

```
S30 FULL
Scene brief: A dinosaur fossil museum hall: big skeletons on platforms, glass display cases of fossils and rocks, plants, velvet ropes, explorers' gear, a high window with daylight. Palette: sandstone beige, jungle green, sky blue, amber.
Hidden objects (25): 1 dinosaur egg, 2 plush dinosaur, 3 amber stone, 4 magnifying glass, 5 camera, 6 dinosaur mask, 7 balloon, 8 juice box, 9 baseball cap, 10 audio guide, 11 crayon, 12 pencil, 13 toy pterodactyl, 14 dodo figurine, 15 mammoth figurine, 16 umbrella, 17 water bottle, 18 sunglasses, 19 gift bag, 20 popsicle, 21 sneaker, 22 guard's whistle, 23 stuffed sloth, 24 spiral shell, 25 toy helicopter.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 dinosaur egg, 2 plush dinosaur, 3 amber stone, 4 magnifying glass, 5 camera, 6 dinosaur mask, 7 balloon, 8 juice box, 9 baseball cap, 10 audio guide, 11 crayon, 12 pencil, 13 toy pterodactyl, 14 dodo figurine, 15 mammoth figurine, 16 umbrella, 17 water bottle, 18 sunglasses, 19 gift bag, 20 popsicle, 21 sneaker, 22 guard's whistle, 23 stuffed sloth, 24 spiral shell, 25 toy helicopter.
```

2. mesaj:

```
S30 EMPTY
Edit the S30 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 dinosaur egg, 2 plush dinosaur, 3 amber stone, 4 magnifying glass, 5 camera, 6 dinosaur mask, 7 balloon, 8 juice box, 9 baseball cap, 10 audio guide, 11 crayon, 12 pencil, 13 toy pterodactyl, 14 dodo figurine, 15 mammoth figurine, 16 umbrella, 17 water bottle, 18 sunglasses, 19 gift bag, 20 popsicle, 21 sneaker, 22 guard's whistle, 23 stuffed sloth, 24 spiral shell, 25 toy helicopter. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S30 ICONS
An icon sheet, not a scene: the 25 hidden objects of S30 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 dinosaur egg, 2 plush dinosaur, 3 amber stone, 4 magnifying glass, 5 camera, 6 dinosaur mask, 7 balloon, 8 juice box, 9 baseball cap, 10 audio guide, 11 crayon, 12 pencil, 13 toy pterodactyl, 14 dodo figurine, 15 mammoth figurine, 16 umbrella, 17 water bottle, 18 sunglasses, 19 gift bag, 20 popsicle, 21 sneaker, 22 guard's whistle, 23 stuffed sloth, 24 spiral shell, 25 toy helicopter. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S30 FULL B
Edit the S30 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S30 ICONS sheet. Every one goes to a NEW spot far from where it was in S30 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 dinosaur egg, 2 plush dinosaur, 3 amber stone, 4 magnifying glass, 5 camera, 6 dinosaur mask, 7 balloon, 8 juice box, 9 baseball cap, 10 audio guide, 11 crayon, 12 pencil, 13 toy pterodactyl, 14 dodo figurine, 15 mammoth figurine, 16 umbrella, 17 water bottle, 18 sunglasses, 19 gift bag, 20 popsicle, 21 sneaker, 22 guard's whistle, 23 stuffed sloth, 24 spiral shell, 25 toy helicopter. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S31 · Mısır mezar odası · klasör `sahne31`

1. mesaj:

```
S31 FULL
Scene brief: An ancient Egyptian tomb chamber: painted walls with figures and no writing, golden statues, a sarcophagus, treasure chests, jars, torches, sand on the floor. Palette: sand gold, lapis blue, turquoise, terracotta.
Hidden objects (25): 1 scarab, 2 ankh, 3 cat amulet, 4 golden mask, 5 crook, 6 papyrus scroll, 7 eye amulet, 8 oil lamp, 9 reed sandal, 10 cobra, 11 sistrum, 12 pith helmet, 13 pickaxe, 14 beaded collar, 15 obelisk figurine, 16 pyramid model, 17 lotus flower, 18 feather fan, 19 bronze mirror, 20 reed boat, 21 pomegranate, 22 game piece, 23 signet ring, 24 falcon figurine, 25 canteen.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 scarab, 2 ankh, 3 cat amulet, 4 golden mask, 5 crook, 6 papyrus scroll, 7 eye amulet, 8 oil lamp, 9 reed sandal, 10 cobra, 11 sistrum, 12 pith helmet, 13 pickaxe, 14 beaded collar, 15 obelisk figurine, 16 pyramid model, 17 lotus flower, 18 feather fan, 19 bronze mirror, 20 reed boat, 21 pomegranate, 22 game piece, 23 signet ring, 24 falcon figurine, 25 canteen.
```

2. mesaj:

```
S31 EMPTY
Edit the S31 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 scarab, 2 ankh, 3 cat amulet, 4 golden mask, 5 crook, 6 papyrus scroll, 7 eye amulet, 8 oil lamp, 9 reed sandal, 10 cobra, 11 sistrum, 12 pith helmet, 13 pickaxe, 14 beaded collar, 15 obelisk figurine, 16 pyramid model, 17 lotus flower, 18 feather fan, 19 bronze mirror, 20 reed boat, 21 pomegranate, 22 game piece, 23 signet ring, 24 falcon figurine, 25 canteen. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S31 ICONS
An icon sheet, not a scene: the 25 hidden objects of S31 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 scarab, 2 ankh, 3 cat amulet, 4 golden mask, 5 crook, 6 papyrus scroll, 7 eye amulet, 8 oil lamp, 9 reed sandal, 10 cobra, 11 sistrum, 12 pith helmet, 13 pickaxe, 14 beaded collar, 15 obelisk figurine, 16 pyramid model, 17 lotus flower, 18 feather fan, 19 bronze mirror, 20 reed boat, 21 pomegranate, 22 game piece, 23 signet ring, 24 falcon figurine, 25 canteen. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S31 FULL B
Edit the S31 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S31 ICONS sheet. Every one goes to a NEW spot far from where it was in S31 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 scarab, 2 ankh, 3 cat amulet, 4 golden mask, 5 crook, 6 papyrus scroll, 7 eye amulet, 8 oil lamp, 9 reed sandal, 10 cobra, 11 sistrum, 12 pith helmet, 13 pickaxe, 14 beaded collar, 15 obelisk figurine, 16 pyramid model, 17 lotus flower, 18 feather fan, 19 bronze mirror, 20 reed boat, 21 pomegranate, 22 game piece, 23 signet ring, 24 falcon figurine, 25 canteen. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S32 · Ortaçağ kalesi hazine odası · klasör `sahne32`

1. mesaj:

```
S32 FULL
Scene brief: A medieval castle treasure room: stone walls with banners, heaps of gold coins, chests, suits of armor, shields and swords on the walls, candles, a throne. Palette: royal red, gold, stone grey, deep blue.
Hidden objects (25): 1 crown, 2 scepter, 3 golden orb, 4 jeweled goblet, 5 ruby, 6 emerald necklace, 7 iron key ring, 8 griffin figurine, 9 lute, 10 hunting horn, 11 chess king, 12 royal seal, 13 hourglass, 14 mouse, 15 jester doll, 16 velvet glove, 17 music box, 18 unicorn figurine, 19 brooch, 20 gold bar, 21 brass lamp, 22 raven, 23 golden apple, 24 jewel box, 25 yo-yo.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 crown, 2 scepter, 3 golden orb, 4 jeweled goblet, 5 ruby, 6 emerald necklace, 7 iron key ring, 8 griffin figurine, 9 lute, 10 hunting horn, 11 chess king, 12 royal seal, 13 hourglass, 14 mouse, 15 jester doll, 16 velvet glove, 17 music box, 18 unicorn figurine, 19 brooch, 20 gold bar, 21 brass lamp, 22 raven, 23 golden apple, 24 jewel box, 25 yo-yo.
```

2. mesaj:

```
S32 EMPTY
Edit the S32 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 crown, 2 scepter, 3 golden orb, 4 jeweled goblet, 5 ruby, 6 emerald necklace, 7 iron key ring, 8 griffin figurine, 9 lute, 10 hunting horn, 11 chess king, 12 royal seal, 13 hourglass, 14 mouse, 15 jester doll, 16 velvet glove, 17 music box, 18 unicorn figurine, 19 brooch, 20 gold bar, 21 brass lamp, 22 raven, 23 golden apple, 24 jewel box, 25 yo-yo. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S32 ICONS
An icon sheet, not a scene: the 25 hidden objects of S32 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 crown, 2 scepter, 3 golden orb, 4 jeweled goblet, 5 ruby, 6 emerald necklace, 7 iron key ring, 8 griffin figurine, 9 lute, 10 hunting horn, 11 chess king, 12 royal seal, 13 hourglass, 14 mouse, 15 jester doll, 16 velvet glove, 17 music box, 18 unicorn figurine, 19 brooch, 20 gold bar, 21 brass lamp, 22 raven, 23 golden apple, 24 jewel box, 25 yo-yo. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S32 FULL B
Edit the S32 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S32 ICONS sheet. Every one goes to a NEW spot far from where it was in S32 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 crown, 2 scepter, 3 golden orb, 4 jeweled goblet, 5 ruby, 6 emerald necklace, 7 iron key ring, 8 griffin figurine, 9 lute, 10 hunting horn, 11 chess king, 12 royal seal, 13 hourglass, 14 mouse, 15 jester doll, 16 velvet glove, 17 music box, 18 unicorn figurine, 19 brooch, 20 gold bar, 21 brass lamp, 22 raven, 23 golden apple, 24 jewel box, 25 yo-yo. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S33 · Cadı kulübesi · klasör `sahne33`

1. mesaj:

```
S33 FULL
Scene brief: A witch's cottage: a bubbling cauldron over a fire, shelves of potion bottles and jars, dried herbs, a broom, a spinning wheel, candles, a black cat on a stool, a round window with a moon. Palette: deep purple, potion green, pumpkin orange, candle gold.
Hidden objects (25): 1 witch hat, 2 spell book, 3 crystal ball, 4 toad, 5 bat, 6 spider, 7 owl, 8 gourd, 9 green apple, 10 ladle, 11 red toadstool, 12 raven feather, 13 lizard, 14 golden egg, 15 rag doll, 16 old key, 17 teapot, 18 ball of yarn, 19 pointy shoe, 20 moth, 21 beet, 22 rat, 23 cupcake, 24 striped sock, 25 paper airplane.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 witch hat, 2 spell book, 3 crystal ball, 4 toad, 5 bat, 6 spider, 7 owl, 8 gourd, 9 green apple, 10 ladle, 11 red toadstool, 12 raven feather, 13 lizard, 14 golden egg, 15 rag doll, 16 old key, 17 teapot, 18 ball of yarn, 19 pointy shoe, 20 moth, 21 beet, 22 rat, 23 cupcake, 24 striped sock, 25 paper airplane.
```

2. mesaj:

```
S33 EMPTY
Edit the S33 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 witch hat, 2 spell book, 3 crystal ball, 4 toad, 5 bat, 6 spider, 7 owl, 8 gourd, 9 green apple, 10 ladle, 11 red toadstool, 12 raven feather, 13 lizard, 14 golden egg, 15 rag doll, 16 old key, 17 teapot, 18 ball of yarn, 19 pointy shoe, 20 moth, 21 beet, 22 rat, 23 cupcake, 24 striped sock, 25 paper airplane. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S33 ICONS
An icon sheet, not a scene: the 25 hidden objects of S33 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 witch hat, 2 spell book, 3 crystal ball, 4 toad, 5 bat, 6 spider, 7 owl, 8 gourd, 9 green apple, 10 ladle, 11 red toadstool, 12 raven feather, 13 lizard, 14 golden egg, 15 rag doll, 16 old key, 17 teapot, 18 ball of yarn, 19 pointy shoe, 20 moth, 21 beet, 22 rat, 23 cupcake, 24 striped sock, 25 paper airplane. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S33 FULL B
Edit the S33 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S33 ICONS sheet. Every one goes to a NEW spot far from where it was in S33 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 witch hat, 2 spell book, 3 crystal ball, 4 toad, 5 bat, 6 spider, 7 owl, 8 gourd, 9 green apple, 10 ladle, 11 red toadstool, 12 raven feather, 13 lizard, 14 golden egg, 15 rag doll, 16 old key, 17 teapot, 18 ball of yarn, 19 pointy shoe, 20 moth, 21 beet, 22 rat, 23 cupcake, 24 striped sock, 25 paper airplane. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S34 · Hayalet konak, ay ışığı · klasör `sahne34`

1. mesaj:

```
S34 FULL
Scene brief: A haunted mansion hall in moonlight: a grand staircase, dusty portraits, cobwebs, candelabras, an old piano, a grandfather clock, armchairs with sheets, moonlight through tall windows. Palette: moonlight blue, purple, ghostly green, candle gold.
Hidden objects (25): 1 little ghost, 2 rusty key, 3 bat, 4 black cat, 5 jack-in-the-box, 6 porcelain doll, 7 lace veil, 8 skull, 9 chain, 10 cracked teacup, 11 hand mirror, 12 quill pen, 13 sealed letter, 14 black rose, 15 mouse, 16 wedding ring, 17 violin, 18 magnifying glass, 19 servant bell, 20 white glove, 21 goblet, 22 spider, 23 diary, 24 locket, 25 roller skate.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 little ghost, 2 rusty key, 3 bat, 4 black cat, 5 jack-in-the-box, 6 porcelain doll, 7 lace veil, 8 skull, 9 chain, 10 cracked teacup, 11 hand mirror, 12 quill pen, 13 sealed letter, 14 black rose, 15 mouse, 16 wedding ring, 17 violin, 18 magnifying glass, 19 servant bell, 20 white glove, 21 goblet, 22 spider, 23 diary, 24 locket, 25 roller skate.
```

2. mesaj:

```
S34 EMPTY
Edit the S34 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 little ghost, 2 rusty key, 3 bat, 4 black cat, 5 jack-in-the-box, 6 porcelain doll, 7 lace veil, 8 skull, 9 chain, 10 cracked teacup, 11 hand mirror, 12 quill pen, 13 sealed letter, 14 black rose, 15 mouse, 16 wedding ring, 17 violin, 18 magnifying glass, 19 servant bell, 20 white glove, 21 goblet, 22 spider, 23 diary, 24 locket, 25 roller skate. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S34 ICONS
An icon sheet, not a scene: the 25 hidden objects of S34 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 little ghost, 2 rusty key, 3 bat, 4 black cat, 5 jack-in-the-box, 6 porcelain doll, 7 lace veil, 8 skull, 9 chain, 10 cracked teacup, 11 hand mirror, 12 quill pen, 13 sealed letter, 14 black rose, 15 mouse, 16 wedding ring, 17 violin, 18 magnifying glass, 19 servant bell, 20 white glove, 21 goblet, 22 spider, 23 diary, 24 locket, 25 roller skate. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S34 FULL B
Edit the S34 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S34 ICONS sheet. Every one goes to a NEW spot far from where it was in S34 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 little ghost, 2 rusty key, 3 bat, 4 black cat, 5 jack-in-the-box, 6 porcelain doll, 7 lace veil, 8 skull, 9 chain, 10 cracked teacup, 11 hand mirror, 12 quill pen, 13 sealed letter, 14 black rose, 15 mouse, 16 wedding ring, 17 violin, 18 magnifying glass, 19 servant bell, 20 white glove, 21 goblet, 22 spider, 23 diary, 24 locket, 25 roller skate. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S35 · Kovboy kasabası salonu · klasör `sahne35`

1. mesaj:

```
S35 FULL
Scene brief: A cowboy town saloon: a long wooden bar, swinging doors, a piano, round tables with chairs, lanterns, wanted posters with only drawings, barrels, a staircase, desert light through the windows. Palette: dusty orange, wood brown, sky blue, brass.
Hidden objects (25): 1 cowboy hat, 2 sheriff badge, 3 horseshoe, 4 lasso, 5 spur, 6 cowboy boot, 7 harmonica, 8 playing card, 9 gold nugget, 10 bandana, 11 tin plate, 12 cactus, 13 snake, 14 wagon wheel, 15 saddlebag, 16 dinner bell, 17 gold pan, 18 glass of milk, 19 eagle feather, 20 hound dog, 21 armadillo, 22 tumbleweed, 23 stick horse, 24 comb, 25 feather duster.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 cowboy hat, 2 sheriff badge, 3 horseshoe, 4 lasso, 5 spur, 6 cowboy boot, 7 harmonica, 8 playing card, 9 gold nugget, 10 bandana, 11 tin plate, 12 cactus, 13 snake, 14 wagon wheel, 15 saddlebag, 16 dinner bell, 17 gold pan, 18 glass of milk, 19 eagle feather, 20 hound dog, 21 armadillo, 22 tumbleweed, 23 stick horse, 24 comb, 25 feather duster.
```

2. mesaj:

```
S35 EMPTY
Edit the S35 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 cowboy hat, 2 sheriff badge, 3 horseshoe, 4 lasso, 5 spur, 6 cowboy boot, 7 harmonica, 8 playing card, 9 gold nugget, 10 bandana, 11 tin plate, 12 cactus, 13 snake, 14 wagon wheel, 15 saddlebag, 16 dinner bell, 17 gold pan, 18 glass of milk, 19 eagle feather, 20 hound dog, 21 armadillo, 22 tumbleweed, 23 stick horse, 24 comb, 25 feather duster. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S35 ICONS
An icon sheet, not a scene: the 25 hidden objects of S35 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 cowboy hat, 2 sheriff badge, 3 horseshoe, 4 lasso, 5 spur, 6 cowboy boot, 7 harmonica, 8 playing card, 9 gold nugget, 10 bandana, 11 tin plate, 12 cactus, 13 snake, 14 wagon wheel, 15 saddlebag, 16 dinner bell, 17 gold pan, 18 glass of milk, 19 eagle feather, 20 hound dog, 21 armadillo, 22 tumbleweed, 23 stick horse, 24 comb, 25 feather duster. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S35 FULL B
Edit the S35 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S35 ICONS sheet. Every one goes to a NEW spot far from where it was in S35 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 cowboy hat, 2 sheriff badge, 3 horseshoe, 4 lasso, 5 spur, 6 cowboy boot, 7 harmonica, 8 playing card, 9 gold nugget, 10 bandana, 11 tin plate, 12 cactus, 13 snake, 14 wagon wheel, 15 saddlebag, 16 dinner bell, 17 gold pan, 18 glass of milk, 19 eagle feather, 20 hound dog, 21 armadillo, 22 tumbleweed, 23 stick horse, 24 comb, 25 feather duster. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S36 · Tiyatro kulisi · klasör `sahne36`

1. mesaj:

```
S36 FULL
Scene brief: Backstage of a theater: costume racks, mirrors with light bulbs, painted sets, trunks, props, ropes and sandbags, a ladder, a spotlight, velvet curtains. Palette: velvet red, gold, black, warm spotlight yellow.
Hidden objects (25): 1 comedy mask, 2 tiara, 3 ballet shoe, 4 feather boa, 5 wig, 6 makeup brush, 7 powder puff, 8 single rose, 9 top hat, 10 wooden sword, 11 fake mustache, 12 round glasses, 13 tutu, 14 tambourine, 15 conductor's baton, 16 megaphone, 17 pincushion, 18 scissors, 19 glitter star, 20 marionette, 21 coffee cup, 22 laurel wreath, 23 cat, 24 banana, 25 goldfish bowl.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 comedy mask, 2 tiara, 3 ballet shoe, 4 feather boa, 5 wig, 6 makeup brush, 7 powder puff, 8 single rose, 9 top hat, 10 wooden sword, 11 fake mustache, 12 round glasses, 13 tutu, 14 tambourine, 15 conductor's baton, 16 megaphone, 17 pincushion, 18 scissors, 19 glitter star, 20 marionette, 21 coffee cup, 22 laurel wreath, 23 cat, 24 banana, 25 goldfish bowl.
```

2. mesaj:

```
S36 EMPTY
Edit the S36 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 comedy mask, 2 tiara, 3 ballet shoe, 4 feather boa, 5 wig, 6 makeup brush, 7 powder puff, 8 single rose, 9 top hat, 10 wooden sword, 11 fake mustache, 12 round glasses, 13 tutu, 14 tambourine, 15 conductor's baton, 16 megaphone, 17 pincushion, 18 scissors, 19 glitter star, 20 marionette, 21 coffee cup, 22 laurel wreath, 23 cat, 24 banana, 25 goldfish bowl. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S36 ICONS
An icon sheet, not a scene: the 25 hidden objects of S36 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 comedy mask, 2 tiara, 3 ballet shoe, 4 feather boa, 5 wig, 6 makeup brush, 7 powder puff, 8 single rose, 9 top hat, 10 wooden sword, 11 fake mustache, 12 round glasses, 13 tutu, 14 tambourine, 15 conductor's baton, 16 megaphone, 17 pincushion, 18 scissors, 19 glitter star, 20 marionette, 21 coffee cup, 22 laurel wreath, 23 cat, 24 banana, 25 goldfish bowl. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S36 FULL B
Edit the S36 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S36 ICONS sheet. Every one goes to a NEW spot far from where it was in S36 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 comedy mask, 2 tiara, 3 ballet shoe, 4 feather boa, 5 wig, 6 makeup brush, 7 powder puff, 8 single rose, 9 top hat, 10 wooden sword, 11 fake mustache, 12 round glasses, 13 tutu, 14 tambourine, 15 conductor's baton, 16 megaphone, 17 pincushion, 18 scissors, 19 glitter star, 20 marionette, 21 coffee cup, 22 laurel wreath, 23 cat, 24 banana, 25 goldfish bowl. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S37 · Film seti, uydurma kovboy filmi · klasör `sahne37`

1. mesaj:

```
S37 FULL
Scene brief: A film set for a made-up cowboy film: a painted desert backdrop, a fake wooden storefront, cameras on tripods, lights on stands, director's chairs, cables, prop barrels and hay. Palette: desert orange, sky blue, black equipment, warm light.
Hidden objects (25): 1 clapperboard, 2 film reel, 3 headset, 4 walkie-talkie, 5 donut, 6 fake beard, 7 popcorn box, 8 sunglasses, 9 beret, 10 rubber snake, 11 covered wagon model, 12 fiddle, 13 desk fan, 14 roll of tape, 15 microphone, 16 chihuahua, 17 spray can, 18 triangle, 19 boot, 20 poncho, 21 sack of gold, 22 vulture, 23 cow skull, 24 hairbrush, 25 slice of pizza.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 clapperboard, 2 film reel, 3 headset, 4 walkie-talkie, 5 donut, 6 fake beard, 7 popcorn box, 8 sunglasses, 9 beret, 10 rubber snake, 11 covered wagon model, 12 fiddle, 13 desk fan, 14 roll of tape, 15 microphone, 16 chihuahua, 17 spray can, 18 triangle, 19 boot, 20 poncho, 21 sack of gold, 22 vulture, 23 cow skull, 24 hairbrush, 25 slice of pizza.
```

2. mesaj:

```
S37 EMPTY
Edit the S37 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 clapperboard, 2 film reel, 3 headset, 4 walkie-talkie, 5 donut, 6 fake beard, 7 popcorn box, 8 sunglasses, 9 beret, 10 rubber snake, 11 covered wagon model, 12 fiddle, 13 desk fan, 14 roll of tape, 15 microphone, 16 chihuahua, 17 spray can, 18 triangle, 19 boot, 20 poncho, 21 sack of gold, 22 vulture, 23 cow skull, 24 hairbrush, 25 slice of pizza. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S37 ICONS
An icon sheet, not a scene: the 25 hidden objects of S37 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 clapperboard, 2 film reel, 3 headset, 4 walkie-talkie, 5 donut, 6 fake beard, 7 popcorn box, 8 sunglasses, 9 beret, 10 rubber snake, 11 covered wagon model, 12 fiddle, 13 desk fan, 14 roll of tape, 15 microphone, 16 chihuahua, 17 spray can, 18 triangle, 19 boot, 20 poncho, 21 sack of gold, 22 vulture, 23 cow skull, 24 hairbrush, 25 slice of pizza. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S37 FULL B
Edit the S37 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S37 ICONS sheet. Every one goes to a NEW spot far from where it was in S37 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 clapperboard, 2 film reel, 3 headset, 4 walkie-talkie, 5 donut, 6 fake beard, 7 popcorn box, 8 sunglasses, 9 beret, 10 rubber snake, 11 covered wagon model, 12 fiddle, 13 desk fan, 14 roll of tape, 15 microphone, 16 chihuahua, 17 spray can, 18 triangle, 19 boot, 20 poncho, 21 sack of gold, 22 vulture, 23 cow skull, 24 hairbrush, 25 slice of pizza. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S38 · Uydurma süper kahramanın gizli üssü · klasör `sahne38`

1. mesaj:

```
S38 FULL
Scene brief: The secret base of a made-up superhero: a cave with big screens, a workbench, gadgets on shelves, a parked hero car, glowing panels, a costume in a glass case with an invented emblem. Palette: dark steel blue, neon cyan, red, yellow.
Hidden objects (25): 1 hero eye mask, 2 folded cape, 3 grappling hook, 4 utility belt, 5 boomerang, 6 hero glove, 7 lightning badge, 8 rocket boots, 9 wrist communicator, 10 tiny camera, 11 laser pen, 12 robot dog, 13 ferret, 14 glowing crystal, 15 access card, 16 night goggles, 17 flashlight, 18 screwdriver, 19 burger, 20 dumbbell, 21 trophy, 22 radar dish model, 23 motorcycle helmet, 24 skateboard, 25 bunny slipper.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 hero eye mask, 2 folded cape, 3 grappling hook, 4 utility belt, 5 boomerang, 6 hero glove, 7 lightning badge, 8 rocket boots, 9 wrist communicator, 10 tiny camera, 11 laser pen, 12 robot dog, 13 ferret, 14 glowing crystal, 15 access card, 16 night goggles, 17 flashlight, 18 screwdriver, 19 burger, 20 dumbbell, 21 trophy, 22 radar dish model, 23 motorcycle helmet, 24 skateboard, 25 bunny slipper.
```

2. mesaj:

```
S38 EMPTY
Edit the S38 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 hero eye mask, 2 folded cape, 3 grappling hook, 4 utility belt, 5 boomerang, 6 hero glove, 7 lightning badge, 8 rocket boots, 9 wrist communicator, 10 tiny camera, 11 laser pen, 12 robot dog, 13 ferret, 14 glowing crystal, 15 access card, 16 night goggles, 17 flashlight, 18 screwdriver, 19 burger, 20 dumbbell, 21 trophy, 22 radar dish model, 23 motorcycle helmet, 24 skateboard, 25 bunny slipper. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S38 ICONS
An icon sheet, not a scene: the 25 hidden objects of S38 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 hero eye mask, 2 folded cape, 3 grappling hook, 4 utility belt, 5 boomerang, 6 hero glove, 7 lightning badge, 8 rocket boots, 9 wrist communicator, 10 tiny camera, 11 laser pen, 12 robot dog, 13 ferret, 14 glowing crystal, 15 access card, 16 night goggles, 17 flashlight, 18 screwdriver, 19 burger, 20 dumbbell, 21 trophy, 22 radar dish model, 23 motorcycle helmet, 24 skateboard, 25 bunny slipper. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S38 FULL B
Edit the S38 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S38 ICONS sheet. Every one goes to a NEW spot far from where it was in S38 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 hero eye mask, 2 folded cape, 3 grappling hook, 4 utility belt, 5 boomerang, 6 hero glove, 7 lightning badge, 8 rocket boots, 9 wrist communicator, 10 tiny camera, 11 laser pen, 12 robot dog, 13 ferret, 14 glowing crystal, 15 access card, 16 night goggles, 17 flashlight, 18 screwdriver, 19 burger, 20 dumbbell, 21 trophy, 22 radar dish model, 23 motorcycle helmet, 24 skateboard, 25 bunny slipper. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S39 · Dedektif ofisi, yağmurlu gece · klasör `sahne39`

1. mesaj:

```
S39 FULL
Scene brief: A detective's office on a rainy night: a desk with a lamp, file cabinets, a map with pins and strings, a coat stand, a window with rain and city lights, stacks of papers, a typewriter. Palette: night blue, lamp yellow, brown leather, grey.
Hidden objects (25): 1 magnifying glass, 2 fedora, 3 fingerprint card, 4 handcuffs, 5 police badge, 6 notepad, 7 pen, 8 camera, 9 coffee mug, 10 sandwich, 11 umbrella, 12 wristwatch, 13 key, 14 telephone, 15 envelope, 16 muddy boot, 17 tabby cat, 18 spectacles, 19 padlock, 20 matchbox, 21 leather glove, 22 photograph, 23 chess pawn, 24 old radio, 25 banana peel.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 magnifying glass, 2 fedora, 3 fingerprint card, 4 handcuffs, 5 police badge, 6 notepad, 7 pen, 8 camera, 9 coffee mug, 10 sandwich, 11 umbrella, 12 wristwatch, 13 key, 14 telephone, 15 envelope, 16 muddy boot, 17 tabby cat, 18 spectacles, 19 padlock, 20 matchbox, 21 leather glove, 22 photograph, 23 chess pawn, 24 old radio, 25 banana peel.
```

2. mesaj:

```
S39 EMPTY
Edit the S39 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 magnifying glass, 2 fedora, 3 fingerprint card, 4 handcuffs, 5 police badge, 6 notepad, 7 pen, 8 camera, 9 coffee mug, 10 sandwich, 11 umbrella, 12 wristwatch, 13 key, 14 telephone, 15 envelope, 16 muddy boot, 17 tabby cat, 18 spectacles, 19 padlock, 20 matchbox, 21 leather glove, 22 photograph, 23 chess pawn, 24 old radio, 25 banana peel. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S39 ICONS
An icon sheet, not a scene: the 25 hidden objects of S39 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 magnifying glass, 2 fedora, 3 fingerprint card, 4 handcuffs, 5 police badge, 6 notepad, 7 pen, 8 camera, 9 coffee mug, 10 sandwich, 11 umbrella, 12 wristwatch, 13 key, 14 telephone, 15 envelope, 16 muddy boot, 17 tabby cat, 18 spectacles, 19 padlock, 20 matchbox, 21 leather glove, 22 photograph, 23 chess pawn, 24 old radio, 25 banana peel. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S39 FULL B
Edit the S39 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S39 ICONS sheet. Every one goes to a NEW spot far from where it was in S39 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 magnifying glass, 2 fedora, 3 fingerprint card, 4 handcuffs, 5 police badge, 6 notepad, 7 pen, 8 camera, 9 coffee mug, 10 sandwich, 11 umbrella, 12 wristwatch, 13 key, 14 telephone, 15 envelope, 16 muddy boot, 17 tabby cat, 18 spectacles, 19 padlock, 20 matchbox, 21 leather glove, 22 photograph, 23 chess pawn, 24 old radio, 25 banana peel. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S40 · Sihirbaz gösteri sahnesi · klasör `sahne40`

1. mesaj:

```
S40 FULL
Scene brief: A magician's stage before the show: red curtains, a magic box, props tables, a spotlight, a big top hat on a stand, mirrors, ropes, playing cards on a table. Palette: deep red, gold, black, purple.
Hidden objects (25): 1 magic wand, 2 white rabbit, 3 dove, 4 linking rings, 5 silk scarf, 6 bow tie, 7 magic cup, 8 magic coin, 9 trick bouquet, 10 red sponge ball, 11 genie lamp, 12 juggling ball, 13 egg, 14 balloon dog, 15 candle, 16 teacup, 17 alarm clock, 18 peacock feather, 19 magic cane, 20 silver star, 21 diamond ring, 22 white mouse, 23 brass bell, 24 umbrella, 25 carrot.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 magic wand, 2 white rabbit, 3 dove, 4 linking rings, 5 silk scarf, 6 bow tie, 7 magic cup, 8 magic coin, 9 trick bouquet, 10 red sponge ball, 11 genie lamp, 12 juggling ball, 13 egg, 14 balloon dog, 15 candle, 16 teacup, 17 alarm clock, 18 peacock feather, 19 magic cane, 20 silver star, 21 diamond ring, 22 white mouse, 23 brass bell, 24 umbrella, 25 carrot.
```

2. mesaj:

```
S40 EMPTY
Edit the S40 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 magic wand, 2 white rabbit, 3 dove, 4 linking rings, 5 silk scarf, 6 bow tie, 7 magic cup, 8 magic coin, 9 trick bouquet, 10 red sponge ball, 11 genie lamp, 12 juggling ball, 13 egg, 14 balloon dog, 15 candle, 16 teacup, 17 alarm clock, 18 peacock feather, 19 magic cane, 20 silver star, 21 diamond ring, 22 white mouse, 23 brass bell, 24 umbrella, 25 carrot. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S40 ICONS
An icon sheet, not a scene: the 25 hidden objects of S40 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 magic wand, 2 white rabbit, 3 dove, 4 linking rings, 5 silk scarf, 6 bow tie, 7 magic cup, 8 magic coin, 9 trick bouquet, 10 red sponge ball, 11 genie lamp, 12 juggling ball, 13 egg, 14 balloon dog, 15 candle, 16 teacup, 17 alarm clock, 18 peacock feather, 19 magic cane, 20 silver star, 21 diamond ring, 22 white mouse, 23 brass bell, 24 umbrella, 25 carrot. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S40 FULL B
Edit the S40 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S40 ICONS sheet. Every one goes to a NEW spot far from where it was in S40 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 magic wand, 2 white rabbit, 3 dove, 4 linking rings, 5 silk scarf, 6 bow tie, 7 magic cup, 8 magic coin, 9 trick bouquet, 10 red sponge ball, 11 genie lamp, 12 juggling ball, 13 egg, 14 balloon dog, 15 candle, 16 teacup, 17 alarm clock, 18 peacock feather, 19 magic cane, 20 silver star, 21 diamond ring, 22 white mouse, 23 brass bell, 24 umbrella, 25 carrot. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S41 · Tavan arası · klasör `sahne41`

1. mesaj:

```
S41 FULL
Scene brief: A cozy attic under the roof: sloped beams, a round window, old trunks and suitcases, a dress form, a rocking horse, boxes, lamps, cobwebs, piles of books and blankets. Palette: dusty rose, warm wood, faded blue, golden light.
Hidden objects (25): 1 baby doll, 2 teddy bear, 3 photo frame, 4 record, 5 hat box, 6 sewing machine, 7 ice skate, 8 tennis racket, 9 baseball glove, 10 toy soldier, 11 model airplane, 12 telescope, 13 globe, 14 trumpet, 15 tea kettle, 16 parasol, 17 wooden sled, 18 moth, 19 ornament ball, 20 tin drum, 21 vase, 22 binoculars, 23 letter bundle, 24 jump rope, 25 butterfly.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 baby doll, 2 teddy bear, 3 photo frame, 4 record, 5 hat box, 6 sewing machine, 7 ice skate, 8 tennis racket, 9 baseball glove, 10 toy soldier, 11 model airplane, 12 telescope, 13 globe, 14 trumpet, 15 tea kettle, 16 parasol, 17 wooden sled, 18 moth, 19 ornament ball, 20 tin drum, 21 vase, 22 binoculars, 23 letter bundle, 24 jump rope, 25 butterfly.
```

2. mesaj:

```
S41 EMPTY
Edit the S41 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 baby doll, 2 teddy bear, 3 photo frame, 4 record, 5 hat box, 6 sewing machine, 7 ice skate, 8 tennis racket, 9 baseball glove, 10 toy soldier, 11 model airplane, 12 telescope, 13 globe, 14 trumpet, 15 tea kettle, 16 parasol, 17 wooden sled, 18 moth, 19 ornament ball, 20 tin drum, 21 vase, 22 binoculars, 23 letter bundle, 24 jump rope, 25 butterfly. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S41 ICONS
An icon sheet, not a scene: the 25 hidden objects of S41 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 baby doll, 2 teddy bear, 3 photo frame, 4 record, 5 hat box, 6 sewing machine, 7 ice skate, 8 tennis racket, 9 baseball glove, 10 toy soldier, 11 model airplane, 12 telescope, 13 globe, 14 trumpet, 15 tea kettle, 16 parasol, 17 wooden sled, 18 moth, 19 ornament ball, 20 tin drum, 21 vase, 22 binoculars, 23 letter bundle, 24 jump rope, 25 butterfly. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S41 FULL B
Edit the S41 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S41 ICONS sheet. Every one goes to a NEW spot far from where it was in S41 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 baby doll, 2 teddy bear, 3 photo frame, 4 record, 5 hat box, 6 sewing machine, 7 ice skate, 8 tennis racket, 9 baseball glove, 10 toy soldier, 11 model airplane, 12 telescope, 13 globe, 14 trumpet, 15 tea kettle, 16 parasol, 17 wooden sled, 18 moth, 19 ornament ball, 20 tin drum, 21 vase, 22 binoculars, 23 letter bundle, 24 jump rope, 25 butterfly. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S42 · Çocuk odası · klasör `sahne42`

1. mesaj:

```
S42 FULL
Scene brief: A child's bedroom: a bed with a patterned quilt, shelves of toys and books, a toy chest, posters of made-up animals, a rug, a desk with crayons, a window with curtains. Palette: sky blue, sunshine yellow, cherry red, grass green.
Hidden objects (25): 1 star night light, 2 alarm clock, 3 toothbrush, 4 sock, 5 dinosaur slipper, 6 backpack, 7 goldfish, 8 rubber duck, 9 soccer ball, 10 toy rocket, 11 moon pillow, 12 pencil case, 13 flashlight, 14 unicorn plush, 15 hero action figure, 16 snow globe, 17 toy guitar, 18 sippy cup, 19 cookie, 20 hair clip, 21 balloon, 22 toy crown, 23 star wand, 24 puppy, 25 music box.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 star night light, 2 alarm clock, 3 toothbrush, 4 sock, 5 dinosaur slipper, 6 backpack, 7 goldfish, 8 rubber duck, 9 soccer ball, 10 toy rocket, 11 moon pillow, 12 pencil case, 13 flashlight, 14 unicorn plush, 15 hero action figure, 16 snow globe, 17 toy guitar, 18 sippy cup, 19 cookie, 20 hair clip, 21 balloon, 22 toy crown, 23 star wand, 24 puppy, 25 music box.
```

2. mesaj:

```
S42 EMPTY
Edit the S42 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 star night light, 2 alarm clock, 3 toothbrush, 4 sock, 5 dinosaur slipper, 6 backpack, 7 goldfish, 8 rubber duck, 9 soccer ball, 10 toy rocket, 11 moon pillow, 12 pencil case, 13 flashlight, 14 unicorn plush, 15 hero action figure, 16 snow globe, 17 toy guitar, 18 sippy cup, 19 cookie, 20 hair clip, 21 balloon, 22 toy crown, 23 star wand, 24 puppy, 25 music box. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S42 ICONS
An icon sheet, not a scene: the 25 hidden objects of S42 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 star night light, 2 alarm clock, 3 toothbrush, 4 sock, 5 dinosaur slipper, 6 backpack, 7 goldfish, 8 rubber duck, 9 soccer ball, 10 toy rocket, 11 moon pillow, 12 pencil case, 13 flashlight, 14 unicorn plush, 15 hero action figure, 16 snow globe, 17 toy guitar, 18 sippy cup, 19 cookie, 20 hair clip, 21 balloon, 22 toy crown, 23 star wand, 24 puppy, 25 music box. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S42 FULL B
Edit the S42 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S42 ICONS sheet. Every one goes to a NEW spot far from where it was in S42 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 star night light, 2 alarm clock, 3 toothbrush, 4 sock, 5 dinosaur slipper, 6 backpack, 7 goldfish, 8 rubber duck, 9 soccer ball, 10 toy rocket, 11 moon pillow, 12 pencil case, 13 flashlight, 14 unicorn plush, 15 hero action figure, 16 snow globe, 17 toy guitar, 18 sippy cup, 19 cookie, 20 hair clip, 21 balloon, 22 toy crown, 23 star wand, 24 puppy, 25 music box. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S43 · Garaj atölyesi · klasör `sahne43`

1. mesaj:

```
S43 FULL
Scene brief: A garage workshop: a car on a lift, workbenches, tool walls, tires, oil cans, a toolbox, shelves of parts, a bicycle, a radio, a big rolling door with sunlight. Palette: steel grey, red, yellow, oily black.
Hidden objects (25): 1 spark plug, 2 bicycle pump, 3 car key, 4 hubcap, 5 gas can, 6 headlamp, 7 traffic cone, 8 steering wheel, 9 checkered flag, 10 toy car, 11 car sponge, 12 work glove, 13 can of soda, 14 sleeping dog, 15 basketball, 16 fishing rod, 17 paint can, 18 garden hose, 19 garden gnome, 20 bike horn, 21 car battery, 22 welding mask, 23 spirit level, 24 bird nest, 25 ice cream cone.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 spark plug, 2 bicycle pump, 3 car key, 4 hubcap, 5 gas can, 6 headlamp, 7 traffic cone, 8 steering wheel, 9 checkered flag, 10 toy car, 11 car sponge, 12 work glove, 13 can of soda, 14 sleeping dog, 15 basketball, 16 fishing rod, 17 paint can, 18 garden hose, 19 garden gnome, 20 bike horn, 21 car battery, 22 welding mask, 23 spirit level, 24 bird nest, 25 ice cream cone.
```

2. mesaj:

```
S43 EMPTY
Edit the S43 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 spark plug, 2 bicycle pump, 3 car key, 4 hubcap, 5 gas can, 6 headlamp, 7 traffic cone, 8 steering wheel, 9 checkered flag, 10 toy car, 11 car sponge, 12 work glove, 13 can of soda, 14 sleeping dog, 15 basketball, 16 fishing rod, 17 paint can, 18 garden hose, 19 garden gnome, 20 bike horn, 21 car battery, 22 welding mask, 23 spirit level, 24 bird nest, 25 ice cream cone. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S43 ICONS
An icon sheet, not a scene: the 25 hidden objects of S43 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 spark plug, 2 bicycle pump, 3 car key, 4 hubcap, 5 gas can, 6 headlamp, 7 traffic cone, 8 steering wheel, 9 checkered flag, 10 toy car, 11 car sponge, 12 work glove, 13 can of soda, 14 sleeping dog, 15 basketball, 16 fishing rod, 17 paint can, 18 garden hose, 19 garden gnome, 20 bike horn, 21 car battery, 22 welding mask, 23 spirit level, 24 bird nest, 25 ice cream cone. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S43 FULL B
Edit the S43 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S43 ICONS sheet. Every one goes to a NEW spot far from where it was in S43 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 spark plug, 2 bicycle pump, 3 car key, 4 hubcap, 5 gas can, 6 headlamp, 7 traffic cone, 8 steering wheel, 9 checkered flag, 10 toy car, 11 car sponge, 12 work glove, 13 can of soda, 14 sleeping dog, 15 basketball, 16 fishing rod, 17 paint can, 18 garden hose, 19 garden gnome, 20 bike horn, 21 car battery, 22 welding mask, 23 spirit level, 24 bird nest, 25 ice cream cone. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S44 · Resim atölyesi · klasör `sahne44`

1. mesaj:

```
S44 FULL
Scene brief: A painter's studio: easels with canvases, paint tubes and brushes everywhere, a big window with daylight, a sofa with cushions, sculptures, jars of water, rolled papers, plants. Palette: bright paint colors on white, warm wood.
Hidden objects (25): 1 palette, 2 beret, 3 palette knife, 4 charcoal stick, 5 sketchbook, 6 wooden art doll, 7 apple, 8 blue bottle, 9 conch shell, 10 calico cat, 11 teacup, 12 apron, 13 set square, 14 colored pencil, 15 sponge, 16 ink pot, 17 empty frame, 18 cherries, 19 feather, 20 headphones, 21 paint rag, 22 sunflower, 23 canary, 24 candle, 25 yo-yo.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 palette, 2 beret, 3 palette knife, 4 charcoal stick, 5 sketchbook, 6 wooden art doll, 7 apple, 8 blue bottle, 9 conch shell, 10 calico cat, 11 teacup, 12 apron, 13 set square, 14 colored pencil, 15 sponge, 16 ink pot, 17 empty frame, 18 cherries, 19 feather, 20 headphones, 21 paint rag, 22 sunflower, 23 canary, 24 candle, 25 yo-yo.
```

2. mesaj:

```
S44 EMPTY
Edit the S44 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 palette, 2 beret, 3 palette knife, 4 charcoal stick, 5 sketchbook, 6 wooden art doll, 7 apple, 8 blue bottle, 9 conch shell, 10 calico cat, 11 teacup, 12 apron, 13 set square, 14 colored pencil, 15 sponge, 16 ink pot, 17 empty frame, 18 cherries, 19 feather, 20 headphones, 21 paint rag, 22 sunflower, 23 canary, 24 candle, 25 yo-yo. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S44 ICONS
An icon sheet, not a scene: the 25 hidden objects of S44 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 palette, 2 beret, 3 palette knife, 4 charcoal stick, 5 sketchbook, 6 wooden art doll, 7 apple, 8 blue bottle, 9 conch shell, 10 calico cat, 11 teacup, 12 apron, 13 set square, 14 colored pencil, 15 sponge, 16 ink pot, 17 empty frame, 18 cherries, 19 feather, 20 headphones, 21 paint rag, 22 sunflower, 23 canary, 24 candle, 25 yo-yo. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S44 FULL B
Edit the S44 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S44 ICONS sheet. Every one goes to a NEW spot far from where it was in S44 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 palette, 2 beret, 3 palette knife, 4 charcoal stick, 5 sketchbook, 6 wooden art doll, 7 apple, 8 blue bottle, 9 conch shell, 10 calico cat, 11 teacup, 12 apron, 13 set square, 14 colored pencil, 15 sponge, 16 ink pot, 17 empty frame, 18 cherries, 19 feather, 20 headphones, 21 paint rag, 22 sunflower, 23 canary, 24 candle, 25 yo-yo. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S45 · Müzik aletleri dükkânı · klasör `sahne45`

1. mesaj:

```
S45 FULL
Scene brief: A music instrument shop: guitars on the walls, a grand piano, drums, violins in cases, brass horns on shelves, sheet music stands, amplifiers, a counter. Palette: polished wood, brass gold, deep red, black.
Hidden objects (25): 1 tambourine, 2 maracas, 3 harmonica, 4 metronome, 5 tuning fork, 6 triangle, 7 recorder, 8 castanets, 9 xylophone, 10 cowbell, 11 vinyl record, 12 microphone, 13 guitar pick, 14 pan flute, 15 small harp, 16 kazoo, 17 hand bell, 18 accordion, 19 ocarina, 20 cassette tape, 21 violin bow, 22 rainstick, 23 parrot, 24 sunglasses, 25 trophy.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 tambourine, 2 maracas, 3 harmonica, 4 metronome, 5 tuning fork, 6 triangle, 7 recorder, 8 castanets, 9 xylophone, 10 cowbell, 11 vinyl record, 12 microphone, 13 guitar pick, 14 pan flute, 15 small harp, 16 kazoo, 17 hand bell, 18 accordion, 19 ocarina, 20 cassette tape, 21 violin bow, 22 rainstick, 23 parrot, 24 sunglasses, 25 trophy.
```

2. mesaj:

```
S45 EMPTY
Edit the S45 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 tambourine, 2 maracas, 3 harmonica, 4 metronome, 5 tuning fork, 6 triangle, 7 recorder, 8 castanets, 9 xylophone, 10 cowbell, 11 vinyl record, 12 microphone, 13 guitar pick, 14 pan flute, 15 small harp, 16 kazoo, 17 hand bell, 18 accordion, 19 ocarina, 20 cassette tape, 21 violin bow, 22 rainstick, 23 parrot, 24 sunglasses, 25 trophy. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S45 ICONS
An icon sheet, not a scene: the 25 hidden objects of S45 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 tambourine, 2 maracas, 3 harmonica, 4 metronome, 5 tuning fork, 6 triangle, 7 recorder, 8 castanets, 9 xylophone, 10 cowbell, 11 vinyl record, 12 microphone, 13 guitar pick, 14 pan flute, 15 small harp, 16 kazoo, 17 hand bell, 18 accordion, 19 ocarina, 20 cassette tape, 21 violin bow, 22 rainstick, 23 parrot, 24 sunglasses, 25 trophy. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S45 FULL B
Edit the S45 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S45 ICONS sheet. Every one goes to a NEW spot far from where it was in S45 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 tambourine, 2 maracas, 3 harmonica, 4 metronome, 5 tuning fork, 6 triangle, 7 recorder, 8 castanets, 9 xylophone, 10 cowbell, 11 vinyl record, 12 microphone, 13 guitar pick, 14 pan flute, 15 small harp, 16 kazoo, 17 hand bell, 18 accordion, 19 ocarina, 20 cassette tape, 21 violin bow, 22 rainstick, 23 parrot, 24 sunglasses, 25 trophy. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S46 · Yılbaşı oyuncak atölyesi · klasör `sahne46`

1. mesaj:

```
S46 FULL
Scene brief: Santa's toy workshop at Christmas: workbenches full of half-made toys, wrapped presents, a big decorated tree, a fireplace with stockings, sacks of gifts, candy canes, snowy windows. Palette: Christmas red, pine green, gold, snowy white.
Hidden objects (25): 1 elf hat, 2 jingle bell, 3 toy reindeer, 4 snowman, 5 gingerbread man, 6 nutcracker, 7 snowflake, 8 red mitten, 9 peppermint candy, 10 ribbon bow, 11 toy train, 12 toy drum, 13 spinning top, 14 spectacles, 15 mallet, 16 paint pot, 17 sleigh model, 18 penguin, 19 polar bear plush, 20 earmuffs, 21 holly sprig, 22 pinecone, 23 jack-in-the-box, 24 mouse, 25 flip-flop.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 elf hat, 2 jingle bell, 3 toy reindeer, 4 snowman, 5 gingerbread man, 6 nutcracker, 7 snowflake, 8 red mitten, 9 peppermint candy, 10 ribbon bow, 11 toy train, 12 toy drum, 13 spinning top, 14 spectacles, 15 mallet, 16 paint pot, 17 sleigh model, 18 penguin, 19 polar bear plush, 20 earmuffs, 21 holly sprig, 22 pinecone, 23 jack-in-the-box, 24 mouse, 25 flip-flop.
```

2. mesaj:

```
S46 EMPTY
Edit the S46 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 elf hat, 2 jingle bell, 3 toy reindeer, 4 snowman, 5 gingerbread man, 6 nutcracker, 7 snowflake, 8 red mitten, 9 peppermint candy, 10 ribbon bow, 11 toy train, 12 toy drum, 13 spinning top, 14 spectacles, 15 mallet, 16 paint pot, 17 sleigh model, 18 penguin, 19 polar bear plush, 20 earmuffs, 21 holly sprig, 22 pinecone, 23 jack-in-the-box, 24 mouse, 25 flip-flop. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S46 ICONS
An icon sheet, not a scene: the 25 hidden objects of S46 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 elf hat, 2 jingle bell, 3 toy reindeer, 4 snowman, 5 gingerbread man, 6 nutcracker, 7 snowflake, 8 red mitten, 9 peppermint candy, 10 ribbon bow, 11 toy train, 12 toy drum, 13 spinning top, 14 spectacles, 15 mallet, 16 paint pot, 17 sleigh model, 18 penguin, 19 polar bear plush, 20 earmuffs, 21 holly sprig, 22 pinecone, 23 jack-in-the-box, 24 mouse, 25 flip-flop. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S46 FULL B
Edit the S46 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S46 ICONS sheet. Every one goes to a NEW spot far from where it was in S46 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 elf hat, 2 jingle bell, 3 toy reindeer, 4 snowman, 5 gingerbread man, 6 nutcracker, 7 snowflake, 8 red mitten, 9 peppermint candy, 10 ribbon bow, 11 toy train, 12 toy drum, 13 spinning top, 14 spectacles, 15 mallet, 16 paint pot, 17 sleigh model, 18 penguin, 19 polar bear plush, 20 earmuffs, 21 holly sprig, 22 pinecone, 23 jack-in-the-box, 24 mouse, 25 flip-flop. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S47 · Cadılar bayramı balkabağı tarlası · klasör `sahne47`

1. mesaj:

```
S47 FULL
Scene brief: A Halloween pumpkin patch at dusk: rows of pumpkins, a scarecrow, a wooden fence, a crooked tree, hay bales, lanterns, a cart, a purple sky with a big moon. Palette: pumpkin orange, purple, black, glowing yellow.
Hidden objects (25): 1 witch hat, 2 broom, 3 bat, 4 black cat, 5 candy corn, 6 ghost, 7 spider, 8 trick-or-treat bag, 9 monster mask, 10 owl, 11 crow, 12 red apple, 13 lollipop, 14 small cauldron, 15 corn cob, 16 toad, 17 potion bottle, 18 candle, 19 hedgehog, 20 dog bone, 21 eyeball candy, 22 garden shovel, 23 rubber boot, 24 watering can, 25 kite.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 witch hat, 2 broom, 3 bat, 4 black cat, 5 candy corn, 6 ghost, 7 spider, 8 trick-or-treat bag, 9 monster mask, 10 owl, 11 crow, 12 red apple, 13 lollipop, 14 small cauldron, 15 corn cob, 16 toad, 17 potion bottle, 18 candle, 19 hedgehog, 20 dog bone, 21 eyeball candy, 22 garden shovel, 23 rubber boot, 24 watering can, 25 kite.
```

2. mesaj:

```
S47 EMPTY
Edit the S47 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 witch hat, 2 broom, 3 bat, 4 black cat, 5 candy corn, 6 ghost, 7 spider, 8 trick-or-treat bag, 9 monster mask, 10 owl, 11 crow, 12 red apple, 13 lollipop, 14 small cauldron, 15 corn cob, 16 toad, 17 potion bottle, 18 candle, 19 hedgehog, 20 dog bone, 21 eyeball candy, 22 garden shovel, 23 rubber boot, 24 watering can, 25 kite. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S47 ICONS
An icon sheet, not a scene: the 25 hidden objects of S47 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 witch hat, 2 broom, 3 bat, 4 black cat, 5 candy corn, 6 ghost, 7 spider, 8 trick-or-treat bag, 9 monster mask, 10 owl, 11 crow, 12 red apple, 13 lollipop, 14 small cauldron, 15 corn cob, 16 toad, 17 potion bottle, 18 candle, 19 hedgehog, 20 dog bone, 21 eyeball candy, 22 garden shovel, 23 rubber boot, 24 watering can, 25 kite. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S47 FULL B
Edit the S47 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S47 ICONS sheet. Every one goes to a NEW spot far from where it was in S47 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 witch hat, 2 broom, 3 bat, 4 black cat, 5 candy corn, 6 ghost, 7 spider, 8 trick-or-treat bag, 9 monster mask, 10 owl, 11 crow, 12 red apple, 13 lollipop, 14 small cauldron, 15 corn cob, 16 toad, 17 potion bottle, 18 candle, 19 hedgehog, 20 dog bone, 21 eyeball candy, 22 garden shovel, 23 rubber boot, 24 watering can, 25 kite. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S48 · Doğum günü partisi · klasör `sahne48`

1. mesaj:

```
S48 FULL
Scene brief: A birthday party in a garden: a table with a big cake, presents, balloons, streamers, party hats, a bouncy castle, lanterns, cupcakes, lemonade jugs. Palette: party pink, sky blue, sunny yellow, lime green.
Hidden objects (25): 1 party horn, 2 birthday candle, 3 confetti popper, 4 star pinata, 5 ice cream cone, 6 lollipop, 7 juice box, 8 paper cup, 9 birthday crown, 10 heart glasses, 11 water pistol, 12 frisbee, 13 jump rope, 14 bubble wand, 15 pinwheel, 16 puppy, 17 plush bunny, 18 camera, 19 medal, 20 watermelon slice, 21 strawberry, 22 whistle, 23 donut, 24 bee, 25 garden gnome.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 party horn, 2 birthday candle, 3 confetti popper, 4 star pinata, 5 ice cream cone, 6 lollipop, 7 juice box, 8 paper cup, 9 birthday crown, 10 heart glasses, 11 water pistol, 12 frisbee, 13 jump rope, 14 bubble wand, 15 pinwheel, 16 puppy, 17 plush bunny, 18 camera, 19 medal, 20 watermelon slice, 21 strawberry, 22 whistle, 23 donut, 24 bee, 25 garden gnome.
```

2. mesaj:

```
S48 EMPTY
Edit the S48 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 party horn, 2 birthday candle, 3 confetti popper, 4 star pinata, 5 ice cream cone, 6 lollipop, 7 juice box, 8 paper cup, 9 birthday crown, 10 heart glasses, 11 water pistol, 12 frisbee, 13 jump rope, 14 bubble wand, 15 pinwheel, 16 puppy, 17 plush bunny, 18 camera, 19 medal, 20 watermelon slice, 21 strawberry, 22 whistle, 23 donut, 24 bee, 25 garden gnome. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S48 ICONS
An icon sheet, not a scene: the 25 hidden objects of S48 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 party horn, 2 birthday candle, 3 confetti popper, 4 star pinata, 5 ice cream cone, 6 lollipop, 7 juice box, 8 paper cup, 9 birthday crown, 10 heart glasses, 11 water pistol, 12 frisbee, 13 jump rope, 14 bubble wand, 15 pinwheel, 16 puppy, 17 plush bunny, 18 camera, 19 medal, 20 watermelon slice, 21 strawberry, 22 whistle, 23 donut, 24 bee, 25 garden gnome. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S48 FULL B
Edit the S48 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S48 ICONS sheet. Every one goes to a NEW spot far from where it was in S48 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 party horn, 2 birthday candle, 3 confetti popper, 4 star pinata, 5 ice cream cone, 6 lollipop, 7 juice box, 8 paper cup, 9 birthday crown, 10 heart glasses, 11 water pistol, 12 frisbee, 13 jump rope, 14 bubble wand, 15 pinwheel, 16 puppy, 17 plush bunny, 18 camera, 19 medal, 20 watermelon slice, 21 strawberry, 22 whistle, 23 donut, 24 bee, 25 garden gnome. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S49 · Tropik ada · klasör `sahne49`

1. mesaj:

```
S49 FULL
Scene brief: A tropical island beach: palm trees, white sand, a wooden hut, a hammock, a little boat, rocks, turquoise lagoon, flowers, a campfire, crates from a shipwreck. Palette: turquoise, sand white, palm green, hibiscus red.
Hidden objects (25): 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message in a bottle, 8 snorkel mask, 9 treasure map, 10 straw hat, 11 ukulele, 12 anchor, 13 spyglass, 14 sandal, 15 banana, 16 sea turtle, 17 beach ball, 18 monkey, 19 mango, 20 sand bucket, 21 gecko, 22 flower necklace, 23 sun lotion, 24 pearl in a clam, 25 flamingo.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message in a bottle, 8 snorkel mask, 9 treasure map, 10 straw hat, 11 ukulele, 12 anchor, 13 spyglass, 14 sandal, 15 banana, 16 sea turtle, 17 beach ball, 18 monkey, 19 mango, 20 sand bucket, 21 gecko, 22 flower necklace, 23 sun lotion, 24 pearl in a clam, 25 flamingo.
```

2. mesaj:

```
S49 EMPTY
Edit the S49 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message in a bottle, 8 snorkel mask, 9 treasure map, 10 straw hat, 11 ukulele, 12 anchor, 13 spyglass, 14 sandal, 15 banana, 16 sea turtle, 17 beach ball, 18 monkey, 19 mango, 20 sand bucket, 21 gecko, 22 flower necklace, 23 sun lotion, 24 pearl in a clam, 25 flamingo. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S49 ICONS
An icon sheet, not a scene: the 25 hidden objects of S49 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message in a bottle, 8 snorkel mask, 9 treasure map, 10 straw hat, 11 ukulele, 12 anchor, 13 spyglass, 14 sandal, 15 banana, 16 sea turtle, 17 beach ball, 18 monkey, 19 mango, 20 sand bucket, 21 gecko, 22 flower necklace, 23 sun lotion, 24 pearl in a clam, 25 flamingo. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S49 FULL B
Edit the S49 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S49 ICONS sheet. Every one goes to a NEW spot far from where it was in S49 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message in a bottle, 8 snorkel mask, 9 treasure map, 10 straw hat, 11 ukulele, 12 anchor, 13 spyglass, 14 sandal, 15 banana, 16 sea turtle, 17 beach ball, 18 monkey, 19 mango, 20 sand bucket, 21 gecko, 22 flower necklace, 23 sun lotion, 24 pearl in a clam, 25 flamingo. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

### S50 · Kapadokya balon sabahı · klasör `sahne50`

1. mesaj:

```
S50 FULL
Scene brief: A sunrise over a valley of fairy chimney rocks with many hot air balloons in the sky, cave houses with little windows, a terrace with cushions and carpets, pottery, lanterns. Palette: sunrise pink and orange, sky blue, warm stone beige.
Hidden objects (25): 1 tulip-shaped tea glass, 2 evil eye bead, 3 simit, 4 copper coffee pot, 5 camera, 6 binoculars, 7 cap, 8 map, 9 shawl, 10 grape cluster, 11 apricot, 12 horse figurine, 13 pigeon, 14 sleeping cat, 15 copper tray, 16 teaspoon, 17 pomegranate, 18 flatbread, 19 sunglasses, 20 notebook, 21 hiking boot, 22 water bottle, 23 rooster, 24 tulip, 25 backpack.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 tulip-shaped tea glass, 2 evil eye bead, 3 simit, 4 copper coffee pot, 5 camera, 6 binoculars, 7 cap, 8 map, 9 shawl, 10 grape cluster, 11 apricot, 12 horse figurine, 13 pigeon, 14 sleeping cat, 15 copper tray, 16 teaspoon, 17 pomegranate, 18 flatbread, 19 sunglasses, 20 notebook, 21 hiking boot, 22 water bottle, 23 rooster, 24 tulip, 25 backpack.
```

2. mesaj:

```
S50 EMPTY
Edit the S50 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 tulip-shaped tea glass, 2 evil eye bead, 3 simit, 4 copper coffee pot, 5 camera, 6 binoculars, 7 cap, 8 map, 9 shawl, 10 grape cluster, 11 apricot, 12 horse figurine, 13 pigeon, 14 sleeping cat, 15 copper tray, 16 teaspoon, 17 pomegranate, 18 flatbread, 19 sunglasses, 20 notebook, 21 hiking boot, 22 water bottle, 23 rooster, 24 tulip, 25 backpack. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S50 ICONS
An icon sheet, not a scene: the 25 hidden objects of S50 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 tulip-shaped tea glass, 2 evil eye bead, 3 simit, 4 copper coffee pot, 5 camera, 6 binoculars, 7 cap, 8 map, 9 shawl, 10 grape cluster, 11 apricot, 12 horse figurine, 13 pigeon, 14 sleeping cat, 15 copper tray, 16 teaspoon, 17 pomegranate, 18 flatbread, 19 sunglasses, 20 notebook, 21 hiking boot, 22 water bottle, 23 rooster, 24 tulip, 25 backpack. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S50 FULL B
Edit the S50 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S50 ICONS sheet. Every one goes to a NEW spot far from where it was in S50 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 tulip-shaped tea glass, 2 evil eye bead, 3 simit, 4 copper coffee pot, 5 camera, 6 binoculars, 7 cap, 8 map, 9 shawl, 10 grape cluster, 11 apricot, 12 horse figurine, 13 pigeon, 14 sleeping cat, 15 copper tray, 16 teaspoon, 17 pomegranate, 18 flatbread, 19 sunglasses, 20 notebook, 21 hiking boot, 22 water bottle, 23 rooster, 24 tulip, 25 backpack. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image. Add nothing else: no extra bottle, nut, fruit or tool of the same kind as a hidden object. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
```

Bir sahnenin dört görseli hazır olunca bana yazabilirsiniz.
