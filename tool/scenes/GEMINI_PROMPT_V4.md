# Gemini: 50 sahne, 200 bölüm (V4.2)

Bu prompt öncekilerin yerine geçer.

**Plan:** 50 sahne çizilir, her sahne 4 bölümde kullanılır. Her sahneye 25
nesne saklanır. Her bölüm bunlardan farklı bir seçimi arar (15, 18, 21 ve 25
nesne). Bir bölümde aranmayan nesneler, o bölümde sıradan eşya gibi durur.

Oyuncunun gördüğü sahne, Gemini'nin dolu resminin kendisidir. Nesneleri
Gemini saklar, ışığını ve gölgesini de o verir. Bulunan nesnenin yerini boş
resim doldurur. Tepside ise ikon sayfasındaki temiz, bütün çizim görünür.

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
  object, not even small, far away or on a poster.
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
where it was, never draw one twice. Everything else unchanged.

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

Bütün sahneler bu sürümle (V4.2) S01'den yeniden çiziliyor. Bir sahnenin dört görselini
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
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S01 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S01 ICONS sheet. Every one goes to a NEW spot far from where it was in S01 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 alarm clock, 2 harmonica, 3 toy race car, 4 paper airplane, 5 single red sneaker, 6 yo-yo, 7 magnifying glass, 8 closed umbrella, 9 paper crown, 10 rubber duck, 11 trumpet, 12 compass, 13 feather, 14 roller skate, 15 teddy bear, 16 kite, 17 baseball cap, 18 pocket watch, 19 light bulb, 20 padlock, 21 spinning top, 22 snail, 23 butterfly, 24 pair of dice, 25 golden key. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S02 · Manav · klasör `sahne02`

1. mesaj:

```
S02 FULL
Scene brief: A busy greengrocer's stall on a sunny street: wooden crates and baskets overflowing with fruit and vegetables, a striped awning, hanging scales, blank chalk boards, sacks of potatoes. Palette: tomato red, leaf green, orange, sunny yellow.
Hidden objects (25): 1 frog, 2 red rain boot, 3 bicycle bell, 4 straw hat, 5 ladybug, 6 wooden spoon, 7 copper kettle, 8 garden glove, 9 pinwheel, 10 birdhouse, 11 old radio, 12 accordion, 13 scissors, 14 hourglass, 15 bee, 16 lantern, 17 paintbrush, 18 sunglasses, 19 garden trowel, 20 cat figurine, 21 hammer, 22 teacup, 23 ball of yarn, 24 snail, 25 whistle.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S02 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S02 ICONS sheet. Every one goes to a NEW spot far from where it was in S02 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 frog, 2 red rain boot, 3 bicycle bell, 4 straw hat, 5 ladybug, 6 wooden spoon, 7 copper kettle, 8 garden glove, 9 pinwheel, 10 birdhouse, 11 old radio, 12 accordion, 13 scissors, 14 hourglass, 15 bee, 16 lantern, 17 paintbrush, 18 sunglasses, 19 garden trowel, 20 cat figurine, 21 hammer, 22 teacup, 23 ball of yarn, 24 snail, 25 whistle. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S03 · Plaj dükkânı ve kafe · klasör `sahne03`

1. mesaj:

```
S03 FULL
Scene brief: A crowded beach shop and cafe at noon: bamboo shelves with drinks, folded towels, baskets and straw goods, surfboards and swim rings, flower garlands, tropical plants, a striped awning, a little turquoise sea through the doorway. Palette: turquoise, coral pink, sunny yellow, lime green.
Hidden objects (25): 1 snorkel mask, 2 pineapple, 3 beach ball, 4 heart-shaped sunglasses, 5 sand bucket, 6 toy spade, 7 conch shell, 8 ukulele, 9 straw hat, 10 instant camera, 11 ice cream cone, 12 single flip-flop, 13 fish-shaped kite, 14 bottle with a message, 15 paper fan, 16 whistle, 17 sunscreen tube, 18 starfish, 19 binoculars, 20 blank postcard, 21 wooden toy turtle, 22 crab, 23 seagull figurine, 24 small anchor, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S03 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S03 ICONS sheet. Every one goes to a NEW spot far from where it was in S03 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 snorkel mask, 2 pineapple, 3 beach ball, 4 heart-shaped sunglasses, 5 sand bucket, 6 toy spade, 7 conch shell, 8 ukulele, 9 straw hat, 10 instant camera, 11 ice cream cone, 12 single flip-flop, 13 fish-shaped kite, 14 bottle with a message, 15 paper fan, 16 whistle, 17 sunscreen tube, 18 starfish, 19 binoculars, 20 blank postcard, 21 wooden toy turtle, 22 crab, 23 seagull figurine, 24 small anchor, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S04 · Sinema lobisi (uydurma afişler) · klasör `sahne04`

1. mesaj:

```
S04 FULL
Scene brief: A grand old cinema lobby: red velvet ropes, a ticket booth, a popcorn counter, chandeliers, patterned carpet, framed posters of made-up films showing only landscapes and invented characters, potted palms, benches. Palette: deep red, gold, black, warm amber light.
Hidden objects (25): 1 clapperboard, 2 film reel, 3 top hat, 4 bow tie, 5 golden star trophy, 6 megaphone, 7 microphone, 8 opera glasses, 9 red rose, 10 umbrella, 11 pocket watch, 12 magic wand, 13 yo-yo, 14 toy robot, 15 toy dinosaur, 16 lipstick, 17 small handbag, 18 golden key, 19 teddy bear, 20 camera, 21 harmonica, 22 feather fan, 23 crown, 24 theater mask, 25 3D glasses.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S04 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S04 ICONS sheet. Every one goes to a NEW spot far from where it was in S04 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 clapperboard, 2 film reel, 3 top hat, 4 bow tie, 5 golden star trophy, 6 megaphone, 7 microphone, 8 opera glasses, 9 red rose, 10 umbrella, 11 pocket watch, 12 magic wand, 13 yo-yo, 14 toy robot, 15 toy dinosaur, 16 lipstick, 17 small handbag, 18 golden key, 19 teddy bear, 20 camera, 21 harmonica, 22 feather fan, 23 crown, 24 theater mask, 25 3D glasses. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S05 · Çizgi film stüdyosu (uydurma karakterler) · klasör `sahne05`

1. mesaj:

```
S05 FULL
Scene brief: A bright animation studio for made-up cartoons: drawing desks with lamps, pinned sketches and storyboards of invented cartoon animals, shelves of paint pots, pencils and brushes in cups, a big window. Palette: sky blue, orange, lime green, white.
Hidden objects (25): 1 coffee mug, 2 rubber duck, 3 headphones, 4 alarm clock, 5 cactus in a pot, 6 single sneaker, 7 paper crane, 8 banana, 9 donut, 10 magnifying glass, 11 golden trophy, 12 camera, 13 yo-yo, 14 bow tie, 15 slice of pizza, 16 pair of glasses, 17 toy rocket, 18 snow globe, 19 tape measure, 20 baseball, 21 kite, 22 skateboard, 23 light bulb, 24 striped sock, 25 golden key.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S05 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S05 ICONS sheet. Every one goes to a NEW spot far from where it was in S05 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 coffee mug, 2 rubber duck, 3 headphones, 4 alarm clock, 5 cactus in a pot, 6 single sneaker, 7 paper crane, 8 banana, 9 donut, 10 magnifying glass, 11 golden trophy, 12 camera, 13 yo-yo, 14 bow tie, 15 slice of pizza, 16 pair of glasses, 17 toy rocket, 18 snow globe, 19 tape measure, 20 baseball, 21 kite, 22 skateboard, 23 light bulb, 24 striped sock, 25 golden key. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S06 · Orman ağaç evi · klasör `sahne06`

1. mesaj:

```
S06 FULL
Scene brief: A big treehouse high in a sunny forest: wooden platforms, rope ladders and bridges, plank walls with windows, hammocks, crates and barrels, leafy branches all around. Palette: leaf green, warm wood brown, sky blue, sunny yellow.
Hidden objects (25): 1 compass, 2 binoculars, 3 slingshot, 4 harmonica, 5 flashlight, 6 toy airplane, 7 teacup, 8 alarm clock, 9 paper boat, 10 yo-yo, 11 golden key, 12 rubber duck, 13 pair of glasses, 14 magnifying glass, 15 trumpet, 16 baseball, 17 single sneaker, 18 paintbrush, 19 closed umbrella, 20 kite, 21 frog, 22 wooden owl figurine, 23 teddy bear, 24 pocket watch, 25 crown.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S06 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S06 ICONS sheet. Every one goes to a NEW spot far from where it was in S06 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 compass, 2 binoculars, 3 slingshot, 4 harmonica, 5 flashlight, 6 toy airplane, 7 teacup, 8 alarm clock, 9 paper boat, 10 yo-yo, 11 golden key, 12 rubber duck, 13 pair of glasses, 14 magnifying glass, 15 trumpet, 16 baseball, 17 single sneaker, 18 paintbrush, 19 closed umbrella, 20 kite, 21 frog, 22 wooden owl figurine, 23 teddy bear, 24 pocket watch, 25 crown. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S07 · Şekerci dükkânı · klasör `sahne07`

1. mesaj:

```
S07 FULL
Scene brief: A colorful sweet shop: glass counters, shelves of jars and gift boxes, cakes on stands, pink and mint striped walls, ribbons and bunting. Palette: candy pink, mint green, lemon yellow, sky blue.
Hidden objects (25): 1 teapot, 2 golden spoon, 3 toy carousel horse, 4 music box, 5 red balloon, 6 silver bell, 7 blue bow, 8 paper crown, 9 wind-up toy mouse, 10 pocket watch, 11 magnifying glass, 12 key with a heart, 13 spinning top, 14 umbrella, 15 rubber duck, 16 toy train, 17 yo-yo, 18 ballet shoe, 19 snow globe, 20 alarm clock, 21 teddy bear, 22 butterfly, 23 kite, 24 harmonica, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S07 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S07 ICONS sheet. Every one goes to a NEW spot far from where it was in S07 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 teapot, 2 golden spoon, 3 toy carousel horse, 4 music box, 5 red balloon, 6 silver bell, 7 blue bow, 8 paper crown, 9 wind-up toy mouse, 10 pocket watch, 11 magnifying glass, 12 key with a heart, 13 spinning top, 14 umbrella, 15 rubber duck, 16 toy train, 17 yo-yo, 18 ballet shoe, 19 snow globe, 20 alarm clock, 21 teddy bear, 22 butterfly, 23 kite, 24 harmonica, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S08 · Batık gemi, su altı · klasör `sahne08`

1. mesaj:

```
S08 FULL
Scene brief: The cabin of a sunken ship under the sea: bright coral in pink, purple and orange, sea plants, barnacled wooden beams, open chests of gold, sunbeams through the water, bubbles. Palette: deep teal and turquoise with glowing coral colors.
Hidden objects (25): 1 compass, 2 old key, 3 pearl in a clam, 4 pirate hat, 5 ship's bell, 6 bag of gold coins, 7 bottle with a message, 8 trident, 9 spyglass, 10 anchor, 11 crown, 12 golden goblet, 13 oil lantern, 14 pocket watch, 15 ring with a blue gem, 16 seahorse, 17 teacup, 18 dagger, 19 diving helmet, 20 rolled map, 21 sand dollar, 22 rubber duck, 23 boot, 24 hourglass, 25 starfish.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S08 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S08 ICONS sheet. Every one goes to a NEW spot far from where it was in S08 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 compass, 2 old key, 3 pearl in a clam, 4 pirate hat, 5 ship's bell, 6 bag of gold coins, 7 bottle with a message, 8 trident, 9 spyglass, 10 anchor, 11 crown, 12 golden goblet, 13 oil lantern, 14 pocket watch, 15 ring with a blue gem, 16 seahorse, 17 teacup, 18 dagger, 19 diving helmet, 20 rolled map, 21 sand dollar, 22 rubber duck, 23 boot, 24 hourglass, 25 starfish. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S09 · Karlı dağ evi · klasör `sahne09`

1. mesaj:

```
S09 FULL
Scene brief: A cozy log cabin in the snowy mountains: a stone fireplace with a fire, knitted blankets, armchairs, wooden shelves with books, skis on the wall, a big window with snowy pines. Palette: warm orange firelight, wood brown, snowy white, deep red.
Hidden objects (25): 1 mitten, 2 snow globe, 3 pinecone, 4 striped scarf, 5 ice skate, 6 wooden sled, 7 teapot, 8 cinnamon sticks, 9 oil lantern, 10 toy fox, 11 woolly hat, 12 copper kettle, 13 compass, 14 feather, 15 brass bell, 16 reading glasses, 17 acorn, 18 reindeer figurine, 19 mug of hot chocolate, 20 wooden spoon, 21 orange, 22 snowman figurine, 23 harmonica, 24 golden key, 25 alarm clock.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S09 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S09 ICONS sheet. Every one goes to a NEW spot far from where it was in S09 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 mitten, 2 snow globe, 3 pinecone, 4 striped scarf, 5 ice skate, 6 wooden sled, 7 teapot, 8 cinnamon sticks, 9 oil lantern, 10 toy fox, 11 woolly hat, 12 copper kettle, 13 compass, 14 feather, 15 brass bell, 16 reading glasses, 17 acorn, 18 reindeer figurine, 19 mug of hot chocolate, 20 wooden spoon, 21 orange, 22 snowman figurine, 23 harmonica, 24 golden key, 25 alarm clock. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S10 · Gün batımında çarşı · klasör `sahne10`

1. mesaj:

```
S10 FULL
Scene brief: A busy market street at sunset: colorful awnings, stalls of carpets, lamps, pottery, spices in sacks, hanging lanterns, stone arches, warm golden light. Palette: saffron orange, ruby red, turquoise, gold.
Hidden objects (25): 1 tea glass, 2 pomegranate, 3 camel figurine, 4 tambourine, 5 silver bracelet, 6 perfume bottle, 7 brass scoop, 8 lemon, 9 sprig of mint, 10 small purse, 11 compass, 12 magnifying glass, 13 abacus, 14 pocket watch, 15 curved dagger, 16 crown, 17 pearl necklace, 18 hand mirror, 19 wooden flute, 20 pair of dice, 21 toy ship, 22 red fez hat, 23 evil eye bead, 24 peacock feather, 25 candle.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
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
Edit the S10 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S10 ICONS sheet. Every one goes to a NEW spot far from where it was in S10 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 tea glass, 2 pomegranate, 3 camel figurine, 4 tambourine, 5 silver bracelet, 6 perfume bottle, 7 brass scoop, 8 lemon, 9 sprig of mint, 10 small purse, 11 compass, 12 magnifying glass, 13 abacus, 14 pocket watch, 15 curved dagger, 16 crown, 17 pearl necklace, 18 hand mirror, 19 wooden flute, 20 pair of dice, 21 toy ship, 22 red fez hat, 23 evil eye bead, 24 peacock feather, 25 candle. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S11 · Büyükannenin mutfağı · klasör `sahne11`

1. mesaj:

```
S11 FULL
Scene brief: Grandmother's cozy country kitchen: a big stove with pots and pans, shelves of jars and plates, hanging herbs and garlic, a wooden table with bread and a pie, checkered curtains, a dresser. Palette: butter yellow, tomato red, sage green, warm wood.
Hidden objects (25): 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 slipper, 5 reading glasses, 6 rubber duck, 7 old radio, 8 toy soldier, 9 harmonica, 10 alarm clock, 11 photo frame, 12 butterfly, 13 golden key, 14 thimble, 15 pocket watch, 16 pair of dice, 17 toy mouse, 18 umbrella, 19 small bird, 20 crown, 21 paper boat, 22 toy train, 23 snail, 24 rag doll, 25 bell.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 slipper, 5 reading glasses, 6 rubber duck, 7 old radio, 8 toy soldier, 9 harmonica, 10 alarm clock, 11 photo frame, 12 butterfly, 13 golden key, 14 thimble, 15 pocket watch, 16 pair of dice, 17 toy mouse, 18 umbrella, 19 small bird, 20 crown, 21 paper boat, 22 toy train, 23 snail, 24 rag doll, 25 bell.
```

2. mesaj:

```
S11 EMPTY
Edit the S11 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 slipper, 5 reading glasses, 6 rubber duck, 7 old radio, 8 toy soldier, 9 harmonica, 10 alarm clock, 11 photo frame, 12 butterfly, 13 golden key, 14 thimble, 15 pocket watch, 16 pair of dice, 17 toy mouse, 18 umbrella, 19 small bird, 20 crown, 21 paper boat, 22 toy train, 23 snail, 24 rag doll, 25 bell. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S11 ICONS
An icon sheet, not a scene: the 25 hidden objects of S11 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 slipper, 5 reading glasses, 6 rubber duck, 7 old radio, 8 toy soldier, 9 harmonica, 10 alarm clock, 11 photo frame, 12 butterfly, 13 golden key, 14 thimble, 15 pocket watch, 16 pair of dice, 17 toy mouse, 18 umbrella, 19 small bird, 20 crown, 21 paper boat, 22 toy train, 23 snail, 24 rag doll, 25 bell. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S11 FULL B
Edit the S11 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S11 ICONS sheet. Every one goes to a NEW spot far from where it was in S11 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 ball of yarn, 2 knitting needles, 3 sleeping cat, 4 slipper, 5 reading glasses, 6 rubber duck, 7 old radio, 8 toy soldier, 9 harmonica, 10 alarm clock, 11 photo frame, 12 butterfly, 13 golden key, 14 thimble, 15 pocket watch, 16 pair of dice, 17 toy mouse, 18 umbrella, 19 small bird, 20 crown, 21 paper boat, 22 toy train, 23 snail, 24 rag doll, 25 bell. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S12 · Eski kütüphane · klasör `sahne12`

1. mesaj:

```
S12 FULL
Scene brief: An old wooden library: tall bookcases full of books, rolling ladders, reading tables with green lamps, armchairs, a fireplace, piles of books on the floor, a spiral staircase. Palette: walnut brown, emerald green, burgundy, warm lamp light.
Hidden objects (25): 1 owl figurine, 2 teacup, 3 candle, 4 sleeping cat, 5 umbrella, 6 apple, 7 pocket watch, 8 feather quill, 9 magnifying glass, 10 violin, 11 butterfly, 12 chess knight, 13 telescope, 14 bird cage, 15 hourglass, 16 teapot, 17 paper airplane, 18 golden key, 19 crown, 20 snail, 21 scarf, 22 ballet shoe, 23 bell, 24 toy mouse, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 owl figurine, 2 teacup, 3 candle, 4 sleeping cat, 5 umbrella, 6 apple, 7 pocket watch, 8 feather quill, 9 magnifying glass, 10 violin, 11 butterfly, 12 chess knight, 13 telescope, 14 bird cage, 15 hourglass, 16 teapot, 17 paper airplane, 18 golden key, 19 crown, 20 snail, 21 scarf, 22 ballet shoe, 23 bell, 24 toy mouse, 25 compass.
```

2. mesaj:

```
S12 EMPTY
Edit the S12 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 owl figurine, 2 teacup, 3 candle, 4 sleeping cat, 5 umbrella, 6 apple, 7 pocket watch, 8 feather quill, 9 magnifying glass, 10 violin, 11 butterfly, 12 chess knight, 13 telescope, 14 bird cage, 15 hourglass, 16 teapot, 17 paper airplane, 18 golden key, 19 crown, 20 snail, 21 scarf, 22 ballet shoe, 23 bell, 24 toy mouse, 25 compass. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S12 ICONS
An icon sheet, not a scene: the 25 hidden objects of S12 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 owl figurine, 2 teacup, 3 candle, 4 sleeping cat, 5 umbrella, 6 apple, 7 pocket watch, 8 feather quill, 9 magnifying glass, 10 violin, 11 butterfly, 12 chess knight, 13 telescope, 14 bird cage, 15 hourglass, 16 teapot, 17 paper airplane, 18 golden key, 19 crown, 20 snail, 21 scarf, 22 ballet shoe, 23 bell, 24 toy mouse, 25 compass. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S12 FULL B
Edit the S12 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S12 ICONS sheet. Every one goes to a NEW spot far from where it was in S12 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 owl figurine, 2 teacup, 3 candle, 4 sleeping cat, 5 umbrella, 6 apple, 7 pocket watch, 8 feather quill, 9 magnifying glass, 10 violin, 11 butterfly, 12 chess knight, 13 telescope, 14 bird cage, 15 hourglass, 16 teapot, 17 paper airplane, 18 golden key, 19 crown, 20 snail, 21 scarf, 22 ballet shoe, 23 bell, 24 toy mouse, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S13 · Büyücü kulesi · klasör `sahne13`

1. mesaj:

```
S13 FULL
Scene brief: A wizard's tower room: shelves of potion bottles, glowing crystals, piles of old books, candles, a bubbling cauldron, star charts, a round window with the night sky, a curved staircase. Palette: deep purple, midnight blue, glowing green, candle gold.
Hidden objects (25): 1 owl, 2 magic wand, 3 wizard hat, 4 frog, 5 broom, 6 golden key, 7 hourglass, 8 telescope, 9 dragon egg, 10 crown, 11 gold ring, 12 black cat, 13 red mushroom, 14 bat, 15 compass, 16 moon pendant, 17 small harp, 18 hand mirror, 19 spider, 20 snail, 21 teacup, 22 apple, 23 pair of dice, 24 pocket watch, 25 goblet.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 owl, 2 magic wand, 3 wizard hat, 4 frog, 5 broom, 6 golden key, 7 hourglass, 8 telescope, 9 dragon egg, 10 crown, 11 gold ring, 12 black cat, 13 red mushroom, 14 bat, 15 compass, 16 moon pendant, 17 small harp, 18 hand mirror, 19 spider, 20 snail, 21 teacup, 22 apple, 23 pair of dice, 24 pocket watch, 25 goblet.
```

2. mesaj:

```
S13 EMPTY
Edit the S13 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 owl, 2 magic wand, 3 wizard hat, 4 frog, 5 broom, 6 golden key, 7 hourglass, 8 telescope, 9 dragon egg, 10 crown, 11 gold ring, 12 black cat, 13 red mushroom, 14 bat, 15 compass, 16 moon pendant, 17 small harp, 18 hand mirror, 19 spider, 20 snail, 21 teacup, 22 apple, 23 pair of dice, 24 pocket watch, 25 goblet. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S13 ICONS
An icon sheet, not a scene: the 25 hidden objects of S13 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 owl, 2 magic wand, 3 wizard hat, 4 frog, 5 broom, 6 golden key, 7 hourglass, 8 telescope, 9 dragon egg, 10 crown, 11 gold ring, 12 black cat, 13 red mushroom, 14 bat, 15 compass, 16 moon pendant, 17 small harp, 18 hand mirror, 19 spider, 20 snail, 21 teacup, 22 apple, 23 pair of dice, 24 pocket watch, 25 goblet. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S13 FULL B
Edit the S13 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S13 ICONS sheet. Every one goes to a NEW spot far from where it was in S13 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 owl, 2 magic wand, 3 wizard hat, 4 frog, 5 broom, 6 golden key, 7 hourglass, 8 telescope, 9 dragon egg, 10 crown, 11 gold ring, 12 black cat, 13 red mushroom, 14 bat, 15 compass, 16 moon pendant, 17 small harp, 18 hand mirror, 19 spider, 20 snail, 21 teacup, 22 apple, 23 pair of dice, 24 pocket watch, 25 goblet. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S14 · Korsan limanı · klasör `sahne14`

1. mesaj:

```
S14 FULL
Scene brief: A busy pirate harbor: wooden docks, moored ships with sails, barrels, crates, coils of rope, fishing nets, seagulls, lanterns on posts, a tavern front, water in the gaps. Palette: sea blue, weathered brown, sail white, sunset orange.
Hidden objects (25): 1 parrot, 2 treasure map, 3 spyglass, 4 pirate hat, 5 hook, 6 compass, 7 pile of gold coins, 8 cutlass, 9 pocket watch, 10 crab, 11 conch shell, 12 ship in a bottle, 13 ship's bell, 14 eye patch, 15 pair of dice, 16 gold ring, 17 candle, 18 golden key, 19 teapot, 20 hourglass, 21 crown, 22 pearl necklace, 23 boot, 24 drum, 25 toy monkey.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 parrot, 2 treasure map, 3 spyglass, 4 pirate hat, 5 hook, 6 compass, 7 pile of gold coins, 8 cutlass, 9 pocket watch, 10 crab, 11 conch shell, 12 ship in a bottle, 13 ship's bell, 14 eye patch, 15 pair of dice, 16 gold ring, 17 candle, 18 golden key, 19 teapot, 20 hourglass, 21 crown, 22 pearl necklace, 23 boot, 24 drum, 25 toy monkey.
```

2. mesaj:

```
S14 EMPTY
Edit the S14 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 parrot, 2 treasure map, 3 spyglass, 4 pirate hat, 5 hook, 6 compass, 7 pile of gold coins, 8 cutlass, 9 pocket watch, 10 crab, 11 conch shell, 12 ship in a bottle, 13 ship's bell, 14 eye patch, 15 pair of dice, 16 gold ring, 17 candle, 18 golden key, 19 teapot, 20 hourglass, 21 crown, 22 pearl necklace, 23 boot, 24 drum, 25 toy monkey. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S14 ICONS
An icon sheet, not a scene: the 25 hidden objects of S14 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 parrot, 2 treasure map, 3 spyglass, 4 pirate hat, 5 hook, 6 compass, 7 pile of gold coins, 8 cutlass, 9 pocket watch, 10 crab, 11 conch shell, 12 ship in a bottle, 13 ship's bell, 14 eye patch, 15 pair of dice, 16 gold ring, 17 candle, 18 golden key, 19 teapot, 20 hourglass, 21 crown, 22 pearl necklace, 23 boot, 24 drum, 25 toy monkey. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S14 FULL B
Edit the S14 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S14 ICONS sheet. Every one goes to a NEW spot far from where it was in S14 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 parrot, 2 treasure map, 3 spyglass, 4 pirate hat, 5 hook, 6 compass, 7 pile of gold coins, 8 cutlass, 9 pocket watch, 10 crab, 11 conch shell, 12 ship in a bottle, 13 ship's bell, 14 eye patch, 15 pair of dice, 16 gold ring, 17 candle, 18 golden key, 19 teapot, 20 hourglass, 21 crown, 22 pearl necklace, 23 boot, 24 drum, 25 toy monkey. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S15 · Gölde kamp alanı, akşam · klasör `sahne15`

1. mesaj:

```
S15 FULL
Scene brief: A lakeside forest camp at dusk: tents, a campfire with logs, backpacks, folding chairs, a canoe on the shore, pine trees, string lights, a picnic table, the lake reflecting the sky. Palette: deep teal, pine green, fire orange, purple dusk.
Hidden objects (25): 1 harmonica, 2 marshmallow on a stick, 3 compass, 4 binoculars, 5 fishing hat, 6 frog, 7 owl, 8 ukulele, 9 flashlight, 10 tin mug, 11 folded map, 12 hiking boot, 13 squirrel, 14 frying pan, 15 sunglasses, 16 butterfly, 17 teddy bear, 18 water canteen, 19 rubber duck, 20 kettle, 21 golden key, 22 whistle, 23 feather, 24 pair of dice, 25 hedgehog.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 harmonica, 2 marshmallow on a stick, 3 compass, 4 binoculars, 5 fishing hat, 6 frog, 7 owl, 8 ukulele, 9 flashlight, 10 tin mug, 11 folded map, 12 hiking boot, 13 squirrel, 14 frying pan, 15 sunglasses, 16 butterfly, 17 teddy bear, 18 water canteen, 19 rubber duck, 20 kettle, 21 golden key, 22 whistle, 23 feather, 24 pair of dice, 25 hedgehog.
```

2. mesaj:

```
S15 EMPTY
Edit the S15 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 harmonica, 2 marshmallow on a stick, 3 compass, 4 binoculars, 5 fishing hat, 6 frog, 7 owl, 8 ukulele, 9 flashlight, 10 tin mug, 11 folded map, 12 hiking boot, 13 squirrel, 14 frying pan, 15 sunglasses, 16 butterfly, 17 teddy bear, 18 water canteen, 19 rubber duck, 20 kettle, 21 golden key, 22 whistle, 23 feather, 24 pair of dice, 25 hedgehog. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S15 ICONS
An icon sheet, not a scene: the 25 hidden objects of S15 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 harmonica, 2 marshmallow on a stick, 3 compass, 4 binoculars, 5 fishing hat, 6 frog, 7 owl, 8 ukulele, 9 flashlight, 10 tin mug, 11 folded map, 12 hiking boot, 13 squirrel, 14 frying pan, 15 sunglasses, 16 butterfly, 17 teddy bear, 18 water canteen, 19 rubber duck, 20 kettle, 21 golden key, 22 whistle, 23 feather, 24 pair of dice, 25 hedgehog. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S15 FULL B
Edit the S15 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S15 ICONS sheet. Every one goes to a NEW spot far from where it was in S15 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 harmonica, 2 marshmallow on a stick, 3 compass, 4 binoculars, 5 fishing hat, 6 frog, 7 owl, 8 ukulele, 9 flashlight, 10 tin mug, 11 folded map, 12 hiking boot, 13 squirrel, 14 frying pan, 15 sunglasses, 16 butterfly, 17 teddy bear, 18 water canteen, 19 rubber duck, 20 kettle, 21 golden key, 22 whistle, 23 feather, 24 pair of dice, 25 hedgehog. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S16 · Oyuncakçı dükkânı · klasör `sahne16`

1. mesaj:

```
S16 FULL
Scene brief: A cheerful toy shop: shelves of boxed toys, dolls' houses, rocking horses, model trains on a track, hanging kites and planes, a counter with a cash box, balloons. Palette: red, royal blue, sunshine yellow, grass green.
Hidden objects (25): 1 alarm clock, 2 umbrella, 3 teacup, 4 golden key, 5 magnifying glass, 6 apple, 7 pocket watch, 8 banana, 9 pair of glasses, 10 paintbrush, 11 pencil, 12 flashlight, 13 light bulb, 14 hammer, 15 scissors, 16 snail, 17 butterfly, 18 frog, 19 cupcake, 20 crown, 21 sock, 22 bell, 23 compass, 24 feather, 25 hourglass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 alarm clock, 2 umbrella, 3 teacup, 4 golden key, 5 magnifying glass, 6 apple, 7 pocket watch, 8 banana, 9 pair of glasses, 10 paintbrush, 11 pencil, 12 flashlight, 13 light bulb, 14 hammer, 15 scissors, 16 snail, 17 butterfly, 18 frog, 19 cupcake, 20 crown, 21 sock, 22 bell, 23 compass, 24 feather, 25 hourglass.
```

2. mesaj:

```
S16 EMPTY
Edit the S16 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 alarm clock, 2 umbrella, 3 teacup, 4 golden key, 5 magnifying glass, 6 apple, 7 pocket watch, 8 banana, 9 pair of glasses, 10 paintbrush, 11 pencil, 12 flashlight, 13 light bulb, 14 hammer, 15 scissors, 16 snail, 17 butterfly, 18 frog, 19 cupcake, 20 crown, 21 sock, 22 bell, 23 compass, 24 feather, 25 hourglass. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S16 ICONS
An icon sheet, not a scene: the 25 hidden objects of S16 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 alarm clock, 2 umbrella, 3 teacup, 4 golden key, 5 magnifying glass, 6 apple, 7 pocket watch, 8 banana, 9 pair of glasses, 10 paintbrush, 11 pencil, 12 flashlight, 13 light bulb, 14 hammer, 15 scissors, 16 snail, 17 butterfly, 18 frog, 19 cupcake, 20 crown, 21 sock, 22 bell, 23 compass, 24 feather, 25 hourglass. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S16 FULL B
Edit the S16 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S16 ICONS sheet. Every one goes to a NEW spot far from where it was in S16 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 alarm clock, 2 umbrella, 3 teacup, 4 golden key, 5 magnifying glass, 6 apple, 7 pocket watch, 8 banana, 9 pair of glasses, 10 paintbrush, 11 pencil, 12 flashlight, 13 light bulb, 14 hammer, 15 scissors, 16 snail, 17 butterfly, 18 frog, 19 cupcake, 20 crown, 21 sock, 22 bell, 23 compass, 24 feather, 25 hourglass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S17 · Antikacı dükkânı · klasör `sahne17`

1. mesaj:

```
S17 FULL
Scene brief: A dusty antique shop: grandfather clocks, old furniture, paintings in gold frames, shelves of porcelain, lamps with fringed shades, rugs, chests and trunks. Palette: deep green, burgundy, brass gold, dusty cream.
Hidden objects (25): 1 rubber duck, 2 toy robot, 3 roller skate, 4 baseball cap, 5 yo-yo, 6 kite, 7 frog, 8 apple, 9 banana, 10 sneaker, 11 toy car, 12 paper airplane, 13 butterfly, 14 snail, 15 teddy bear, 16 harmonica, 17 red balloon, 18 pair of dice, 19 golden key, 20 magnifying glass, 21 crown, 22 feather, 23 sunglasses, 24 light bulb, 25 spinning top.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 rubber duck, 2 toy robot, 3 roller skate, 4 baseball cap, 5 yo-yo, 6 kite, 7 frog, 8 apple, 9 banana, 10 sneaker, 11 toy car, 12 paper airplane, 13 butterfly, 14 snail, 15 teddy bear, 16 harmonica, 17 red balloon, 18 pair of dice, 19 golden key, 20 magnifying glass, 21 crown, 22 feather, 23 sunglasses, 24 light bulb, 25 spinning top.
```

2. mesaj:

```
S17 EMPTY
Edit the S17 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 rubber duck, 2 toy robot, 3 roller skate, 4 baseball cap, 5 yo-yo, 6 kite, 7 frog, 8 apple, 9 banana, 10 sneaker, 11 toy car, 12 paper airplane, 13 butterfly, 14 snail, 15 teddy bear, 16 harmonica, 17 red balloon, 18 pair of dice, 19 golden key, 20 magnifying glass, 21 crown, 22 feather, 23 sunglasses, 24 light bulb, 25 spinning top. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S17 ICONS
An icon sheet, not a scene: the 25 hidden objects of S17 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 rubber duck, 2 toy robot, 3 roller skate, 4 baseball cap, 5 yo-yo, 6 kite, 7 frog, 8 apple, 9 banana, 10 sneaker, 11 toy car, 12 paper airplane, 13 butterfly, 14 snail, 15 teddy bear, 16 harmonica, 17 red balloon, 18 pair of dice, 19 golden key, 20 magnifying glass, 21 crown, 22 feather, 23 sunglasses, 24 light bulb, 25 spinning top. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S17 FULL B
Edit the S17 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S17 ICONS sheet. Every one goes to a NEW spot far from where it was in S17 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 rubber duck, 2 toy robot, 3 roller skate, 4 baseball cap, 5 yo-yo, 6 kite, 7 frog, 8 apple, 9 banana, 10 sneaker, 11 toy car, 12 paper airplane, 13 butterfly, 14 snail, 15 teddy bear, 16 harmonica, 17 red balloon, 18 pair of dice, 19 golden key, 20 magnifying glass, 21 crown, 22 feather, 23 sunglasses, 24 light bulb, 25 spinning top. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S18 · Mahalle fırını · klasör `sahne18`

1. mesaj:

```
S18 FULL
Scene brief: A neighborhood bakery early in the morning: a big oven, racks of bread and pastries, flour sacks, a counter with cakes, rolling pins, baskets, warm light through the window. Palette: golden crust brown, cream, cherry red, soft blue.
Hidden objects (25): 1 alarm clock, 2 golden key, 3 teddy bear, 4 umbrella, 5 magnifying glass, 6 rubber duck, 7 pocket watch, 8 harmonica, 9 compass, 10 toy car, 11 butterfly, 12 snail, 13 sneaker, 14 red balloon, 15 kite, 16 crown, 17 pair of glasses, 18 frog, 19 paper airplane, 20 feather, 21 bell, 22 yo-yo, 23 teacup, 24 sleeping cat, 25 toy mouse.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 alarm clock, 2 golden key, 3 teddy bear, 4 umbrella, 5 magnifying glass, 6 rubber duck, 7 pocket watch, 8 harmonica, 9 compass, 10 toy car, 11 butterfly, 12 snail, 13 sneaker, 14 red balloon, 15 kite, 16 crown, 17 pair of glasses, 18 frog, 19 paper airplane, 20 feather, 21 bell, 22 yo-yo, 23 teacup, 24 sleeping cat, 25 toy mouse.
```

2. mesaj:

```
S18 EMPTY
Edit the S18 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 alarm clock, 2 golden key, 3 teddy bear, 4 umbrella, 5 magnifying glass, 6 rubber duck, 7 pocket watch, 8 harmonica, 9 compass, 10 toy car, 11 butterfly, 12 snail, 13 sneaker, 14 red balloon, 15 kite, 16 crown, 17 pair of glasses, 18 frog, 19 paper airplane, 20 feather, 21 bell, 22 yo-yo, 23 teacup, 24 sleeping cat, 25 toy mouse. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S18 ICONS
An icon sheet, not a scene: the 25 hidden objects of S18 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 alarm clock, 2 golden key, 3 teddy bear, 4 umbrella, 5 magnifying glass, 6 rubber duck, 7 pocket watch, 8 harmonica, 9 compass, 10 toy car, 11 butterfly, 12 snail, 13 sneaker, 14 red balloon, 15 kite, 16 crown, 17 pair of glasses, 18 frog, 19 paper airplane, 20 feather, 21 bell, 22 yo-yo, 23 teacup, 24 sleeping cat, 25 toy mouse. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S18 FULL B
Edit the S18 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S18 ICONS sheet. Every one goes to a NEW spot far from where it was in S18 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 alarm clock, 2 golden key, 3 teddy bear, 4 umbrella, 5 magnifying glass, 6 rubber duck, 7 pocket watch, 8 harmonica, 9 compass, 10 toy car, 11 butterfly, 12 snail, 13 sneaker, 14 red balloon, 15 kite, 16 crown, 17 pair of glasses, 18 frog, 19 paper airplane, 20 feather, 21 bell, 22 yo-yo, 23 teacup, 24 sleeping cat, 25 toy mouse. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S19 · Balıkçı iskelesi · klasör `sahne19`

1. mesaj:

```
S19 FULL
Scene brief: A fishing pier and fish stall by the sea: wooden boardwalk, boats, crates of fish on ice, nets, buoys, rope coils, seagulls, a little lighthouse, sparkling water. Palette: ocean blue, white, coral red, sandy yellow.
Hidden objects (25): 1 anchor, 2 compass, 3 fishing hat, 4 rubber boot, 5 binoculars, 6 lantern, 7 golden key, 8 pocket watch, 9 harmonica, 10 crab, 11 starfish, 12 seashell, 13 toy sailboat, 14 umbrella, 15 teacup, 16 sunglasses, 17 kite, 18 bell, 19 paper airplane, 20 yo-yo, 21 rubber duck, 22 pair of dice, 23 frog, 24 crown, 25 flashlight.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 anchor, 2 compass, 3 fishing hat, 4 rubber boot, 5 binoculars, 6 lantern, 7 golden key, 8 pocket watch, 9 harmonica, 10 crab, 11 starfish, 12 seashell, 13 toy sailboat, 14 umbrella, 15 teacup, 16 sunglasses, 17 kite, 18 bell, 19 paper airplane, 20 yo-yo, 21 rubber duck, 22 pair of dice, 23 frog, 24 crown, 25 flashlight.
```

2. mesaj:

```
S19 EMPTY
Edit the S19 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 anchor, 2 compass, 3 fishing hat, 4 rubber boot, 5 binoculars, 6 lantern, 7 golden key, 8 pocket watch, 9 harmonica, 10 crab, 11 starfish, 12 seashell, 13 toy sailboat, 14 umbrella, 15 teacup, 16 sunglasses, 17 kite, 18 bell, 19 paper airplane, 20 yo-yo, 21 rubber duck, 22 pair of dice, 23 frog, 24 crown, 25 flashlight. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S19 ICONS
An icon sheet, not a scene: the 25 hidden objects of S19 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 anchor, 2 compass, 3 fishing hat, 4 rubber boot, 5 binoculars, 6 lantern, 7 golden key, 8 pocket watch, 9 harmonica, 10 crab, 11 starfish, 12 seashell, 13 toy sailboat, 14 umbrella, 15 teacup, 16 sunglasses, 17 kite, 18 bell, 19 paper airplane, 20 yo-yo, 21 rubber duck, 22 pair of dice, 23 frog, 24 crown, 25 flashlight. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S19 FULL B
Edit the S19 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S19 ICONS sheet. Every one goes to a NEW spot far from where it was in S19 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 anchor, 2 compass, 3 fishing hat, 4 rubber boot, 5 binoculars, 6 lantern, 7 golden key, 8 pocket watch, 9 harmonica, 10 crab, 11 starfish, 12 seashell, 13 toy sailboat, 14 umbrella, 15 teacup, 16 sunglasses, 17 kite, 18 bell, 19 paper airplane, 20 yo-yo, 21 rubber duck, 22 pair of dice, 23 frog, 24 crown, 25 flashlight. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S20 · Eski tren garı · klasör `sahne20`

1. mesaj:

```
S20 FULL
Scene brief: An old railway station: a steam train at the platform, iron pillars, a big station clock, benches, luggage carts piled with suitcases, a ticket window, hanging lamps, a newsstand. Palette: iron blue, brick red, brass, soft morning light.
Hidden objects (25): 1 umbrella, 2 bowler hat, 3 harmonica, 4 cat, 5 teddy bear, 6 balloon, 7 flower bouquet, 8 apple, 9 parrot, 10 camera, 11 violin, 12 ice cream cone, 13 kite, 14 leather glove, 15 golden key, 16 crown, 17 rubber duck, 18 telescope, 19 lollipop, 20 boot, 21 trumpet, 22 butterfly, 23 snow globe, 24 teacup, 25 dog figurine.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 umbrella, 2 bowler hat, 3 harmonica, 4 cat, 5 teddy bear, 6 balloon, 7 flower bouquet, 8 apple, 9 parrot, 10 camera, 11 violin, 12 ice cream cone, 13 kite, 14 leather glove, 15 golden key, 16 crown, 17 rubber duck, 18 telescope, 19 lollipop, 20 boot, 21 trumpet, 22 butterfly, 23 snow globe, 24 teacup, 25 dog figurine.
```

2. mesaj:

```
S20 EMPTY
Edit the S20 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 umbrella, 2 bowler hat, 3 harmonica, 4 cat, 5 teddy bear, 6 balloon, 7 flower bouquet, 8 apple, 9 parrot, 10 camera, 11 violin, 12 ice cream cone, 13 kite, 14 leather glove, 15 golden key, 16 crown, 17 rubber duck, 18 telescope, 19 lollipop, 20 boot, 21 trumpet, 22 butterfly, 23 snow globe, 24 teacup, 25 dog figurine. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S20 ICONS
An icon sheet, not a scene: the 25 hidden objects of S20 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 umbrella, 2 bowler hat, 3 harmonica, 4 cat, 5 teddy bear, 6 balloon, 7 flower bouquet, 8 apple, 9 parrot, 10 camera, 11 violin, 12 ice cream cone, 13 kite, 14 leather glove, 15 golden key, 16 crown, 17 rubber duck, 18 telescope, 19 lollipop, 20 boot, 21 trumpet, 22 butterfly, 23 snow globe, 24 teacup, 25 dog figurine. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S20 FULL B
Edit the S20 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S20 ICONS sheet. Every one goes to a NEW spot far from where it was in S20 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 umbrella, 2 bowler hat, 3 harmonica, 4 cat, 5 teddy bear, 6 balloon, 7 flower bouquet, 8 apple, 9 parrot, 10 camera, 11 violin, 12 ice cream cone, 13 kite, 14 leather glove, 15 golden key, 16 crown, 17 rubber duck, 18 telescope, 19 lollipop, 20 boot, 21 trumpet, 22 butterfly, 23 snow globe, 24 teacup, 25 dog figurine. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S21 · Japon çay bahçesi · klasör `sahne21`

1. mesaj:

```
S21 FULL
Scene brief: A Japanese tea garden: a wooden tea house with paper screens, a koi pond with a little red bridge, stone lanterns, bonsai trees, cherry blossoms, bamboo, low tables with tea sets. Palette: cherry pink, moss green, lacquer red, soft cream.
Hidden objects (25): 1 folding fan, 2 paper crane, 3 lucky cat figurine, 4 kendama toy, 5 chopsticks, 6 rice bowl, 7 wooden geta sandal, 8 paper umbrella, 9 calligraphy brush, 10 scroll, 11 origami frog, 12 daruma doll, 13 wind chime, 14 small drum, 15 koi kite, 16 rubber duck, 17 pocket watch, 18 golden key, 19 compass, 20 teddy bear, 21 harmonica, 22 pair of glasses, 23 butterfly, 24 snail, 25 crown.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 folding fan, 2 paper crane, 3 lucky cat figurine, 4 kendama toy, 5 chopsticks, 6 rice bowl, 7 wooden geta sandal, 8 paper umbrella, 9 calligraphy brush, 10 scroll, 11 origami frog, 12 daruma doll, 13 wind chime, 14 small drum, 15 koi kite, 16 rubber duck, 17 pocket watch, 18 golden key, 19 compass, 20 teddy bear, 21 harmonica, 22 pair of glasses, 23 butterfly, 24 snail, 25 crown.
```

2. mesaj:

```
S21 EMPTY
Edit the S21 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 folding fan, 2 paper crane, 3 lucky cat figurine, 4 kendama toy, 5 chopsticks, 6 rice bowl, 7 wooden geta sandal, 8 paper umbrella, 9 calligraphy brush, 10 scroll, 11 origami frog, 12 daruma doll, 13 wind chime, 14 small drum, 15 koi kite, 16 rubber duck, 17 pocket watch, 18 golden key, 19 compass, 20 teddy bear, 21 harmonica, 22 pair of glasses, 23 butterfly, 24 snail, 25 crown. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S21 ICONS
An icon sheet, not a scene: the 25 hidden objects of S21 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 folding fan, 2 paper crane, 3 lucky cat figurine, 4 kendama toy, 5 chopsticks, 6 rice bowl, 7 wooden geta sandal, 8 paper umbrella, 9 calligraphy brush, 10 scroll, 11 origami frog, 12 daruma doll, 13 wind chime, 14 small drum, 15 koi kite, 16 rubber duck, 17 pocket watch, 18 golden key, 19 compass, 20 teddy bear, 21 harmonica, 22 pair of glasses, 23 butterfly, 24 snail, 25 crown. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S21 FULL B
Edit the S21 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S21 ICONS sheet. Every one goes to a NEW spot far from where it was in S21 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 folding fan, 2 paper crane, 3 lucky cat figurine, 4 kendama toy, 5 chopsticks, 6 rice bowl, 7 wooden geta sandal, 8 paper umbrella, 9 calligraphy brush, 10 scroll, 11 origami frog, 12 daruma doll, 13 wind chime, 14 small drum, 15 koi kite, 16 rubber duck, 17 pocket watch, 18 golden key, 19 compass, 20 teddy bear, 21 harmonica, 22 pair of glasses, 23 butterfly, 24 snail, 25 crown. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S22 · Akdeniz çiçek pazarı · klasör `sahne22`

1. mesaj:

```
S22 FULL
Scene brief: A Mediterranean flower market in a sunny square: white houses with blue shutters, stalls of potted flowers, buckets of tulips and roses, a stone fountain, a striped awning, wooden carts. Palette: azure blue, white, terracotta, flower pink and yellow.
Hidden objects (25): 1 straw hat, 2 garden trowel, 3 watering can, 4 pruning shears, 5 beret, 6 ladybug, 7 garden gnome, 8 birdhouse, 9 bicycle bell, 10 honey jar, 11 accordion, 12 paint palette, 13 baguette, 14 olive oil bottle, 15 snail, 16 butterfly, 17 sleeping cat, 18 golden key, 19 teacup, 20 sunglasses, 21 harmonica, 22 pocket watch, 23 kite, 24 umbrella, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 straw hat, 2 garden trowel, 3 watering can, 4 pruning shears, 5 beret, 6 ladybug, 7 garden gnome, 8 birdhouse, 9 bicycle bell, 10 honey jar, 11 accordion, 12 paint palette, 13 baguette, 14 olive oil bottle, 15 snail, 16 butterfly, 17 sleeping cat, 18 golden key, 19 teacup, 20 sunglasses, 21 harmonica, 22 pocket watch, 23 kite, 24 umbrella, 25 compass.
```

2. mesaj:

```
S22 EMPTY
Edit the S22 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 straw hat, 2 garden trowel, 3 watering can, 4 pruning shears, 5 beret, 6 ladybug, 7 garden gnome, 8 birdhouse, 9 bicycle bell, 10 honey jar, 11 accordion, 12 paint palette, 13 baguette, 14 olive oil bottle, 15 snail, 16 butterfly, 17 sleeping cat, 18 golden key, 19 teacup, 20 sunglasses, 21 harmonica, 22 pocket watch, 23 kite, 24 umbrella, 25 compass. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S22 ICONS
An icon sheet, not a scene: the 25 hidden objects of S22 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 straw hat, 2 garden trowel, 3 watering can, 4 pruning shears, 5 beret, 6 ladybug, 7 garden gnome, 8 birdhouse, 9 bicycle bell, 10 honey jar, 11 accordion, 12 paint palette, 13 baguette, 14 olive oil bottle, 15 snail, 16 butterfly, 17 sleeping cat, 18 golden key, 19 teacup, 20 sunglasses, 21 harmonica, 22 pocket watch, 23 kite, 24 umbrella, 25 compass. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S22 FULL B
Edit the S22 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S22 ICONS sheet. Every one goes to a NEW spot far from where it was in S22 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 straw hat, 2 garden trowel, 3 watering can, 4 pruning shears, 5 beret, 6 ladybug, 7 garden gnome, 8 birdhouse, 9 bicycle bell, 10 honey jar, 11 accordion, 12 paint palette, 13 baguette, 14 olive oil bottle, 15 snail, 16 butterfly, 17 sleeping cat, 18 golden key, 19 teacup, 20 sunglasses, 21 harmonica, 22 pocket watch, 23 kite, 24 umbrella, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S23 · Gece lunaparkı · klasör `sahne23`

1. mesaj:

```
S23 FULL
Scene brief: An amusement park at night: a glowing ferris wheel, a carousel with painted horses, game stalls with prizes, strings of colored lights, popcorn and candy carts, balloons, a starry sky. Palette: neon pink, electric blue, purple, warm golden lights.
Hidden objects (25): 1 top hat, 2 magic wand, 3 juggling pin, 4 paper fan, 5 snow globe, 6 trumpet, 7 toy sailboat, 8 pair of dice, 9 jester mask, 10 music box, 11 spinning top, 12 goldfish bowl, 13 dart, 14 ice cream cone, 15 teddy bear, 16 golden key, 17 rubber duck, 18 crown, 19 pocket watch, 20 harmonica, 21 sunglasses, 22 kite, 23 yo-yo, 24 umbrella, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 top hat, 2 magic wand, 3 juggling pin, 4 paper fan, 5 snow globe, 6 trumpet, 7 toy sailboat, 8 pair of dice, 9 jester mask, 10 music box, 11 spinning top, 12 goldfish bowl, 13 dart, 14 ice cream cone, 15 teddy bear, 16 golden key, 17 rubber duck, 18 crown, 19 pocket watch, 20 harmonica, 21 sunglasses, 22 kite, 23 yo-yo, 24 umbrella, 25 compass.
```

2. mesaj:

```
S23 EMPTY
Edit the S23 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 top hat, 2 magic wand, 3 juggling pin, 4 paper fan, 5 snow globe, 6 trumpet, 7 toy sailboat, 8 pair of dice, 9 jester mask, 10 music box, 11 spinning top, 12 goldfish bowl, 13 dart, 14 ice cream cone, 15 teddy bear, 16 golden key, 17 rubber duck, 18 crown, 19 pocket watch, 20 harmonica, 21 sunglasses, 22 kite, 23 yo-yo, 24 umbrella, 25 compass. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S23 ICONS
An icon sheet, not a scene: the 25 hidden objects of S23 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 top hat, 2 magic wand, 3 juggling pin, 4 paper fan, 5 snow globe, 6 trumpet, 7 toy sailboat, 8 pair of dice, 9 jester mask, 10 music box, 11 spinning top, 12 goldfish bowl, 13 dart, 14 ice cream cone, 15 teddy bear, 16 golden key, 17 rubber duck, 18 crown, 19 pocket watch, 20 harmonica, 21 sunglasses, 22 kite, 23 yo-yo, 24 umbrella, 25 compass. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S23 FULL B
Edit the S23 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S23 ICONS sheet. Every one goes to a NEW spot far from where it was in S23 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 top hat, 2 magic wand, 3 juggling pin, 4 paper fan, 5 snow globe, 6 trumpet, 7 toy sailboat, 8 pair of dice, 9 jester mask, 10 music box, 11 spinning top, 12 goldfish bowl, 13 dart, 14 ice cream cone, 15 teddy bear, 16 golden key, 17 rubber duck, 18 crown, 19 pocket watch, 20 harmonica, 21 sunglasses, 22 kite, 23 yo-yo, 24 umbrella, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S24 · Çiftlik ahırı · klasör `sahne24`

1. mesaj:

```
S24 FULL
Scene brief: A big red barn on a farm: hay bales, stalls with a cow and a horse, chickens, a tractor, milk cans, buckets, wooden ladders to the hayloft, tools on the walls, sunlight through the doors. Palette: barn red, straw yellow, sky blue, grass green.
Hidden objects (25): 1 rubber boot, 2 straw hat, 3 horseshoe, 4 cowbell, 5 lantern, 6 toy boat, 7 watering can, 8 egg basket, 9 toy tractor, 10 scarecrow doll, 11 harmonica, 12 alarm clock, 13 golden key, 14 pocket watch, 15 sunglasses, 16 teddy bear, 17 umbrella, 18 kite, 19 frog, 20 butterfly, 21 snail, 22 crown, 23 compass, 24 teacup, 25 yo-yo.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 rubber boot, 2 straw hat, 3 horseshoe, 4 cowbell, 5 lantern, 6 toy boat, 7 watering can, 8 egg basket, 9 toy tractor, 10 scarecrow doll, 11 harmonica, 12 alarm clock, 13 golden key, 14 pocket watch, 15 sunglasses, 16 teddy bear, 17 umbrella, 18 kite, 19 frog, 20 butterfly, 21 snail, 22 crown, 23 compass, 24 teacup, 25 yo-yo.
```

2. mesaj:

```
S24 EMPTY
Edit the S24 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 rubber boot, 2 straw hat, 3 horseshoe, 4 cowbell, 5 lantern, 6 toy boat, 7 watering can, 8 egg basket, 9 toy tractor, 10 scarecrow doll, 11 harmonica, 12 alarm clock, 13 golden key, 14 pocket watch, 15 sunglasses, 16 teddy bear, 17 umbrella, 18 kite, 19 frog, 20 butterfly, 21 snail, 22 crown, 23 compass, 24 teacup, 25 yo-yo. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S24 ICONS
An icon sheet, not a scene: the 25 hidden objects of S24 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 rubber boot, 2 straw hat, 3 horseshoe, 4 cowbell, 5 lantern, 6 toy boat, 7 watering can, 8 egg basket, 9 toy tractor, 10 scarecrow doll, 11 harmonica, 12 alarm clock, 13 golden key, 14 pocket watch, 15 sunglasses, 16 teddy bear, 17 umbrella, 18 kite, 19 frog, 20 butterfly, 21 snail, 22 crown, 23 compass, 24 teacup, 25 yo-yo. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S24 FULL B
Edit the S24 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S24 ICONS sheet. Every one goes to a NEW spot far from where it was in S24 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 rubber boot, 2 straw hat, 3 horseshoe, 4 cowbell, 5 lantern, 6 toy boat, 7 watering can, 8 egg basket, 9 toy tractor, 10 scarecrow doll, 11 harmonica, 12 alarm clock, 13 golden key, 14 pocket watch, 15 sunglasses, 16 teddy bear, 17 umbrella, 18 kite, 19 frog, 20 butterfly, 21 snail, 22 crown, 23 compass, 24 teacup, 25 yo-yo. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S25 · Sonbahar ormanı · klasör `sahne25`

1. mesaj:

```
S25 FULL
Scene brief: An autumn forest clearing: golden and red trees, piles of fallen leaves, a little stream with stones, mushrooms, a fallen log, a wooden bench, a woven picnic basket. Palette: pumpkin orange, crimson, golden yellow, moss green.
Hidden objects (25): 1 acorn, 2 pinecone, 3 hedgehog, 4 squirrel, 5 owl, 6 red umbrella, 7 rain boot, 8 woolly scarf, 9 teacup, 10 lantern, 11 compass, 12 binoculars, 13 golden key, 14 pocket watch, 15 harmonica, 16 kite, 17 paper boat, 18 teddy bear, 19 crown, 20 snail, 21 frog, 22 magnifying glass, 23 pair of glasses, 24 apple, 25 bell.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 acorn, 2 pinecone, 3 hedgehog, 4 squirrel, 5 owl, 6 red umbrella, 7 rain boot, 8 woolly scarf, 9 teacup, 10 lantern, 11 compass, 12 binoculars, 13 golden key, 14 pocket watch, 15 harmonica, 16 kite, 17 paper boat, 18 teddy bear, 19 crown, 20 snail, 21 frog, 22 magnifying glass, 23 pair of glasses, 24 apple, 25 bell.
```

2. mesaj:

```
S25 EMPTY
Edit the S25 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 acorn, 2 pinecone, 3 hedgehog, 4 squirrel, 5 owl, 6 red umbrella, 7 rain boot, 8 woolly scarf, 9 teacup, 10 lantern, 11 compass, 12 binoculars, 13 golden key, 14 pocket watch, 15 harmonica, 16 kite, 17 paper boat, 18 teddy bear, 19 crown, 20 snail, 21 frog, 22 magnifying glass, 23 pair of glasses, 24 apple, 25 bell. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S25 ICONS
An icon sheet, not a scene: the 25 hidden objects of S25 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 acorn, 2 pinecone, 3 hedgehog, 4 squirrel, 5 owl, 6 red umbrella, 7 rain boot, 8 woolly scarf, 9 teacup, 10 lantern, 11 compass, 12 binoculars, 13 golden key, 14 pocket watch, 15 harmonica, 16 kite, 17 paper boat, 18 teddy bear, 19 crown, 20 snail, 21 frog, 22 magnifying glass, 23 pair of glasses, 24 apple, 25 bell. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S25 FULL B
Edit the S25 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S25 ICONS sheet. Every one goes to a NEW spot far from where it was in S25 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 acorn, 2 pinecone, 3 hedgehog, 4 squirrel, 5 owl, 6 red umbrella, 7 rain boot, 8 woolly scarf, 9 teacup, 10 lantern, 11 compass, 12 binoculars, 13 golden key, 14 pocket watch, 15 harmonica, 16 kite, 17 paper boat, 18 teddy bear, 19 crown, 20 snail, 21 frog, 22 magnifying glass, 23 pair of glasses, 24 apple, 25 bell. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S26 · Mantar ormanı, peri köyü · klasör `sahne26`

1. mesaj:

```
S26 FULL
Scene brief: A fairy village of giant mushrooms in a glowing forest at twilight: mushroom houses with tiny doors and windows, lanterns, moss, flowers, fireflies, a little stream with stepping stones. Palette: glowing teal, magenta, warm lantern gold, deep green.
Hidden objects (25): 1 fairy wand, 2 thimble, 3 acorn cup, 4 snail, 5 ladybug, 6 golden key, 7 tiny crown, 8 teacup, 9 pocket watch, 10 harp, 11 moon pendant, 12 magic potion bottle, 13 frog, 14 butterfly, 15 owl, 16 dragonfly, 17 spool of thread, 18 button, 19 honey jar, 20 bell, 21 compass, 22 magnifying glass, 23 feather, 24 pinecone, 25 rubber duck.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 fairy wand, 2 thimble, 3 acorn cup, 4 snail, 5 ladybug, 6 golden key, 7 tiny crown, 8 teacup, 9 pocket watch, 10 harp, 11 moon pendant, 12 magic potion bottle, 13 frog, 14 butterfly, 15 owl, 16 dragonfly, 17 spool of thread, 18 button, 19 honey jar, 20 bell, 21 compass, 22 magnifying glass, 23 feather, 24 pinecone, 25 rubber duck.
```

2. mesaj:

```
S26 EMPTY
Edit the S26 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 fairy wand, 2 thimble, 3 acorn cup, 4 snail, 5 ladybug, 6 golden key, 7 tiny crown, 8 teacup, 9 pocket watch, 10 harp, 11 moon pendant, 12 magic potion bottle, 13 frog, 14 butterfly, 15 owl, 16 dragonfly, 17 spool of thread, 18 button, 19 honey jar, 20 bell, 21 compass, 22 magnifying glass, 23 feather, 24 pinecone, 25 rubber duck. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S26 ICONS
An icon sheet, not a scene: the 25 hidden objects of S26 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 fairy wand, 2 thimble, 3 acorn cup, 4 snail, 5 ladybug, 6 golden key, 7 tiny crown, 8 teacup, 9 pocket watch, 10 harp, 11 moon pendant, 12 magic potion bottle, 13 frog, 14 butterfly, 15 owl, 16 dragonfly, 17 spool of thread, 18 button, 19 honey jar, 20 bell, 21 compass, 22 magnifying glass, 23 feather, 24 pinecone, 25 rubber duck. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S26 FULL B
Edit the S26 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S26 ICONS sheet. Every one goes to a NEW spot far from where it was in S26 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 fairy wand, 2 thimble, 3 acorn cup, 4 snail, 5 ladybug, 6 golden key, 7 tiny crown, 8 teacup, 9 pocket watch, 10 harp, 11 moon pendant, 12 magic potion bottle, 13 frog, 14 butterfly, 15 owl, 16 dragonfly, 17 spool of thread, 18 button, 19 honey jar, 20 bell, 21 compass, 22 magnifying glass, 23 feather, 24 pinecone, 25 rubber duck. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S27 · Uzay serası · klasör `sahne27`

1. mesaj:

```
S27 FULL
Scene brief: A greenhouse on a space station: glass domes with stars and a ringed planet outside, rows of glowing alien plants, pipes and screens, robot arms, water tanks, metal walkways. Palette: cosmic purple, neon green, silver, glowing blue.
Hidden objects (25): 1 astronaut helmet, 2 toy rocket, 3 ray gun, 4 alien plush toy, 5 glowing crystal, 6 wrench, 7 battery, 8 joystick, 9 meteorite, 10 toy UFO, 11 satellite, 12 rubber duck, 13 food pouch, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 teddy bear, 18 sunglasses, 19 compass, 20 crown, 21 flashlight, 22 headphones, 23 light bulb, 24 pair of dice, 25 snail.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 astronaut helmet, 2 toy rocket, 3 ray gun, 4 alien plush toy, 5 glowing crystal, 6 wrench, 7 battery, 8 joystick, 9 meteorite, 10 toy UFO, 11 satellite, 12 rubber duck, 13 food pouch, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 teddy bear, 18 sunglasses, 19 compass, 20 crown, 21 flashlight, 22 headphones, 23 light bulb, 24 pair of dice, 25 snail.
```

2. mesaj:

```
S27 EMPTY
Edit the S27 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 astronaut helmet, 2 toy rocket, 3 ray gun, 4 alien plush toy, 5 glowing crystal, 6 wrench, 7 battery, 8 joystick, 9 meteorite, 10 toy UFO, 11 satellite, 12 rubber duck, 13 food pouch, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 teddy bear, 18 sunglasses, 19 compass, 20 crown, 21 flashlight, 22 headphones, 23 light bulb, 24 pair of dice, 25 snail. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S27 ICONS
An icon sheet, not a scene: the 25 hidden objects of S27 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 astronaut helmet, 2 toy rocket, 3 ray gun, 4 alien plush toy, 5 glowing crystal, 6 wrench, 7 battery, 8 joystick, 9 meteorite, 10 toy UFO, 11 satellite, 12 rubber duck, 13 food pouch, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 teddy bear, 18 sunglasses, 19 compass, 20 crown, 21 flashlight, 22 headphones, 23 light bulb, 24 pair of dice, 25 snail. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S27 FULL B
Edit the S27 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S27 ICONS sheet. Every one goes to a NEW spot far from where it was in S27 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 astronaut helmet, 2 toy rocket, 3 ray gun, 4 alien plush toy, 5 glowing crystal, 6 wrench, 7 battery, 8 joystick, 9 meteorite, 10 toy UFO, 11 satellite, 12 rubber duck, 13 food pouch, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 teddy bear, 18 sunglasses, 19 compass, 20 crown, 21 flashlight, 22 headphones, 23 light bulb, 24 pair of dice, 25 snail. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S28 · Bilim laboratuvarı · klasör `sahne28`

1. mesaj:

```
S28 FULL
Scene brief: A bright science laboratory: lab benches with glassware, bubbling flasks, microscopes, shelves of jars and specimens, a blackboard with drawings and no letters, a skeleton model, computers. Palette: clean white, lab blue, bubbling green, orange.
Hidden objects (25): 1 magnet, 2 magnifying glass, 3 light bulb, 4 battery, 5 paper airplane, 6 globe, 7 telescope, 8 robot toy, 9 rubber duck, 10 alarm clock, 11 golden key, 12 pocket watch, 13 calculator, 14 safety goggles, 15 crystal, 16 compass, 17 ruler, 18 rocket model, 19 dinosaur toy, 20 pair of glasses, 21 apple, 22 banana, 23 frog, 24 snail, 25 butterfly.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 magnet, 2 magnifying glass, 3 light bulb, 4 battery, 5 paper airplane, 6 globe, 7 telescope, 8 robot toy, 9 rubber duck, 10 alarm clock, 11 golden key, 12 pocket watch, 13 calculator, 14 safety goggles, 15 crystal, 16 compass, 17 ruler, 18 rocket model, 19 dinosaur toy, 20 pair of glasses, 21 apple, 22 banana, 23 frog, 24 snail, 25 butterfly.
```

2. mesaj:

```
S28 EMPTY
Edit the S28 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 magnet, 2 magnifying glass, 3 light bulb, 4 battery, 5 paper airplane, 6 globe, 7 telescope, 8 robot toy, 9 rubber duck, 10 alarm clock, 11 golden key, 12 pocket watch, 13 calculator, 14 safety goggles, 15 crystal, 16 compass, 17 ruler, 18 rocket model, 19 dinosaur toy, 20 pair of glasses, 21 apple, 22 banana, 23 frog, 24 snail, 25 butterfly. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S28 ICONS
An icon sheet, not a scene: the 25 hidden objects of S28 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 magnet, 2 magnifying glass, 3 light bulb, 4 battery, 5 paper airplane, 6 globe, 7 telescope, 8 robot toy, 9 rubber duck, 10 alarm clock, 11 golden key, 12 pocket watch, 13 calculator, 14 safety goggles, 15 crystal, 16 compass, 17 ruler, 18 rocket model, 19 dinosaur toy, 20 pair of glasses, 21 apple, 22 banana, 23 frog, 24 snail, 25 butterfly. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S28 FULL B
Edit the S28 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S28 ICONS sheet. Every one goes to a NEW spot far from where it was in S28 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 magnet, 2 magnifying glass, 3 light bulb, 4 battery, 5 paper airplane, 6 globe, 7 telescope, 8 robot toy, 9 rubber duck, 10 alarm clock, 11 golden key, 12 pocket watch, 13 calculator, 14 safety goggles, 15 crystal, 16 compass, 17 ruler, 18 rocket model, 19 dinosaur toy, 20 pair of glasses, 21 apple, 22 banana, 23 frog, 24 snail, 25 butterfly. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S29 · Mucit atölyesi · klasör `sahne29`

1. mesaj:

```
S29 FULL
Scene brief: An inventor's workshop: workbenches covered with gears, springs and tools, half-built machines, pipes and valves on the walls, blueprints pinned up, a big window, copper lamps. Palette: copper, brass, steel blue, warm orange.
Hidden objects (25): 1 pocket watch, 2 wind-up key, 3 toy robot, 4 light bulb, 5 magnifying glass, 6 goggles, 7 rubber ball, 8 kite, 9 music box, 10 telescope, 11 compass, 12 toy airplane, 13 rubber duck, 14 teacup, 15 golden key, 16 umbrella, 17 top hat, 18 mechanical bird, 19 roller skate, 20 harmonica, 21 sunglasses, 22 teddy bear, 23 alarm clock, 24 crown, 25 yo-yo.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 pocket watch, 2 wind-up key, 3 toy robot, 4 light bulb, 5 magnifying glass, 6 goggles, 7 rubber ball, 8 kite, 9 music box, 10 telescope, 11 compass, 12 toy airplane, 13 rubber duck, 14 teacup, 15 golden key, 16 umbrella, 17 top hat, 18 mechanical bird, 19 roller skate, 20 harmonica, 21 sunglasses, 22 teddy bear, 23 alarm clock, 24 crown, 25 yo-yo.
```

2. mesaj:

```
S29 EMPTY
Edit the S29 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 pocket watch, 2 wind-up key, 3 toy robot, 4 light bulb, 5 magnifying glass, 6 goggles, 7 rubber ball, 8 kite, 9 music box, 10 telescope, 11 compass, 12 toy airplane, 13 rubber duck, 14 teacup, 15 golden key, 16 umbrella, 17 top hat, 18 mechanical bird, 19 roller skate, 20 harmonica, 21 sunglasses, 22 teddy bear, 23 alarm clock, 24 crown, 25 yo-yo. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S29 ICONS
An icon sheet, not a scene: the 25 hidden objects of S29 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 pocket watch, 2 wind-up key, 3 toy robot, 4 light bulb, 5 magnifying glass, 6 goggles, 7 rubber ball, 8 kite, 9 music box, 10 telescope, 11 compass, 12 toy airplane, 13 rubber duck, 14 teacup, 15 golden key, 16 umbrella, 17 top hat, 18 mechanical bird, 19 roller skate, 20 harmonica, 21 sunglasses, 22 teddy bear, 23 alarm clock, 24 crown, 25 yo-yo. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S29 FULL B
Edit the S29 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S29 ICONS sheet. Every one goes to a NEW spot far from where it was in S29 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 pocket watch, 2 wind-up key, 3 toy robot, 4 light bulb, 5 magnifying glass, 6 goggles, 7 rubber ball, 8 kite, 9 music box, 10 telescope, 11 compass, 12 toy airplane, 13 rubber duck, 14 teacup, 15 golden key, 16 umbrella, 17 top hat, 18 mechanical bird, 19 roller skate, 20 harmonica, 21 sunglasses, 22 teddy bear, 23 alarm clock, 24 crown, 25 yo-yo. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S30 · Dinozor fosili müzesi · klasör `sahne30`

1. mesaj:

```
S30 FULL
Scene brief: A dinosaur fossil museum hall: big skeletons on platforms, glass display cases of fossils and rocks, plants, velvet ropes, explorers' gear, a high window with daylight. Palette: sandstone beige, jungle green, sky blue, amber.
Hidden objects (25): 1 amber stone, 2 magnifying glass, 3 brush, 4 small shovel, 5 explorer hat, 6 compass, 7 fossil shell, 8 dinosaur egg, 9 toy dinosaur, 10 binoculars, 11 flashlight, 12 camera, 13 golden key, 14 pocket watch, 15 rubber duck, 16 teddy bear, 17 crown, 18 umbrella, 19 map, 20 pair of glasses, 21 feather, 22 butterfly, 23 snail, 24 harmonica, 25 kite.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 amber stone, 2 magnifying glass, 3 brush, 4 small shovel, 5 explorer hat, 6 compass, 7 fossil shell, 8 dinosaur egg, 9 toy dinosaur, 10 binoculars, 11 flashlight, 12 camera, 13 golden key, 14 pocket watch, 15 rubber duck, 16 teddy bear, 17 crown, 18 umbrella, 19 map, 20 pair of glasses, 21 feather, 22 butterfly, 23 snail, 24 harmonica, 25 kite.
```

2. mesaj:

```
S30 EMPTY
Edit the S30 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 amber stone, 2 magnifying glass, 3 brush, 4 small shovel, 5 explorer hat, 6 compass, 7 fossil shell, 8 dinosaur egg, 9 toy dinosaur, 10 binoculars, 11 flashlight, 12 camera, 13 golden key, 14 pocket watch, 15 rubber duck, 16 teddy bear, 17 crown, 18 umbrella, 19 map, 20 pair of glasses, 21 feather, 22 butterfly, 23 snail, 24 harmonica, 25 kite. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S30 ICONS
An icon sheet, not a scene: the 25 hidden objects of S30 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 amber stone, 2 magnifying glass, 3 brush, 4 small shovel, 5 explorer hat, 6 compass, 7 fossil shell, 8 dinosaur egg, 9 toy dinosaur, 10 binoculars, 11 flashlight, 12 camera, 13 golden key, 14 pocket watch, 15 rubber duck, 16 teddy bear, 17 crown, 18 umbrella, 19 map, 20 pair of glasses, 21 feather, 22 butterfly, 23 snail, 24 harmonica, 25 kite. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S30 FULL B
Edit the S30 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S30 ICONS sheet. Every one goes to a NEW spot far from where it was in S30 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 amber stone, 2 magnifying glass, 3 brush, 4 small shovel, 5 explorer hat, 6 compass, 7 fossil shell, 8 dinosaur egg, 9 toy dinosaur, 10 binoculars, 11 flashlight, 12 camera, 13 golden key, 14 pocket watch, 15 rubber duck, 16 teddy bear, 17 crown, 18 umbrella, 19 map, 20 pair of glasses, 21 feather, 22 butterfly, 23 snail, 24 harmonica, 25 kite. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S31 · Mısır mezar odası · klasör `sahne31`

1. mesaj:

```
S31 FULL
Scene brief: An ancient Egyptian tomb chamber: painted walls with figures and no writing, golden statues, a sarcophagus, treasure chests, jars, torches, sand on the floor. Palette: sand gold, lapis blue, turquoise, terracotta.
Hidden objects (25): 1 scarab, 2 golden ankh, 3 cat statue, 4 pharaoh mask, 5 crook staff, 6 papyrus scroll, 7 golden necklace, 8 eye amulet, 9 oil lamp, 10 hourglass, 11 compass, 12 flashlight, 13 explorer hat, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 rubber duck, 18 teddy bear, 19 camera, 20 crown, 21 pair of glasses, 22 snake figurine, 23 harp, 24 sandal, 25 feather.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 scarab, 2 golden ankh, 3 cat statue, 4 pharaoh mask, 5 crook staff, 6 papyrus scroll, 7 golden necklace, 8 eye amulet, 9 oil lamp, 10 hourglass, 11 compass, 12 flashlight, 13 explorer hat, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 rubber duck, 18 teddy bear, 19 camera, 20 crown, 21 pair of glasses, 22 snake figurine, 23 harp, 24 sandal, 25 feather.
```

2. mesaj:

```
S31 EMPTY
Edit the S31 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 scarab, 2 golden ankh, 3 cat statue, 4 pharaoh mask, 5 crook staff, 6 papyrus scroll, 7 golden necklace, 8 eye amulet, 9 oil lamp, 10 hourglass, 11 compass, 12 flashlight, 13 explorer hat, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 rubber duck, 18 teddy bear, 19 camera, 20 crown, 21 pair of glasses, 22 snake figurine, 23 harp, 24 sandal, 25 feather. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S31 ICONS
An icon sheet, not a scene: the 25 hidden objects of S31 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 scarab, 2 golden ankh, 3 cat statue, 4 pharaoh mask, 5 crook staff, 6 papyrus scroll, 7 golden necklace, 8 eye amulet, 9 oil lamp, 10 hourglass, 11 compass, 12 flashlight, 13 explorer hat, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 rubber duck, 18 teddy bear, 19 camera, 20 crown, 21 pair of glasses, 22 snake figurine, 23 harp, 24 sandal, 25 feather. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S31 FULL B
Edit the S31 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S31 ICONS sheet. Every one goes to a NEW spot far from where it was in S31 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 scarab, 2 golden ankh, 3 cat statue, 4 pharaoh mask, 5 crook staff, 6 papyrus scroll, 7 golden necklace, 8 eye amulet, 9 oil lamp, 10 hourglass, 11 compass, 12 flashlight, 13 explorer hat, 14 magnifying glass, 15 golden key, 16 pocket watch, 17 rubber duck, 18 teddy bear, 19 camera, 20 crown, 21 pair of glasses, 22 snake figurine, 23 harp, 24 sandal, 25 feather. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S32 · Ortaçağ kalesi hazine odası · klasör `sahne32`

1. mesaj:

```
S32 FULL
Scene brief: A medieval castle treasure room: stone walls with banners, heaps of gold coins, chests, suits of armor, shields and swords on the walls, candles, a throne. Palette: royal red, gold, stone grey, deep blue.
Hidden objects (25): 1 crown, 2 scepter, 3 goblet, 4 gold ring, 5 pearl necklace, 6 dragon figurine, 7 helmet, 8 horn, 9 key ring, 10 bell pull, 11 chess king, 12 hourglass, 13 quill, 14 map scroll, 15 lute, 16 rubber duck, 17 teddy bear, 18 pocket watch, 19 compass, 20 magnifying glass, 21 pair of glasses, 22 apple, 23 butterfly, 24 snail, 25 umbrella.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 crown, 2 scepter, 3 goblet, 4 gold ring, 5 pearl necklace, 6 dragon figurine, 7 helmet, 8 horn, 9 key ring, 10 bell pull, 11 chess king, 12 hourglass, 13 quill, 14 map scroll, 15 lute, 16 rubber duck, 17 teddy bear, 18 pocket watch, 19 compass, 20 magnifying glass, 21 pair of glasses, 22 apple, 23 butterfly, 24 snail, 25 umbrella.
```

2. mesaj:

```
S32 EMPTY
Edit the S32 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 crown, 2 scepter, 3 goblet, 4 gold ring, 5 pearl necklace, 6 dragon figurine, 7 helmet, 8 horn, 9 key ring, 10 bell pull, 11 chess king, 12 hourglass, 13 quill, 14 map scroll, 15 lute, 16 rubber duck, 17 teddy bear, 18 pocket watch, 19 compass, 20 magnifying glass, 21 pair of glasses, 22 apple, 23 butterfly, 24 snail, 25 umbrella. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S32 ICONS
An icon sheet, not a scene: the 25 hidden objects of S32 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 crown, 2 scepter, 3 goblet, 4 gold ring, 5 pearl necklace, 6 dragon figurine, 7 helmet, 8 horn, 9 key ring, 10 bell pull, 11 chess king, 12 hourglass, 13 quill, 14 map scroll, 15 lute, 16 rubber duck, 17 teddy bear, 18 pocket watch, 19 compass, 20 magnifying glass, 21 pair of glasses, 22 apple, 23 butterfly, 24 snail, 25 umbrella. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S32 FULL B
Edit the S32 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S32 ICONS sheet. Every one goes to a NEW spot far from where it was in S32 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 crown, 2 scepter, 3 goblet, 4 gold ring, 5 pearl necklace, 6 dragon figurine, 7 helmet, 8 horn, 9 key ring, 10 bell pull, 11 chess king, 12 hourglass, 13 quill, 14 map scroll, 15 lute, 16 rubber duck, 17 teddy bear, 18 pocket watch, 19 compass, 20 magnifying glass, 21 pair of glasses, 22 apple, 23 butterfly, 24 snail, 25 umbrella. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S33 · Cadı kulübesi · klasör `sahne33`

1. mesaj:

```
S33 FULL
Scene brief: A witch's cottage: a bubbling cauldron over a fire, shelves of potion bottles and jars, dried herbs, a broom, a spinning wheel, candles, a black cat on a stool, a round window with a moon. Palette: deep purple, potion green, pumpkin orange, candle gold.
Hidden objects (25): 1 witch hat, 2 broom, 3 black cat, 4 crystal ball, 5 spell book, 6 frog, 7 bat, 8 spider, 9 teacup, 10 skull, 11 pumpkin, 12 red mushroom, 13 owl, 14 magic wand, 15 golden key, 16 pocket watch, 17 raven, 18 toad, 19 apple, 20 hourglass, 21 rubber duck, 22 teddy bear, 23 crown, 24 snail, 25 bell.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 witch hat, 2 broom, 3 black cat, 4 crystal ball, 5 spell book, 6 frog, 7 bat, 8 spider, 9 teacup, 10 skull, 11 pumpkin, 12 red mushroom, 13 owl, 14 magic wand, 15 golden key, 16 pocket watch, 17 raven, 18 toad, 19 apple, 20 hourglass, 21 rubber duck, 22 teddy bear, 23 crown, 24 snail, 25 bell.
```

2. mesaj:

```
S33 EMPTY
Edit the S33 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 witch hat, 2 broom, 3 black cat, 4 crystal ball, 5 spell book, 6 frog, 7 bat, 8 spider, 9 teacup, 10 skull, 11 pumpkin, 12 red mushroom, 13 owl, 14 magic wand, 15 golden key, 16 pocket watch, 17 raven, 18 toad, 19 apple, 20 hourglass, 21 rubber duck, 22 teddy bear, 23 crown, 24 snail, 25 bell. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S33 ICONS
An icon sheet, not a scene: the 25 hidden objects of S33 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 witch hat, 2 broom, 3 black cat, 4 crystal ball, 5 spell book, 6 frog, 7 bat, 8 spider, 9 teacup, 10 skull, 11 pumpkin, 12 red mushroom, 13 owl, 14 magic wand, 15 golden key, 16 pocket watch, 17 raven, 18 toad, 19 apple, 20 hourglass, 21 rubber duck, 22 teddy bear, 23 crown, 24 snail, 25 bell. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S33 FULL B
Edit the S33 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S33 ICONS sheet. Every one goes to a NEW spot far from where it was in S33 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 witch hat, 2 broom, 3 black cat, 4 crystal ball, 5 spell book, 6 frog, 7 bat, 8 spider, 9 teacup, 10 skull, 11 pumpkin, 12 red mushroom, 13 owl, 14 magic wand, 15 golden key, 16 pocket watch, 17 raven, 18 toad, 19 apple, 20 hourglass, 21 rubber duck, 22 teddy bear, 23 crown, 24 snail, 25 bell. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S34 · Hayalet konak, ay ışığı · klasör `sahne34`

1. mesaj:

```
S34 FULL
Scene brief: A haunted mansion hall in moonlight: a grand staircase, dusty portraits, cobwebs, candelabras, an old piano, a grandfather clock, armchairs with sheets, moonlight through tall windows. Palette: moonlight blue, purple, ghostly green, candle gold.
Hidden objects (25): 1 pearl necklace, 2 skull, 3 top hat, 4 pocket watch, 5 raven, 6 music box, 7 bat, 8 spider, 9 golden key, 10 hand mirror, 11 quill, 12 teacup, 13 violin, 14 rubber duck, 15 teddy bear, 16 crown, 17 magnifying glass, 18 lantern, 19 black cat, 20 bell, 21 rose, 22 chess piece, 23 mask, 24 umbrella, 25 owl.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 pearl necklace, 2 skull, 3 top hat, 4 pocket watch, 5 raven, 6 music box, 7 bat, 8 spider, 9 golden key, 10 hand mirror, 11 quill, 12 teacup, 13 violin, 14 rubber duck, 15 teddy bear, 16 crown, 17 magnifying glass, 18 lantern, 19 black cat, 20 bell, 21 rose, 22 chess piece, 23 mask, 24 umbrella, 25 owl.
```

2. mesaj:

```
S34 EMPTY
Edit the S34 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 pearl necklace, 2 skull, 3 top hat, 4 pocket watch, 5 raven, 6 music box, 7 bat, 8 spider, 9 golden key, 10 hand mirror, 11 quill, 12 teacup, 13 violin, 14 rubber duck, 15 teddy bear, 16 crown, 17 magnifying glass, 18 lantern, 19 black cat, 20 bell, 21 rose, 22 chess piece, 23 mask, 24 umbrella, 25 owl. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S34 ICONS
An icon sheet, not a scene: the 25 hidden objects of S34 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 pearl necklace, 2 skull, 3 top hat, 4 pocket watch, 5 raven, 6 music box, 7 bat, 8 spider, 9 golden key, 10 hand mirror, 11 quill, 12 teacup, 13 violin, 14 rubber duck, 15 teddy bear, 16 crown, 17 magnifying glass, 18 lantern, 19 black cat, 20 bell, 21 rose, 22 chess piece, 23 mask, 24 umbrella, 25 owl. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S34 FULL B
Edit the S34 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S34 ICONS sheet. Every one goes to a NEW spot far from where it was in S34 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 pearl necklace, 2 skull, 3 top hat, 4 pocket watch, 5 raven, 6 music box, 7 bat, 8 spider, 9 golden key, 10 hand mirror, 11 quill, 12 teacup, 13 violin, 14 rubber duck, 15 teddy bear, 16 crown, 17 magnifying glass, 18 lantern, 19 black cat, 20 bell, 21 rose, 22 chess piece, 23 mask, 24 umbrella, 25 owl. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S35 · Kovboy kasabası salonu · klasör `sahne35`

1. mesaj:

```
S35 FULL
Scene brief: A cowboy town saloon: a long wooden bar, swinging doors, a piano, round tables with chairs, lanterns, wanted posters with only drawings, barrels, a staircase, desert light through the windows. Palette: dusty orange, wood brown, sky blue, brass.
Hidden objects (25): 1 cowboy hat, 2 sheriff star, 3 horseshoe, 4 lasso, 5 cowboy boot, 6 spur, 7 harmonica, 8 playing card, 9 pair of dice, 10 violin, 11 bandana, 12 cactus in a pot, 13 pocket watch, 14 golden key, 15 coffee pot, 16 banjo, 17 rubber duck, 18 teddy bear, 19 crown, 20 compass, 21 magnifying glass, 22 bell, 23 feather, 24 toy horse, 25 umbrella.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 cowboy hat, 2 sheriff star, 3 horseshoe, 4 lasso, 5 cowboy boot, 6 spur, 7 harmonica, 8 playing card, 9 pair of dice, 10 violin, 11 bandana, 12 cactus in a pot, 13 pocket watch, 14 golden key, 15 coffee pot, 16 banjo, 17 rubber duck, 18 teddy bear, 19 crown, 20 compass, 21 magnifying glass, 22 bell, 23 feather, 24 toy horse, 25 umbrella.
```

2. mesaj:

```
S35 EMPTY
Edit the S35 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 cowboy hat, 2 sheriff star, 3 horseshoe, 4 lasso, 5 cowboy boot, 6 spur, 7 harmonica, 8 playing card, 9 pair of dice, 10 violin, 11 bandana, 12 cactus in a pot, 13 pocket watch, 14 golden key, 15 coffee pot, 16 banjo, 17 rubber duck, 18 teddy bear, 19 crown, 20 compass, 21 magnifying glass, 22 bell, 23 feather, 24 toy horse, 25 umbrella. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S35 ICONS
An icon sheet, not a scene: the 25 hidden objects of S35 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 cowboy hat, 2 sheriff star, 3 horseshoe, 4 lasso, 5 cowboy boot, 6 spur, 7 harmonica, 8 playing card, 9 pair of dice, 10 violin, 11 bandana, 12 cactus in a pot, 13 pocket watch, 14 golden key, 15 coffee pot, 16 banjo, 17 rubber duck, 18 teddy bear, 19 crown, 20 compass, 21 magnifying glass, 22 bell, 23 feather, 24 toy horse, 25 umbrella. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S35 FULL B
Edit the S35 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S35 ICONS sheet. Every one goes to a NEW spot far from where it was in S35 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 cowboy hat, 2 sheriff star, 3 horseshoe, 4 lasso, 5 cowboy boot, 6 spur, 7 harmonica, 8 playing card, 9 pair of dice, 10 violin, 11 bandana, 12 cactus in a pot, 13 pocket watch, 14 golden key, 15 coffee pot, 16 banjo, 17 rubber duck, 18 teddy bear, 19 crown, 20 compass, 21 magnifying glass, 22 bell, 23 feather, 24 toy horse, 25 umbrella. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S36 · Tiyatro kulisi · klasör `sahne36`

1. mesaj:

```
S36 FULL
Scene brief: Backstage of a theater: costume racks, mirrors with light bulbs, painted sets, trunks, props, ropes and sandbags, a ladder, a spotlight, velvet curtains. Palette: velvet red, gold, black, warm spotlight yellow.
Hidden objects (25): 1 theater mask, 2 crown, 3 feather boa, 4 magic wand, 5 top hat, 6 fake mustache, 7 ballet shoe, 8 fan, 9 opera glasses, 10 rose, 11 makeup brush, 12 wig, 13 pocket watch, 14 golden key, 15 rubber duck, 16 teddy bear, 17 harmonica, 18 trumpet, 19 umbrella, 20 pearl necklace, 21 bell, 22 sword, 23 butterfly, 24 snail, 25 compass.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 theater mask, 2 crown, 3 feather boa, 4 magic wand, 5 top hat, 6 fake mustache, 7 ballet shoe, 8 fan, 9 opera glasses, 10 rose, 11 makeup brush, 12 wig, 13 pocket watch, 14 golden key, 15 rubber duck, 16 teddy bear, 17 harmonica, 18 trumpet, 19 umbrella, 20 pearl necklace, 21 bell, 22 sword, 23 butterfly, 24 snail, 25 compass.
```

2. mesaj:

```
S36 EMPTY
Edit the S36 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 theater mask, 2 crown, 3 feather boa, 4 magic wand, 5 top hat, 6 fake mustache, 7 ballet shoe, 8 fan, 9 opera glasses, 10 rose, 11 makeup brush, 12 wig, 13 pocket watch, 14 golden key, 15 rubber duck, 16 teddy bear, 17 harmonica, 18 trumpet, 19 umbrella, 20 pearl necklace, 21 bell, 22 sword, 23 butterfly, 24 snail, 25 compass. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S36 ICONS
An icon sheet, not a scene: the 25 hidden objects of S36 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 theater mask, 2 crown, 3 feather boa, 4 magic wand, 5 top hat, 6 fake mustache, 7 ballet shoe, 8 fan, 9 opera glasses, 10 rose, 11 makeup brush, 12 wig, 13 pocket watch, 14 golden key, 15 rubber duck, 16 teddy bear, 17 harmonica, 18 trumpet, 19 umbrella, 20 pearl necklace, 21 bell, 22 sword, 23 butterfly, 24 snail, 25 compass. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S36 FULL B
Edit the S36 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S36 ICONS sheet. Every one goes to a NEW spot far from where it was in S36 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 theater mask, 2 crown, 3 feather boa, 4 magic wand, 5 top hat, 6 fake mustache, 7 ballet shoe, 8 fan, 9 opera glasses, 10 rose, 11 makeup brush, 12 wig, 13 pocket watch, 14 golden key, 15 rubber duck, 16 teddy bear, 17 harmonica, 18 trumpet, 19 umbrella, 20 pearl necklace, 21 bell, 22 sword, 23 butterfly, 24 snail, 25 compass. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S37 · Film seti, uydurma kovboy filmi · klasör `sahne37`

1. mesaj:

```
S37 FULL
Scene brief: A film set for a made-up cowboy film: a painted desert backdrop, a fake wooden storefront, cameras on tripods, lights on stands, director's chairs, cables, prop barrels and hay. Palette: desert orange, sky blue, black equipment, warm light.
Hidden objects (25): 1 clapperboard, 2 film reel, 3 megaphone, 4 cowboy hat, 5 sheriff star, 6 horseshoe, 7 lasso, 8 toy horse, 9 cactus, 10 harmonica, 11 coffee mug, 12 headphones, 13 pair of sunglasses, 14 script folder, 15 rubber duck, 16 teddy bear, 17 golden key, 18 pocket watch, 19 crown, 20 umbrella, 21 camera, 22 kite, 23 compass, 24 snail, 25 butterfly.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 clapperboard, 2 film reel, 3 megaphone, 4 cowboy hat, 5 sheriff star, 6 horseshoe, 7 lasso, 8 toy horse, 9 cactus, 10 harmonica, 11 coffee mug, 12 headphones, 13 pair of sunglasses, 14 script folder, 15 rubber duck, 16 teddy bear, 17 golden key, 18 pocket watch, 19 crown, 20 umbrella, 21 camera, 22 kite, 23 compass, 24 snail, 25 butterfly.
```

2. mesaj:

```
S37 EMPTY
Edit the S37 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 clapperboard, 2 film reel, 3 megaphone, 4 cowboy hat, 5 sheriff star, 6 horseshoe, 7 lasso, 8 toy horse, 9 cactus, 10 harmonica, 11 coffee mug, 12 headphones, 13 pair of sunglasses, 14 script folder, 15 rubber duck, 16 teddy bear, 17 golden key, 18 pocket watch, 19 crown, 20 umbrella, 21 camera, 22 kite, 23 compass, 24 snail, 25 butterfly. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S37 ICONS
An icon sheet, not a scene: the 25 hidden objects of S37 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 clapperboard, 2 film reel, 3 megaphone, 4 cowboy hat, 5 sheriff star, 6 horseshoe, 7 lasso, 8 toy horse, 9 cactus, 10 harmonica, 11 coffee mug, 12 headphones, 13 pair of sunglasses, 14 script folder, 15 rubber duck, 16 teddy bear, 17 golden key, 18 pocket watch, 19 crown, 20 umbrella, 21 camera, 22 kite, 23 compass, 24 snail, 25 butterfly. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S37 FULL B
Edit the S37 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S37 ICONS sheet. Every one goes to a NEW spot far from where it was in S37 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 clapperboard, 2 film reel, 3 megaphone, 4 cowboy hat, 5 sheriff star, 6 horseshoe, 7 lasso, 8 toy horse, 9 cactus, 10 harmonica, 11 coffee mug, 12 headphones, 13 pair of sunglasses, 14 script folder, 15 rubber duck, 16 teddy bear, 17 golden key, 18 pocket watch, 19 crown, 20 umbrella, 21 camera, 22 kite, 23 compass, 24 snail, 25 butterfly. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S38 · Uydurma süper kahramanın gizli üssü · klasör `sahne38`

1. mesaj:

```
S38 FULL
Scene brief: The secret base of a made-up superhero: a cave with big screens, a workbench, gadgets on shelves, a parked hero car, glowing panels, a costume in a glass case with an invented emblem. Palette: dark steel blue, neon cyan, red, yellow.
Hidden objects (25): 1 mask, 2 cape, 3 gadget belt, 4 boomerang, 5 grappling hook, 6 walkie-talkie, 7 toy robot, 8 magnifying glass, 9 flashlight, 10 glowing crystal, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 crown, 16 headphones, 17 sunglasses, 18 compass, 19 light bulb, 20 trophy, 21 coffee mug, 22 pizza slice, 23 snail, 24 butterfly, 25 game controller.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 mask, 2 cape, 3 gadget belt, 4 boomerang, 5 grappling hook, 6 walkie-talkie, 7 toy robot, 8 magnifying glass, 9 flashlight, 10 glowing crystal, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 crown, 16 headphones, 17 sunglasses, 18 compass, 19 light bulb, 20 trophy, 21 coffee mug, 22 pizza slice, 23 snail, 24 butterfly, 25 game controller.
```

2. mesaj:

```
S38 EMPTY
Edit the S38 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 mask, 2 cape, 3 gadget belt, 4 boomerang, 5 grappling hook, 6 walkie-talkie, 7 toy robot, 8 magnifying glass, 9 flashlight, 10 glowing crystal, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 crown, 16 headphones, 17 sunglasses, 18 compass, 19 light bulb, 20 trophy, 21 coffee mug, 22 pizza slice, 23 snail, 24 butterfly, 25 game controller. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S38 ICONS
An icon sheet, not a scene: the 25 hidden objects of S38 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 mask, 2 cape, 3 gadget belt, 4 boomerang, 5 grappling hook, 6 walkie-talkie, 7 toy robot, 8 magnifying glass, 9 flashlight, 10 glowing crystal, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 crown, 16 headphones, 17 sunglasses, 18 compass, 19 light bulb, 20 trophy, 21 coffee mug, 22 pizza slice, 23 snail, 24 butterfly, 25 game controller. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S38 FULL B
Edit the S38 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S38 ICONS sheet. Every one goes to a NEW spot far from where it was in S38 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 mask, 2 cape, 3 gadget belt, 4 boomerang, 5 grappling hook, 6 walkie-talkie, 7 toy robot, 8 magnifying glass, 9 flashlight, 10 glowing crystal, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 crown, 16 headphones, 17 sunglasses, 18 compass, 19 light bulb, 20 trophy, 21 coffee mug, 22 pizza slice, 23 snail, 24 butterfly, 25 game controller. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S39 · Dedektif ofisi, yağmurlu gece · klasör `sahne39`

1. mesaj:

```
S39 FULL
Scene brief: A detective's office on a rainy night: a desk with a lamp, file cabinets, a map with pins and strings, a coat stand, a window with rain and city lights, stacks of papers, a typewriter. Palette: night blue, lamp yellow, brown leather, grey.
Hidden objects (25): 1 magnifying glass, 2 pipe, 3 fedora hat, 4 pocket watch, 5 golden key, 6 fingerprint card, 7 footprint cast, 8 camera, 9 notebook, 10 flashlight, 11 umbrella, 12 coffee cup, 13 chess piece, 14 typewriter key, 15 rubber duck, 16 teddy bear, 17 crown, 18 compass, 19 pair of glasses, 20 teacup, 21 cat, 22 snail, 23 butterfly, 24 harmonica, 25 wristwatch.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 magnifying glass, 2 pipe, 3 fedora hat, 4 pocket watch, 5 golden key, 6 fingerprint card, 7 footprint cast, 8 camera, 9 notebook, 10 flashlight, 11 umbrella, 12 coffee cup, 13 chess piece, 14 typewriter key, 15 rubber duck, 16 teddy bear, 17 crown, 18 compass, 19 pair of glasses, 20 teacup, 21 cat, 22 snail, 23 butterfly, 24 harmonica, 25 wristwatch.
```

2. mesaj:

```
S39 EMPTY
Edit the S39 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 magnifying glass, 2 pipe, 3 fedora hat, 4 pocket watch, 5 golden key, 6 fingerprint card, 7 footprint cast, 8 camera, 9 notebook, 10 flashlight, 11 umbrella, 12 coffee cup, 13 chess piece, 14 typewriter key, 15 rubber duck, 16 teddy bear, 17 crown, 18 compass, 19 pair of glasses, 20 teacup, 21 cat, 22 snail, 23 butterfly, 24 harmonica, 25 wristwatch. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S39 ICONS
An icon sheet, not a scene: the 25 hidden objects of S39 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 magnifying glass, 2 pipe, 3 fedora hat, 4 pocket watch, 5 golden key, 6 fingerprint card, 7 footprint cast, 8 camera, 9 notebook, 10 flashlight, 11 umbrella, 12 coffee cup, 13 chess piece, 14 typewriter key, 15 rubber duck, 16 teddy bear, 17 crown, 18 compass, 19 pair of glasses, 20 teacup, 21 cat, 22 snail, 23 butterfly, 24 harmonica, 25 wristwatch. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S39 FULL B
Edit the S39 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S39 ICONS sheet. Every one goes to a NEW spot far from where it was in S39 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 magnifying glass, 2 pipe, 3 fedora hat, 4 pocket watch, 5 golden key, 6 fingerprint card, 7 footprint cast, 8 camera, 9 notebook, 10 flashlight, 11 umbrella, 12 coffee cup, 13 chess piece, 14 typewriter key, 15 rubber duck, 16 teddy bear, 17 crown, 18 compass, 19 pair of glasses, 20 teacup, 21 cat, 22 snail, 23 butterfly, 24 harmonica, 25 wristwatch. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S40 · Sihirbaz gösteri sahnesi · klasör `sahne40`

1. mesaj:

```
S40 FULL
Scene brief: A magician's stage before the show: red curtains, a magic box, props tables, a spotlight, a big top hat on a stand, mirrors, ropes, playing cards on a table. Palette: deep red, gold, black, purple.
Hidden objects (25): 1 magic wand, 2 rabbit, 3 top hat, 4 white glove, 5 playing card, 6 dove, 7 pocket watch, 8 golden key, 9 crystal ball, 10 scarf of flags, 11 ring, 12 cane, 13 rubber duck, 14 teddy bear, 15 crown, 16 bell, 17 trumpet, 18 mask, 19 pair of dice, 20 harmonica, 21 umbrella, 22 butterfly, 23 snail, 24 compass, 25 coin.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 magic wand, 2 rabbit, 3 top hat, 4 white glove, 5 playing card, 6 dove, 7 pocket watch, 8 golden key, 9 crystal ball, 10 scarf of flags, 11 ring, 12 cane, 13 rubber duck, 14 teddy bear, 15 crown, 16 bell, 17 trumpet, 18 mask, 19 pair of dice, 20 harmonica, 21 umbrella, 22 butterfly, 23 snail, 24 compass, 25 coin.
```

2. mesaj:

```
S40 EMPTY
Edit the S40 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 magic wand, 2 rabbit, 3 top hat, 4 white glove, 5 playing card, 6 dove, 7 pocket watch, 8 golden key, 9 crystal ball, 10 scarf of flags, 11 ring, 12 cane, 13 rubber duck, 14 teddy bear, 15 crown, 16 bell, 17 trumpet, 18 mask, 19 pair of dice, 20 harmonica, 21 umbrella, 22 butterfly, 23 snail, 24 compass, 25 coin. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S40 ICONS
An icon sheet, not a scene: the 25 hidden objects of S40 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 magic wand, 2 rabbit, 3 top hat, 4 white glove, 5 playing card, 6 dove, 7 pocket watch, 8 golden key, 9 crystal ball, 10 scarf of flags, 11 ring, 12 cane, 13 rubber duck, 14 teddy bear, 15 crown, 16 bell, 17 trumpet, 18 mask, 19 pair of dice, 20 harmonica, 21 umbrella, 22 butterfly, 23 snail, 24 compass, 25 coin. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S40 FULL B
Edit the S40 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S40 ICONS sheet. Every one goes to a NEW spot far from where it was in S40 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 magic wand, 2 rabbit, 3 top hat, 4 white glove, 5 playing card, 6 dove, 7 pocket watch, 8 golden key, 9 crystal ball, 10 scarf of flags, 11 ring, 12 cane, 13 rubber duck, 14 teddy bear, 15 crown, 16 bell, 17 trumpet, 18 mask, 19 pair of dice, 20 harmonica, 21 umbrella, 22 butterfly, 23 snail, 24 compass, 25 coin. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S41 · Tavan arası · klasör `sahne41`

1. mesaj:

```
S41 FULL
Scene brief: A cozy attic under the roof: sloped beams, a round window, old trunks and suitcases, a dress form, a rocking horse, boxes, lamps, cobwebs, piles of books and blankets. Palette: dusty rose, warm wood, faded blue, golden light.
Hidden objects (25): 1 teddy bear, 2 paper crane, 3 music box, 4 old camera, 5 pocket watch, 6 golden key, 7 spinning top, 8 toy soldier, 9 harmonica, 10 yo-yo, 11 kite, 12 roller skate, 13 sneaker, 14 umbrella, 15 crown, 16 rubber duck, 17 magnifying glass, 18 compass, 19 teacup, 20 doll, 21 butterfly, 22 snail, 23 owl figurine, 24 globe, 25 bell.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 teddy bear, 2 paper crane, 3 music box, 4 old camera, 5 pocket watch, 6 golden key, 7 spinning top, 8 toy soldier, 9 harmonica, 10 yo-yo, 11 kite, 12 roller skate, 13 sneaker, 14 umbrella, 15 crown, 16 rubber duck, 17 magnifying glass, 18 compass, 19 teacup, 20 doll, 21 butterfly, 22 snail, 23 owl figurine, 24 globe, 25 bell.
```

2. mesaj:

```
S41 EMPTY
Edit the S41 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 teddy bear, 2 paper crane, 3 music box, 4 old camera, 5 pocket watch, 6 golden key, 7 spinning top, 8 toy soldier, 9 harmonica, 10 yo-yo, 11 kite, 12 roller skate, 13 sneaker, 14 umbrella, 15 crown, 16 rubber duck, 17 magnifying glass, 18 compass, 19 teacup, 20 doll, 21 butterfly, 22 snail, 23 owl figurine, 24 globe, 25 bell. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S41 ICONS
An icon sheet, not a scene: the 25 hidden objects of S41 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 teddy bear, 2 paper crane, 3 music box, 4 old camera, 5 pocket watch, 6 golden key, 7 spinning top, 8 toy soldier, 9 harmonica, 10 yo-yo, 11 kite, 12 roller skate, 13 sneaker, 14 umbrella, 15 crown, 16 rubber duck, 17 magnifying glass, 18 compass, 19 teacup, 20 doll, 21 butterfly, 22 snail, 23 owl figurine, 24 globe, 25 bell. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S41 FULL B
Edit the S41 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S41 ICONS sheet. Every one goes to a NEW spot far from where it was in S41 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 teddy bear, 2 paper crane, 3 music box, 4 old camera, 5 pocket watch, 6 golden key, 7 spinning top, 8 toy soldier, 9 harmonica, 10 yo-yo, 11 kite, 12 roller skate, 13 sneaker, 14 umbrella, 15 crown, 16 rubber duck, 17 magnifying glass, 18 compass, 19 teacup, 20 doll, 21 butterfly, 22 snail, 23 owl figurine, 24 globe, 25 bell. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S42 · Çocuk odası · klasör `sahne42`

1. mesaj:

```
S42 FULL
Scene brief: A child's bedroom: a bed with a patterned quilt, shelves of toys and books, a toy chest, posters of made-up animals, a rug, a desk with crayons, a window with curtains. Palette: sky blue, sunshine yellow, cherry red, grass green.
Hidden objects (25): 1 teddy bear, 2 toy rocket, 3 rubber duck, 4 toy dinosaur, 5 yo-yo, 6 alarm clock, 7 sneaker, 8 baseball, 9 kite, 10 toy car, 11 building block, 12 bow tie, 13 paper airplane, 14 toy drum, 15 flashlight, 16 crown, 17 golden key, 18 harmonica, 19 snail, 20 butterfly, 21 umbrella, 22 compass, 23 toy robot, 24 spinning top, 25 sock.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 teddy bear, 2 toy rocket, 3 rubber duck, 4 toy dinosaur, 5 yo-yo, 6 alarm clock, 7 sneaker, 8 baseball, 9 kite, 10 toy car, 11 building block, 12 bow tie, 13 paper airplane, 14 toy drum, 15 flashlight, 16 crown, 17 golden key, 18 harmonica, 19 snail, 20 butterfly, 21 umbrella, 22 compass, 23 toy robot, 24 spinning top, 25 sock.
```

2. mesaj:

```
S42 EMPTY
Edit the S42 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 teddy bear, 2 toy rocket, 3 rubber duck, 4 toy dinosaur, 5 yo-yo, 6 alarm clock, 7 sneaker, 8 baseball, 9 kite, 10 toy car, 11 building block, 12 bow tie, 13 paper airplane, 14 toy drum, 15 flashlight, 16 crown, 17 golden key, 18 harmonica, 19 snail, 20 butterfly, 21 umbrella, 22 compass, 23 toy robot, 24 spinning top, 25 sock. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S42 ICONS
An icon sheet, not a scene: the 25 hidden objects of S42 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 teddy bear, 2 toy rocket, 3 rubber duck, 4 toy dinosaur, 5 yo-yo, 6 alarm clock, 7 sneaker, 8 baseball, 9 kite, 10 toy car, 11 building block, 12 bow tie, 13 paper airplane, 14 toy drum, 15 flashlight, 16 crown, 17 golden key, 18 harmonica, 19 snail, 20 butterfly, 21 umbrella, 22 compass, 23 toy robot, 24 spinning top, 25 sock. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S42 FULL B
Edit the S42 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S42 ICONS sheet. Every one goes to a NEW spot far from where it was in S42 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 teddy bear, 2 toy rocket, 3 rubber duck, 4 toy dinosaur, 5 yo-yo, 6 alarm clock, 7 sneaker, 8 baseball, 9 kite, 10 toy car, 11 building block, 12 bow tie, 13 paper airplane, 14 toy drum, 15 flashlight, 16 crown, 17 golden key, 18 harmonica, 19 snail, 20 butterfly, 21 umbrella, 22 compass, 23 toy robot, 24 spinning top, 25 sock. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S43 · Garaj atölyesi · klasör `sahne43`

1. mesaj:

```
S43 FULL
Scene brief: A garage workshop: a car on a lift, workbenches, tool walls, tires, oil cans, a toolbox, shelves of parts, a bicycle, a radio, a big rolling door with sunlight. Palette: steel grey, red, yellow, oily black.
Hidden objects (25): 1 alarm clock, 2 tennis ball, 3 paper airplane, 4 oil can, 5 spark plug, 6 flashlight, 7 tape measure, 8 toy car, 9 rubber duck, 10 teddy bear, 11 golden key, 12 pocket watch, 13 baseball cap, 14 sunglasses, 15 harmonica, 16 crown, 17 compass, 18 kite, 19 sneaker, 20 bell, 21 umbrella, 22 snail, 23 butterfly, 24 coffee mug, 25 pair of dice.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 alarm clock, 2 tennis ball, 3 paper airplane, 4 oil can, 5 spark plug, 6 flashlight, 7 tape measure, 8 toy car, 9 rubber duck, 10 teddy bear, 11 golden key, 12 pocket watch, 13 baseball cap, 14 sunglasses, 15 harmonica, 16 crown, 17 compass, 18 kite, 19 sneaker, 20 bell, 21 umbrella, 22 snail, 23 butterfly, 24 coffee mug, 25 pair of dice.
```

2. mesaj:

```
S43 EMPTY
Edit the S43 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 alarm clock, 2 tennis ball, 3 paper airplane, 4 oil can, 5 spark plug, 6 flashlight, 7 tape measure, 8 toy car, 9 rubber duck, 10 teddy bear, 11 golden key, 12 pocket watch, 13 baseball cap, 14 sunglasses, 15 harmonica, 16 crown, 17 compass, 18 kite, 19 sneaker, 20 bell, 21 umbrella, 22 snail, 23 butterfly, 24 coffee mug, 25 pair of dice. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S43 ICONS
An icon sheet, not a scene: the 25 hidden objects of S43 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 alarm clock, 2 tennis ball, 3 paper airplane, 4 oil can, 5 spark plug, 6 flashlight, 7 tape measure, 8 toy car, 9 rubber duck, 10 teddy bear, 11 golden key, 12 pocket watch, 13 baseball cap, 14 sunglasses, 15 harmonica, 16 crown, 17 compass, 18 kite, 19 sneaker, 20 bell, 21 umbrella, 22 snail, 23 butterfly, 24 coffee mug, 25 pair of dice. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S43 FULL B
Edit the S43 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S43 ICONS sheet. Every one goes to a NEW spot far from where it was in S43 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 alarm clock, 2 tennis ball, 3 paper airplane, 4 oil can, 5 spark plug, 6 flashlight, 7 tape measure, 8 toy car, 9 rubber duck, 10 teddy bear, 11 golden key, 12 pocket watch, 13 baseball cap, 14 sunglasses, 15 harmonica, 16 crown, 17 compass, 18 kite, 19 sneaker, 20 bell, 21 umbrella, 22 snail, 23 butterfly, 24 coffee mug, 25 pair of dice. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S44 · Resim atölyesi · klasör `sahne44`

1. mesaj:

```
S44 FULL
Scene brief: A painter's studio: easels with canvases, paint tubes and brushes everywhere, a big window with daylight, a sofa with cushions, sculptures, jars of water, rolled papers, plants. Palette: bright paint colors on white, warm wood.
Hidden objects (25): 1 paint palette, 2 beret, 3 toy boat, 4 pencil, 5 eraser, 6 scissors, 7 glue bottle, 8 golden key, 9 pocket watch, 10 rubber duck, 11 teddy bear, 12 crown, 13 apple, 14 banana, 15 teacup, 16 pair of glasses, 17 harmonica, 18 kite, 19 umbrella, 20 snail, 21 butterfly, 22 sleeping cat, 23 compass, 24 magnifying glass, 25 bell.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 paint palette, 2 beret, 3 toy boat, 4 pencil, 5 eraser, 6 scissors, 7 glue bottle, 8 golden key, 9 pocket watch, 10 rubber duck, 11 teddy bear, 12 crown, 13 apple, 14 banana, 15 teacup, 16 pair of glasses, 17 harmonica, 18 kite, 19 umbrella, 20 snail, 21 butterfly, 22 sleeping cat, 23 compass, 24 magnifying glass, 25 bell.
```

2. mesaj:

```
S44 EMPTY
Edit the S44 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 paint palette, 2 beret, 3 toy boat, 4 pencil, 5 eraser, 6 scissors, 7 glue bottle, 8 golden key, 9 pocket watch, 10 rubber duck, 11 teddy bear, 12 crown, 13 apple, 14 banana, 15 teacup, 16 pair of glasses, 17 harmonica, 18 kite, 19 umbrella, 20 snail, 21 butterfly, 22 sleeping cat, 23 compass, 24 magnifying glass, 25 bell. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S44 ICONS
An icon sheet, not a scene: the 25 hidden objects of S44 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 paint palette, 2 beret, 3 toy boat, 4 pencil, 5 eraser, 6 scissors, 7 glue bottle, 8 golden key, 9 pocket watch, 10 rubber duck, 11 teddy bear, 12 crown, 13 apple, 14 banana, 15 teacup, 16 pair of glasses, 17 harmonica, 18 kite, 19 umbrella, 20 snail, 21 butterfly, 22 sleeping cat, 23 compass, 24 magnifying glass, 25 bell. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S44 FULL B
Edit the S44 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S44 ICONS sheet. Every one goes to a NEW spot far from where it was in S44 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 paint palette, 2 beret, 3 toy boat, 4 pencil, 5 eraser, 6 scissors, 7 glue bottle, 8 golden key, 9 pocket watch, 10 rubber duck, 11 teddy bear, 12 crown, 13 apple, 14 banana, 15 teacup, 16 pair of glasses, 17 harmonica, 18 kite, 19 umbrella, 20 snail, 21 butterfly, 22 sleeping cat, 23 compass, 24 magnifying glass, 25 bell. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S45 · Müzik aletleri dükkânı · klasör `sahne45`

1. mesaj:

```
S45 FULL
Scene brief: A music instrument shop: guitars on the walls, a grand piano, drums, violins in cases, brass horns on shelves, sheet music stands, amplifiers, a counter. Palette: polished wood, brass gold, deep red, black.
Hidden objects (25): 1 metronome, 2 tuning fork, 3 harmonica, 4 maracas, 5 tambourine, 6 triangle, 7 conductor's baton, 8 music box, 9 headphones, 10 microphone, 11 pocket watch, 12 golden key, 13 rubber duck, 14 teddy bear, 15 crown, 16 coffee mug, 17 sunglasses, 18 umbrella, 19 snail, 20 butterfly, 21 compass, 22 magnifying glass, 23 bell, 24 record, 25 kite.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 metronome, 2 tuning fork, 3 harmonica, 4 maracas, 5 tambourine, 6 triangle, 7 conductor's baton, 8 music box, 9 headphones, 10 microphone, 11 pocket watch, 12 golden key, 13 rubber duck, 14 teddy bear, 15 crown, 16 coffee mug, 17 sunglasses, 18 umbrella, 19 snail, 20 butterfly, 21 compass, 22 magnifying glass, 23 bell, 24 record, 25 kite.
```

2. mesaj:

```
S45 EMPTY
Edit the S45 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 metronome, 2 tuning fork, 3 harmonica, 4 maracas, 5 tambourine, 6 triangle, 7 conductor's baton, 8 music box, 9 headphones, 10 microphone, 11 pocket watch, 12 golden key, 13 rubber duck, 14 teddy bear, 15 crown, 16 coffee mug, 17 sunglasses, 18 umbrella, 19 snail, 20 butterfly, 21 compass, 22 magnifying glass, 23 bell, 24 record, 25 kite. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S45 ICONS
An icon sheet, not a scene: the 25 hidden objects of S45 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 metronome, 2 tuning fork, 3 harmonica, 4 maracas, 5 tambourine, 6 triangle, 7 conductor's baton, 8 music box, 9 headphones, 10 microphone, 11 pocket watch, 12 golden key, 13 rubber duck, 14 teddy bear, 15 crown, 16 coffee mug, 17 sunglasses, 18 umbrella, 19 snail, 20 butterfly, 21 compass, 22 magnifying glass, 23 bell, 24 record, 25 kite. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S45 FULL B
Edit the S45 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S45 ICONS sheet. Every one goes to a NEW spot far from where it was in S45 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 metronome, 2 tuning fork, 3 harmonica, 4 maracas, 5 tambourine, 6 triangle, 7 conductor's baton, 8 music box, 9 headphones, 10 microphone, 11 pocket watch, 12 golden key, 13 rubber duck, 14 teddy bear, 15 crown, 16 coffee mug, 17 sunglasses, 18 umbrella, 19 snail, 20 butterfly, 21 compass, 22 magnifying glass, 23 bell, 24 record, 25 kite. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S46 · Yılbaşı oyuncak atölyesi · klasör `sahne46`

1. mesaj:

```
S46 FULL
Scene brief: Santa's toy workshop at Christmas: workbenches full of half-made toys, wrapped presents, a big decorated tree, a fireplace with stockings, sacks of gifts, candy canes, snowy windows. Palette: Christmas red, pine green, gold, snowy white.
Hidden objects (25): 1 toy drum, 2 gingerbread man, 3 toy soldier, 4 snow globe, 5 jingle bell, 6 toy airplane, 7 nutcracker, 8 toy train, 9 teddy bear, 10 rocking horse, 11 star ornament, 12 mitten, 13 cookie, 14 mug of cocoa, 15 golden key, 16 pocket watch, 17 rubber duck, 18 crown, 19 compass, 20 harmonica, 21 reading glasses, 22 snowman figurine, 23 reindeer figurine, 24 elf hat, 25 pinecone.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 toy drum, 2 gingerbread man, 3 toy soldier, 4 snow globe, 5 jingle bell, 6 toy airplane, 7 nutcracker, 8 toy train, 9 teddy bear, 10 rocking horse, 11 star ornament, 12 mitten, 13 cookie, 14 mug of cocoa, 15 golden key, 16 pocket watch, 17 rubber duck, 18 crown, 19 compass, 20 harmonica, 21 reading glasses, 22 snowman figurine, 23 reindeer figurine, 24 elf hat, 25 pinecone.
```

2. mesaj:

```
S46 EMPTY
Edit the S46 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 toy drum, 2 gingerbread man, 3 toy soldier, 4 snow globe, 5 jingle bell, 6 toy airplane, 7 nutcracker, 8 toy train, 9 teddy bear, 10 rocking horse, 11 star ornament, 12 mitten, 13 cookie, 14 mug of cocoa, 15 golden key, 16 pocket watch, 17 rubber duck, 18 crown, 19 compass, 20 harmonica, 21 reading glasses, 22 snowman figurine, 23 reindeer figurine, 24 elf hat, 25 pinecone. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S46 ICONS
An icon sheet, not a scene: the 25 hidden objects of S46 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 toy drum, 2 gingerbread man, 3 toy soldier, 4 snow globe, 5 jingle bell, 6 toy airplane, 7 nutcracker, 8 toy train, 9 teddy bear, 10 rocking horse, 11 star ornament, 12 mitten, 13 cookie, 14 mug of cocoa, 15 golden key, 16 pocket watch, 17 rubber duck, 18 crown, 19 compass, 20 harmonica, 21 reading glasses, 22 snowman figurine, 23 reindeer figurine, 24 elf hat, 25 pinecone. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S46 FULL B
Edit the S46 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S46 ICONS sheet. Every one goes to a NEW spot far from where it was in S46 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 toy drum, 2 gingerbread man, 3 toy soldier, 4 snow globe, 5 jingle bell, 6 toy airplane, 7 nutcracker, 8 toy train, 9 teddy bear, 10 rocking horse, 11 star ornament, 12 mitten, 13 cookie, 14 mug of cocoa, 15 golden key, 16 pocket watch, 17 rubber duck, 18 crown, 19 compass, 20 harmonica, 21 reading glasses, 22 snowman figurine, 23 reindeer figurine, 24 elf hat, 25 pinecone. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S47 · Cadılar bayramı balkabağı tarlası · klasör `sahne47`

1. mesaj:

```
S47 FULL
Scene brief: A Halloween pumpkin patch at dusk: rows of pumpkins, a scarecrow, a wooden fence, a crooked tree, hay bales, lanterns, a cart, a purple sky with a big moon. Palette: pumpkin orange, purple, black, glowing yellow.
Hidden objects (25): 1 witch hat, 2 broom, 3 black cat, 4 bat, 5 spider, 6 skull, 7 candy corn, 8 lollipop, 9 ghost figurine, 10 owl, 11 crow, 12 harmonica, 13 magic wand, 14 golden key, 15 pocket watch, 16 rubber duck, 17 teddy bear, 18 crown, 19 compass, 20 apple, 21 cauldron, 22 candle, 23 mask, 24 bone, 25 snail.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 witch hat, 2 broom, 3 black cat, 4 bat, 5 spider, 6 skull, 7 candy corn, 8 lollipop, 9 ghost figurine, 10 owl, 11 crow, 12 harmonica, 13 magic wand, 14 golden key, 15 pocket watch, 16 rubber duck, 17 teddy bear, 18 crown, 19 compass, 20 apple, 21 cauldron, 22 candle, 23 mask, 24 bone, 25 snail.
```

2. mesaj:

```
S47 EMPTY
Edit the S47 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 witch hat, 2 broom, 3 black cat, 4 bat, 5 spider, 6 skull, 7 candy corn, 8 lollipop, 9 ghost figurine, 10 owl, 11 crow, 12 harmonica, 13 magic wand, 14 golden key, 15 pocket watch, 16 rubber duck, 17 teddy bear, 18 crown, 19 compass, 20 apple, 21 cauldron, 22 candle, 23 mask, 24 bone, 25 snail. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S47 ICONS
An icon sheet, not a scene: the 25 hidden objects of S47 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 witch hat, 2 broom, 3 black cat, 4 bat, 5 spider, 6 skull, 7 candy corn, 8 lollipop, 9 ghost figurine, 10 owl, 11 crow, 12 harmonica, 13 magic wand, 14 golden key, 15 pocket watch, 16 rubber duck, 17 teddy bear, 18 crown, 19 compass, 20 apple, 21 cauldron, 22 candle, 23 mask, 24 bone, 25 snail. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S47 FULL B
Edit the S47 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S47 ICONS sheet. Every one goes to a NEW spot far from where it was in S47 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 witch hat, 2 broom, 3 black cat, 4 bat, 5 spider, 6 skull, 7 candy corn, 8 lollipop, 9 ghost figurine, 10 owl, 11 crow, 12 harmonica, 13 magic wand, 14 golden key, 15 pocket watch, 16 rubber duck, 17 teddy bear, 18 crown, 19 compass, 20 apple, 21 cauldron, 22 candle, 23 mask, 24 bone, 25 snail. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S48 · Doğum günü partisi · klasör `sahne48`

1. mesaj:

```
S48 FULL
Scene brief: A birthday party in a garden: a table with a big cake, presents, balloons, streamers, party hats, a bouncy castle, lanterns, cupcakes, lemonade jugs. Palette: party pink, sky blue, sunny yellow, lime green.
Hidden objects (25): 1 party horn, 2 slice of watermelon, 3 jump rope, 4 butterfly net, 5 whistle, 6 teddy bear, 7 yo-yo, 8 kite, 9 rubber duck, 10 toy car, 11 crown, 12 golden key, 13 pocket watch, 14 sunglasses, 15 harmonica, 16 butterfly, 17 snail, 18 frog, 19 umbrella, 20 compass, 21 magnifying glass, 22 ice cream cone, 23 lollipop, 24 camera, 25 spinning top.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 party horn, 2 slice of watermelon, 3 jump rope, 4 butterfly net, 5 whistle, 6 teddy bear, 7 yo-yo, 8 kite, 9 rubber duck, 10 toy car, 11 crown, 12 golden key, 13 pocket watch, 14 sunglasses, 15 harmonica, 16 butterfly, 17 snail, 18 frog, 19 umbrella, 20 compass, 21 magnifying glass, 22 ice cream cone, 23 lollipop, 24 camera, 25 spinning top.
```

2. mesaj:

```
S48 EMPTY
Edit the S48 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 party horn, 2 slice of watermelon, 3 jump rope, 4 butterfly net, 5 whistle, 6 teddy bear, 7 yo-yo, 8 kite, 9 rubber duck, 10 toy car, 11 crown, 12 golden key, 13 pocket watch, 14 sunglasses, 15 harmonica, 16 butterfly, 17 snail, 18 frog, 19 umbrella, 20 compass, 21 magnifying glass, 22 ice cream cone, 23 lollipop, 24 camera, 25 spinning top. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S48 ICONS
An icon sheet, not a scene: the 25 hidden objects of S48 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 party horn, 2 slice of watermelon, 3 jump rope, 4 butterfly net, 5 whistle, 6 teddy bear, 7 yo-yo, 8 kite, 9 rubber duck, 10 toy car, 11 crown, 12 golden key, 13 pocket watch, 14 sunglasses, 15 harmonica, 16 butterfly, 17 snail, 18 frog, 19 umbrella, 20 compass, 21 magnifying glass, 22 ice cream cone, 23 lollipop, 24 camera, 25 spinning top. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S48 FULL B
Edit the S48 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S48 ICONS sheet. Every one goes to a NEW spot far from where it was in S48 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 party horn, 2 slice of watermelon, 3 jump rope, 4 butterfly net, 5 whistle, 6 teddy bear, 7 yo-yo, 8 kite, 9 rubber duck, 10 toy car, 11 crown, 12 golden key, 13 pocket watch, 14 sunglasses, 15 harmonica, 16 butterfly, 17 snail, 18 frog, 19 umbrella, 20 compass, 21 magnifying glass, 22 ice cream cone, 23 lollipop, 24 camera, 25 spinning top. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S49 · Tropik ada · klasör `sahne49`

1. mesaj:

```
S49 FULL
Scene brief: A tropical island beach: palm trees, white sand, a wooden hut, a hammock, a little boat, rocks, turquoise lagoon, flowers, a campfire, crates from a shipwreck. Palette: turquoise, sand white, palm green, hibiscus red.
Hidden objects (25): 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message bottle, 8 snorkel mask, 9 compass, 10 treasure map, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 straw hat, 16 sunglasses, 17 ukulele, 18 binoculars, 19 anchor, 20 spyglass, 21 sandal, 22 banana, 23 turtle, 24 frog, 25 umbrella.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message bottle, 8 snorkel mask, 9 compass, 10 treasure map, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 straw hat, 16 sunglasses, 17 ukulele, 18 binoculars, 19 anchor, 20 spyglass, 21 sandal, 22 banana, 23 turtle, 24 frog, 25 umbrella.
```

2. mesaj:

```
S49 EMPTY
Edit the S49 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message bottle, 8 snorkel mask, 9 compass, 10 treasure map, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 straw hat, 16 sunglasses, 17 ukulele, 18 binoculars, 19 anchor, 20 spyglass, 21 sandal, 22 banana, 23 turtle, 24 frog, 25 umbrella. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S49 ICONS
An icon sheet, not a scene: the 25 hidden objects of S49 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message bottle, 8 snorkel mask, 9 compass, 10 treasure map, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 straw hat, 16 sunglasses, 17 ukulele, 18 binoculars, 19 anchor, 20 spyglass, 21 sandal, 22 banana, 23 turtle, 24 frog, 25 umbrella. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S49 FULL B
Edit the S49 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S49 ICONS sheet. Every one goes to a NEW spot far from where it was in S49 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 coconut, 2 pineapple, 3 parrot, 4 crab, 5 starfish, 6 seashell, 7 message bottle, 8 snorkel mask, 9 compass, 10 treasure map, 11 golden key, 12 pocket watch, 13 rubber duck, 14 teddy bear, 15 straw hat, 16 sunglasses, 17 ukulele, 18 binoculars, 19 anchor, 20 spyglass, 21 sandal, 22 banana, 23 turtle, 24 frog, 25 umbrella. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

### S50 · Kapadokya balon sabahı · klasör `sahne50`

1. mesaj:

```
S50 FULL
Scene brief: A sunrise over a valley of fairy chimney rocks with many hot air balloons in the sky, cave houses with little windows, a terrace with cushions and carpets, pottery, lanterns. Palette: sunrise pink and orange, sky blue, warm stone beige.
Hidden objects (25): 1 teapot, 2 tea glass, 3 evil eye bead, 4 carpet slipper, 5 pottery jug, 6 lantern, 7 camera, 8 binoculars, 9 compass, 10 golden key, 11 pocket watch, 12 rubber duck, 13 teddy bear, 14 crown, 15 map, 16 sunglasses, 17 kite, 18 butterfly, 19 snail, 20 harmonica, 21 umbrella, 22 sleeping cat, 23 apricot, 24 hat, 25 paper airplane.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike).
Checklist, all 25 must be in the picture, once each: 1 teapot, 2 tea glass, 3 evil eye bead, 4 carpet slipper, 5 pottery jug, 6 lantern, 7 camera, 8 binoculars, 9 compass, 10 golden key, 11 pocket watch, 12 rubber duck, 13 teddy bear, 14 crown, 15 map, 16 sunglasses, 17 kite, 18 butterfly, 19 snail, 20 harmonica, 21 umbrella, 22 sleeping cat, 23 apricot, 24 hat, 25 paper airplane.
```

2. mesaj:

```
S50 EMPTY
Edit the S50 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 teapot, 2 tea glass, 3 evil eye bead, 4 carpet slipper, 5 pottery jug, 6 lantern, 7 camera, 8 binoculars, 9 compass, 10 golden key, 11 pocket watch, 12 rubber duck, 13 teddy bear, 14 crown, 15 map, 16 sunglasses, 17 kite, 18 butterfly, 19 snail, 20 harmonica, 21 umbrella, 22 sleeping cat, 23 apricot, 24 hat, 25 paper airplane. Fill each spot with what is behind it. Remove nothing else and change nothing else.
```

3. mesaj:

```
S50 ICONS
An icon sheet, not a scene: the 25 hidden objects of S50 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 teapot, 2 tea glass, 3 evil eye bead, 4 carpet slipper, 5 pottery jug, 6 lantern, 7 camera, 8 binoculars, 9 compass, 10 golden key, 11 pocket watch, 12 rubber duck, 13 teddy bear, 14 crown, 15 map, 16 sunglasses, 17 kite, 18 butterfly, 19 snail, 20 harmonica, 21 umbrella, 22 sleeping cat, 23 apricot, 24 hat, 25 paper airplane. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S50 FULL B
Edit the S50 EMPTY image, which has none of the objects: hide the same 25 objects in it again, each looking exactly as on the S50 ICONS sheet. Every one goes to a NEW spot far from where it was in S50 FULL: none stays at or near its old spot, and none appears twice (never both the old spot and a new one). New sizes where it fits. All 25 must be in the picture, once each, skip none: 1 teapot, 2 tea glass, 3 evil eye bead, 4 carpet slipper, 5 pottery jug, 6 lantern, 7 camera, 8 binoculars, 9 compass, 10 golden key, 11 pocket watch, 12 rubber duck, 13 teddy bear, 14 crown, 15 map, 16 sunglasses, 17 kite, 18 butterfly, 19 snail, 20 harmonica, 21 umbrella, 22 sleeping cat, 23 apricot, 24 hat, 25 paper airplane. Hide them with craft, never side by side, lit and shaded like the room. Keep the room, the camera, the size and every other thing exactly as in the EMPTY image.
```

Bir sahnenin dört görseli hazır olunca bana yazabilirsiniz.
