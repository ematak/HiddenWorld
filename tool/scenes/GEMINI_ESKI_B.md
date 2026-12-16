# Gemini: eski sahnelere yeni nesne listesi (B)

Bu dosya `tool/scenes/scene_plan.json` dosyasının "old" kısmından `dart run tool/scenes/scene_plan.dart --write` ile üretilir. Nesneleri orada değiştirin, burada değil.

Eski sahnelerin (S01–S11) ikinci çizimi bugün aynı 25 nesneyi başka yerlerde saklıyor. Burada her eski sahnenin **boş resmine** 25 **yeni** nesne saklanır; oyunun 3. ve 4. turunda oyuncu bu yeni nesneleri arar. Boş resim zaten var, bu yüzden her sahne için yalnızca **iki görsel** çizilir.

## Nasıl kullanılır

1. Gemini'de **yeni bir sohbet** açın ve görsel üreten en iyi modeli seçin.
2. Aşağıdaki **kurulum mesajını** gönderin. Gemini yalnızca "Ready" demeli.
3. Her sahne için iki mesaj gönderin:
   1. Sahnenin boş resmini yükleyin (`images\eski_bos\sNN_bos.jpg`) ve **aynı mesaja** `SNN FULL B` bloğunu yapıştırın. Çıkan resmi kaydedin.
   2. `SNN ICONS B` bloğunu gönderin. Çıkan ikon sayfasını kaydedin.
4. İki görseli bu sırayla (önce FULL B, sonra ICONS B) `images\deneme1` klasörüne kaydedin. Adlar önemli değil, sıra önemli. Birkaç sahneyi birlikte verebilirsiniz; hangi sahneler olduğunu yazmanız yeter.
5. Her 3 sahnede bir yeni sohbet açın ve kurulum mesajını yeniden gönderin.

**Çözünürlük:** Görseli "indir / tam boyut" ile kaydedin, ekran görüntüsü almayın.

**FULL B gelince bakın:**
- **Oda aynı oda mı?** En önemli kontrol bu. Oda, eşyalar, açı, ışık ve renkler yüklediğiniz resimle aynı olmalı; yalnızca nesneler eklenmiş olmalı. Değiştiyse: `You changed the room. Edit the picture I uploaded instead: keep everything exactly as it is, only add the 25 hidden objects. Redraw SNN FULL B.`
- **Nesneler var mı?** Çoğu yoksa: `Many listed objects are missing. Redraw it with all 25 objects hidden in the picture.`
- **Fazla mı belli?** `Hide the objects better: tuck some half behind other things, match their colors to what is around them, put some in shadow.`
- **Bir nesne iki kez mi?** En sık hata bu; her nesneyi sayın, kavanoz ve çerçevelerin içine de bakın. `There are two hazelnuts. Remove the one on the upper shelf, keep the other. Change nothing else.`
- **İki nesne birbirine değiyor ya da çok mu yakın?** Aynı rafta, basamakta ya da sandıkta iki nesne olmamalı. `The magnet is too close to the periscope. Move the magnet to another place, far from every other hidden object. Change nothing else.`
- **Bir nesnenin üstünde yazı var mı?** `Remove the word on the honey pot: no letters or words on any hidden object. Change nothing else.`
- **Bir nesne dağınık mı?** Fazla parça ya da başka şeylere uzanan uzun ip, kablo varsa: `The tin can phone must be only two cans joined by one short string, in one place. Remove the extra can and the long strings. Change nothing else.`
- **Sahnenin eski nesnelerinden biri mi var?** Bloğun "None of these old objects" kısmındaki bir nesne çizildiyse: `Remove the teddy bear: it is not on this list. Change nothing else.`

**ICONS B gelince bakın:** Zemin düz macenta mı, nesneler tek tek ve ayrı mı, sayı 25 mi? Gemini yine bir sahne çizdiyse aynı bloğu tekrar gönderin.

**Telif hakkı:** Gerçek karakterler, gerçek film afişleri, markalar ve logolar kullanılmaz. Oyunda domuz yoktur.

## Kurulum mesajı (tamamını kopyalayın)

```
You are my illustrator for a mobile hidden-object game. For each scene I
upload its EMPTY picture: a finished place with no hidden objects in it.
Then I send two commands, one per message, and you draw exactly one image
per command. NN is the scene number.

- "SNN FULL B" (sent with the uploaded EMPTY picture and a numbered list B
  of 25 objects): edit the uploaded picture and hide the 25 list B objects
  in it.
- "SNN ICONS B": draw each of the 25 list B objects alone on a flat magenta
  background, as a grid: an icon sheet, never a scene.

FULL B RULES
An edit of the uploaded picture, never a new drawing: the same place, the
same framing and size (tall vertical 9:16 portrait), the same camera,
colors, light and style, and every piece of clutter exactly where it is.
Only the hidden objects are added; nothing else changes.
The hidden objects are painted in the picture's own style: hand-painted
2D, bold clean dark outlines, vivid saturated colors.
No pigs anywhere: no pig, piglet, boar or piggy bank. No people, text,
letters, numbers, logos or watermark. No real brands or real characters.
Hidden objects, painted INTO the scene, never pasted on top:
- All 25, each EXACTLY ONCE, resting on or leaning against something.
- Same light as the scene, casting its own shadow.
- Hidden with craft, a mix: a third easy, a third medium, a third hard.
  Ways: colors close to the surroundings; partly behind other things
  with two thirds still visible; in shadow; lying on the side, tilted or
  upside down; squeezed between clutter of a similar size.
- Varied sizes: a few tiny (1/25 of the picture's width), most medium
  (1/14), a few larger (up to 1/8).
- Spread over the whole picture. Apart: no two hidden objects touch,
  overlap or stand side by side, and never two on the same shelf, step,
  crate or seat; keep at least 1/10 of the picture's width of plain
  scene between any two of them.
- Compact: each hidden object is one compact piece in one spot, with
  only the parts it needs (a tin can phone is two cans, not three), and
  no long string, cord, rope or chain reaching over other things.
- Neighbours: as a last step, look around each hidden object; if another
  hidden object is near it, move one of them far away.
- No writing: no letters or words on any hidden object, not on a book
  cover, a jar, a box, a label or a sign.
- Unique: nothing else in the picture is of the same kind as a hidden
  object, not even small, far away, on a poster or inside a jar, a box
  or a frame. The clutter never repeats a hidden object.
- Count: as the last step, count each listed object in the picture.
  Every count is exactly 1; paint out any extra copy. A second copy is
  the most common mistake: check twice.
- Complete: before drawing, pick a spot for every object of the list.
  An image missing even one of the 25 is wrong.
- Old objects: each command names objects the scene had before; none of
  them may appear.

ICONS B RULES
Not a scene: no room, no floor, no furniture. Background one flat pure
magenta (#FF00FF) everywhere, no gradient, no shadows. The 25 objects of
the list, each looking exactly as in its picture in FULL B
but whole, upright and unobstructed, in a grid of 5 columns
and 5 rows in list order, left to right, top to bottom, with wide magenta
gaps so none touch. No text, numbers, labels or frames.

Do not draw anything now. If you understand, reply only with: Ready.
```

## Sahneler, çizim sırasıyla

Sıra, en çok tekrar eden nesneleri olan sahneden başlar.

| Sıra | Sahne | Konu | Yüklenecek boş resim |
|---|---|---|---|
| 1 | S06 | Orman ağaç evi | `images\eski_bos\s06_bos.jpg` |
| 2 | S01 | Mahalle bakkalı | `images\eski_bos\s01_bos.jpg` |
| 3 | S07 | Şekerci dükkânı | `images\eski_bos\s07_bos.jpg` |
| 4 | S05 | Çizgi film stüdyosu (uydurma karakterler) | `images\eski_bos\s05_bos.jpg` |
| 5 | S04 | Sinema lobisi (uydurma afişler) | `images\eski_bos\s04_bos.jpg` |
| 6 | S08 | Batık gemi, su altı | `images\eski_bos\s08_bos.jpg` |
| 7 | S09 | Karlı dağ evi | `images\eski_bos\s09_bos.jpg` |
| 8 | S10 | Gün batımında çarşı | `images\eski_bos\s10_bos.jpg` |
| 9 | S03 | Plaj dükkânı ve kafe | `images\eski_bos\s03_bos.jpg` |
| 10 | S11 | Büyükannenin mutfağı | `images\eski_bos\s11_bos.jpg` |
| 11 | S02 | Manav | `images\eski_bos\s02_bos.jpg` |

### S06 · Orman ağaç evi · boş resim `s06_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S06 FULL B
The picture I uploaded is the empty picture of this place: a wooden treehouse high in a leafy forest: decks, rope bridge, hammock, barrels, crates, lanterns. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 chameleon, 2 bird nest, 3 chestnut, 4 periscope, 5 tin can phone, 6 comic book, 7 toolbox, 8 pulley, 9 ant farm, 10 bluebird, 11 stag beetle, 12 pencil case, 13 explorer hat, 14 backpack, 15 peanut butter jar, 16 cookie tin, 17 board game, 18 recorder, 19 bird feeder, 20 magnet, 21 honey pot, 22 hobby horse, 23 secret diary, 24 lemonade jug, 25 blackberry.
None of these old objects of this scene may appear: compass, binoculars, slingshot, harmonica, flashlight, toy airplane, teacup, alarm clock, paper boat, yo-yo, golden key, rubber duck, pair of glasses, magnifying glass, trumpet, baseball, single sneaker, paintbrush, closed umbrella, kite, frog, wooden owl figurine, teddy bear, pocket watch, crown.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 chameleon, 2 bird nest, 3 chestnut, 4 periscope, 5 tin can phone, 6 comic book, 7 toolbox, 8 pulley, 9 ant farm, 10 bluebird, 11 stag beetle, 12 pencil case, 13 explorer hat, 14 backpack, 15 peanut butter jar, 16 cookie tin, 17 board game, 18 recorder, 19 bird feeder, 20 magnet, 21 honey pot, 22 hobby horse, 23 secret diary, 24 lemonade jug, 25 blackberry.
```

2. mesaj:

```
S06 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S06 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 chameleon, 2 bird nest, 3 chestnut, 4 periscope, 5 tin can phone, 6 comic book, 7 toolbox, 8 pulley, 9 ant farm, 10 bluebird, 11 stag beetle, 12 pencil case, 13 explorer hat, 14 backpack, 15 peanut butter jar, 16 cookie tin, 17 board game, 18 recorder, 19 bird feeder, 20 magnet, 21 honey pot, 22 hobby horse, 23 secret diary, 24 lemonade jug, 25 blackberry. Wide magenta gaps, no text, no floor, no shadows.
```


### S01 · Mahalle bakkalı · boş resim `s01_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S01 FULL B
The picture I uploaded is the empty picture of this place: a neighborhood corner grocery shop: wooden shelves of jars, cans and bottles, sacks, baskets of bread and fruit, a counter with a scale. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 bar of soap, 2 toothpaste tube, 3 egg carton, 4 juice box, 5 price tag, 6 feather duster, 7 rubber band ball, 8 box of tissues, 9 battery, 10 chewing gum, 11 seed packet, 12 popsicle, 13 notepad, 14 calculator, 15 hand truck, 16 pickle jar, 17 newspaper, 18 wall calendar, 19 coffee tin, 20 wallet, 21 flyswatter, 22 paper towel roll, 23 dog leash, 24 cat food bowl, 25 keychain.
None of these old objects of this scene may appear: alarm clock, harmonica, toy race car, paper airplane, single red sneaker, yo-yo, magnifying glass, closed umbrella, paper crown, rubber duck, trumpet, compass, feather, roller skate, teddy bear, kite, baseball cap, pocket watch, light bulb, padlock, spinning top, snail, butterfly, pair of dice, golden key.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 bar of soap, 2 toothpaste tube, 3 egg carton, 4 juice box, 5 price tag, 6 feather duster, 7 rubber band ball, 8 box of tissues, 9 battery, 10 chewing gum, 11 seed packet, 12 popsicle, 13 notepad, 14 calculator, 15 hand truck, 16 pickle jar, 17 newspaper, 18 wall calendar, 19 coffee tin, 20 wallet, 21 flyswatter, 22 paper towel roll, 23 dog leash, 24 cat food bowl, 25 keychain.
```

2. mesaj:

```
S01 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S01 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 bar of soap, 2 toothpaste tube, 3 egg carton, 4 juice box, 5 price tag, 6 feather duster, 7 rubber band ball, 8 box of tissues, 9 battery, 10 chewing gum, 11 seed packet, 12 popsicle, 13 notepad, 14 calculator, 15 hand truck, 16 pickle jar, 17 newspaper, 18 wall calendar, 19 coffee tin, 20 wallet, 21 flyswatter, 22 paper towel roll, 23 dog leash, 24 cat food bowl, 25 keychain. Wide magenta gaps, no text, no floor, no shadows.
```


### S07 · Şekerci dükkânı · boş resim `s07_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S07 FULL B
The picture I uploaded is the empty picture of this place: a pastel candy shop: striped walls, shelves of candy jars and gift boxes, cakes in a glass counter, ribbon spools, a cash register. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 gingerbread house, 2 candy cane, 3 macaron, 4 chocolate egg, 5 caramel apple, 6 gumball machine, 7 heart pillow, 8 fortune cookie, 9 paper doily, 10 party hat, 11 confetti popper, 12 piñata, 13 poodle, 14 hair clip, 15 milkshake, 16 pancake stack, 17 swan figurine, 18 pacifier, 19 toy airship, 20 toy pram, 21 measuring cup, 22 cake topper, 23 cake slice, 24 cookie jar, 25 ice cream sundae.
None of these old objects of this scene may appear: teapot, golden spoon, toy carousel horse, music box, red balloon, silver bell, blue bow, paper crown, wind-up toy mouse, pocket watch, magnifying glass, key with a heart, spinning top, umbrella, rubber duck, toy train, yo-yo, ballet shoe, snow globe, alarm clock, teddy bear, butterfly, kite, harmonica, compass.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 gingerbread house, 2 candy cane, 3 macaron, 4 chocolate egg, 5 caramel apple, 6 gumball machine, 7 heart pillow, 8 fortune cookie, 9 paper doily, 10 party hat, 11 confetti popper, 12 piñata, 13 poodle, 14 hair clip, 15 milkshake, 16 pancake stack, 17 swan figurine, 18 pacifier, 19 toy airship, 20 toy pram, 21 measuring cup, 22 cake topper, 23 cake slice, 24 cookie jar, 25 ice cream sundae.
```

2. mesaj:

```
S07 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S07 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 gingerbread house, 2 candy cane, 3 macaron, 4 chocolate egg, 5 caramel apple, 6 gumball machine, 7 heart pillow, 8 fortune cookie, 9 paper doily, 10 party hat, 11 confetti popper, 12 piñata, 13 poodle, 14 hair clip, 15 milkshake, 16 pancake stack, 17 swan figurine, 18 pacifier, 19 toy airship, 20 toy pram, 21 measuring cup, 22 cake topper, 23 cake slice, 24 cookie jar, 25 ice cream sundae. Wide magenta gaps, no text, no floor, no shadows.
```


### S05 · Çizgi film stüdyosu (uydurma karakterler) · boş resim `s05_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S05 FULL B
The picture I uploaded is the empty picture of this place: a bright cartoon studio: drawing desks, a light table, pegboards of made-up character sketches, shelves of art supplies, a big window. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 paint palette, 2 flip book, 3 film canister, 4 joystick, 5 sticky notes, 6 push pin, 7 glue stick, 8 protractor, 9 soda can, 10 noodle cup, 11 goldfish bowl, 12 hamster, 13 plush monster, 14 hoodie, 15 scooter, 16 basketball, 17 boxing glove, 18 drawing tablet, 19 keyboard, 20 computer mouse, 21 lava lamp, 22 taco, 23 origami star, 24 sticker sheet, 25 highlighter.
None of these old objects of this scene may appear: coffee mug, rubber duck, headphones, alarm clock, cactus in a pot, single sneaker, paper crane, banana, donut, magnifying glass, golden trophy, camera, yo-yo, bow tie, slice of pizza, pair of glasses, toy rocket, snow globe, tape measure, baseball, kite, skateboard, light bulb, striped sock, golden key.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 paint palette, 2 flip book, 3 film canister, 4 joystick, 5 sticky notes, 6 push pin, 7 glue stick, 8 protractor, 9 soda can, 10 noodle cup, 11 goldfish bowl, 12 hamster, 13 plush monster, 14 hoodie, 15 scooter, 16 basketball, 17 boxing glove, 18 drawing tablet, 19 keyboard, 20 computer mouse, 21 lava lamp, 22 taco, 23 origami star, 24 sticker sheet, 25 highlighter.
```

2. mesaj:

```
S05 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S05 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 paint palette, 2 flip book, 3 film canister, 4 joystick, 5 sticky notes, 6 push pin, 7 glue stick, 8 protractor, 9 soda can, 10 noodle cup, 11 goldfish bowl, 12 hamster, 13 plush monster, 14 hoodie, 15 scooter, 16 basketball, 17 boxing glove, 18 drawing tablet, 19 keyboard, 20 computer mouse, 21 lava lamp, 22 taco, 23 origami star, 24 sticker sheet, 25 highlighter. Wide magenta gaps, no text, no floor, no shadows.
```


### S04 · Sinema lobisi (uydurma afişler) · boş resim `s04_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S04 FULL B
The picture I uploaded is the empty picture of this place: a grand old cinema lobby: red carpet, golden rope barriers, a ticket booth, a popcorn counter, made-up film posters, a chandelier. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 nachos, 2 director's chair, 3 spotlight, 4 autograph book, 5 feather headband, 6 cufflinks, 7 video tape, 8 alien figurine, 9 cowboy hat, 10 sheriff badge, 11 lasso, 12 astronaut helmet, 13 ticket roll, 14 licorice, 15 curly wig, 16 fake mustache, 17 makeup brush, 18 nail polish, 19 high heel, 20 ghost plush, 21 metronome, 22 conductor's baton, 23 sheet music, 24 rubber chicken, 25 cupcake.
None of these old objects of this scene may appear: clapperboard, film reel, top hat, bow tie, golden star trophy, megaphone, microphone, opera glasses, red rose, umbrella, pocket watch, magic wand, yo-yo, toy robot, toy dinosaur, lipstick, small handbag, golden key, teddy bear, camera, harmonica, feather fan, crown, theater mask, 3D glasses.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 nachos, 2 director's chair, 3 spotlight, 4 autograph book, 5 feather headband, 6 cufflinks, 7 video tape, 8 alien figurine, 9 cowboy hat, 10 sheriff badge, 11 lasso, 12 astronaut helmet, 13 ticket roll, 14 licorice, 15 curly wig, 16 fake mustache, 17 makeup brush, 18 nail polish, 19 high heel, 20 ghost plush, 21 metronome, 22 conductor's baton, 23 sheet music, 24 rubber chicken, 25 cupcake.
```

2. mesaj:

```
S04 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S04 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 nachos, 2 director's chair, 3 spotlight, 4 autograph book, 5 feather headband, 6 cufflinks, 7 video tape, 8 alien figurine, 9 cowboy hat, 10 sheriff badge, 11 lasso, 12 astronaut helmet, 13 ticket roll, 14 licorice, 15 curly wig, 16 fake mustache, 17 makeup brush, 18 nail polish, 19 high heel, 20 ghost plush, 21 metronome, 22 conductor's baton, 23 sheet music, 24 rubber chicken, 25 cupcake. Wide magenta gaps, no text, no floor, no shadows.
```


### S08 · Batık gemi, su altı · boş resim `s08_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S08 FULL B
The picture I uploaded is the empty picture of this place: a sunken ship deep underwater: broken planks, sand, coral and seaweed, treasure chests and spilled coins, portholes with light from above. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 angelfish, 2 clownfish, 3 pufferfish, 4 swordfish, 5 shark tooth, 6 nautilus shell, 7 hermit crab, 8 sea cucumber, 9 sponge, 10 fossil, 11 gold bar, 12 emerald, 13 jeweled egg, 14 oxygen tank, 15 mermaid comb, 16 sceptre, 17 porcelain vase, 18 clay amphora, 19 captain's logbook, 20 sea slug, 21 gold medallion, 22 candelabra, 23 golden mask, 24 copper pot, 25 lyre.
None of these old objects of this scene may appear: compass, old key, pearl in a clam, pirate hat, ship's bell, bag of gold coins, bottle with a message, trident, spyglass, anchor, crown, golden goblet, oil lantern, pocket watch, ring with a blue gem, seahorse, teacup, dagger, diving helmet, rolled map, sand dollar, rubber duck, boot, hourglass, starfish.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 angelfish, 2 clownfish, 3 pufferfish, 4 swordfish, 5 shark tooth, 6 nautilus shell, 7 hermit crab, 8 sea cucumber, 9 sponge, 10 fossil, 11 gold bar, 12 emerald, 13 jeweled egg, 14 oxygen tank, 15 mermaid comb, 16 sceptre, 17 porcelain vase, 18 clay amphora, 19 captain's logbook, 20 sea slug, 21 gold medallion, 22 candelabra, 23 golden mask, 24 copper pot, 25 lyre.
```

2. mesaj:

```
S08 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S08 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 angelfish, 2 clownfish, 3 pufferfish, 4 swordfish, 5 shark tooth, 6 nautilus shell, 7 hermit crab, 8 sea cucumber, 9 sponge, 10 fossil, 11 gold bar, 12 emerald, 13 jeweled egg, 14 oxygen tank, 15 mermaid comb, 16 sceptre, 17 porcelain vase, 18 clay amphora, 19 captain's logbook, 20 sea slug, 21 gold medallion, 22 candelabra, 23 golden mask, 24 copper pot, 25 lyre. Wide magenta gaps, no text, no floor, no shadows.
```


### S09 · Karlı dağ evi · boş resim `s09_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S09 FULL B
The picture I uploaded is the empty picture of this place: a cozy log cabin on a snowy mountain: stone fireplace with a fire, a plaid armchair, skis, shelves of books, a frosty window. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 snowshoe, 2 hot water bottle, 3 fireplace bellows, 4 snowflake ornament, 5 nutcracker, 6 polar bear plush, 7 husky puppy, 8 hockey stick, 9 snow shovel, 10 embroidery hoop, 11 fondue pot, 12 holly sprig, 13 bullfinch, 14 alpine horn, 15 carved bear, 16 barometer, 17 photo frame, 18 lip balm, 19 carabiner, 20 snow hare, 21 maple syrup, 22 knitted sweater, 23 snowboard, 24 banjo, 25 snow boot.
None of these old objects of this scene may appear: mitten, snow globe, pinecone, striped scarf, ice skate, wooden sled, teapot, cinnamon sticks, oil lantern, toy fox, woolly hat, copper kettle, compass, feather, brass bell, reading glasses, acorn, reindeer figurine, mug of hot chocolate, wooden spoon, orange, snowman figurine, harmonica, golden key, alarm clock.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 snowshoe, 2 hot water bottle, 3 fireplace bellows, 4 snowflake ornament, 5 nutcracker, 6 polar bear plush, 7 husky puppy, 8 hockey stick, 9 snow shovel, 10 embroidery hoop, 11 fondue pot, 12 holly sprig, 13 bullfinch, 14 alpine horn, 15 carved bear, 16 barometer, 17 photo frame, 18 lip balm, 19 carabiner, 20 snow hare, 21 maple syrup, 22 knitted sweater, 23 snowboard, 24 banjo, 25 snow boot.
```

2. mesaj:

```
S09 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S09 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 snowshoe, 2 hot water bottle, 3 fireplace bellows, 4 snowflake ornament, 5 nutcracker, 6 polar bear plush, 7 husky puppy, 8 hockey stick, 9 snow shovel, 10 embroidery hoop, 11 fondue pot, 12 holly sprig, 13 bullfinch, 14 alpine horn, 15 carved bear, 16 barometer, 17 photo frame, 18 lip balm, 19 carabiner, 20 snow hare, 21 maple syrup, 22 knitted sweater, 23 snowboard, 24 banjo, 25 snow boot. Wide magenta gaps, no text, no floor, no shadows.
```


### S10 · Gün batımında çarşı · boş resim `s10_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S10 FULL B
The picture I uploaded is the empty picture of this place: a bazaar street at sunset: stone arches, striped awnings, stacked carpets, sacks of spices, brass trays, clay pots, hanging lanterns. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 box of Turkish delight, 2 sesame bread ring, 3 fig, 4 apricot, 5 baklava, 6 worry beads, 7 ceramic tile, 8 lute, 9 darbuka, 10 donkey, 11 rooster, 12 carnation, 13 gold anklet, 14 marbled paper, 15 shadow puppet, 16 quince, 17 melon, 18 leather belt, 19 sandal, 20 backgammon board, 21 turquoise stone, 22 tea strainer, 23 canary, 24 tassel, 25 rosewater bottle.
None of these old objects of this scene may appear: tea glass, pomegranate, camel figurine, tambourine, silver bracelet, perfume bottle, brass scoop, lemon, sprig of mint, small purse, compass, magnifying glass, abacus, pocket watch, curved dagger, crown, pearl necklace, hand mirror, wooden flute, pair of dice, toy ship, red fez hat, evil eye bead, peacock feather, candle.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 box of Turkish delight, 2 sesame bread ring, 3 fig, 4 apricot, 5 baklava, 6 worry beads, 7 ceramic tile, 8 lute, 9 darbuka, 10 donkey, 11 rooster, 12 carnation, 13 gold anklet, 14 marbled paper, 15 shadow puppet, 16 quince, 17 melon, 18 leather belt, 19 sandal, 20 backgammon board, 21 turquoise stone, 22 tea strainer, 23 canary, 24 tassel, 25 rosewater bottle.
```

2. mesaj:

```
S10 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S10 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 box of Turkish delight, 2 sesame bread ring, 3 fig, 4 apricot, 5 baklava, 6 worry beads, 7 ceramic tile, 8 lute, 9 darbuka, 10 donkey, 11 rooster, 12 carnation, 13 gold anklet, 14 marbled paper, 15 shadow puppet, 16 quince, 17 melon, 18 leather belt, 19 sandal, 20 backgammon board, 21 turquoise stone, 22 tea strainer, 23 canary, 24 tassel, 25 rosewater bottle. Wide magenta gaps, no text, no floor, no shadows.
```


### S03 · Plaj dükkânı ve kafe · boş resim `s03_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S03 FULL B
The picture I uploaded is the empty picture of this place: a bamboo beach shop and cafe: shelves of towels and souvenirs, shells, surfboards, swim rings, a sea view through the door. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 sandcastle, 2 sun visor, 3 inflatable flamingo, 4 smoothie, 5 surf wax, 6 hula skirt, 7 dolphin figurine, 8 beach mat, 9 papaya, 10 tiki mask, 11 bongo drum, 12 maracas, 13 deck chair, 14 cotton candy, 15 hot dog, 16 volleyball, 17 water balloon, 18 aloe plant, 19 toucan, 20 gecko, 21 mango, 22 beach bag, 23 toy submarine, 24 lighthouse model, 25 glass float.
None of these old objects of this scene may appear: snorkel mask, pineapple, beach ball, heart-shaped sunglasses, sand bucket, toy spade, conch shell, ukulele, straw hat, instant camera, ice cream cone, single flip-flop, fish-shaped kite, bottle with a message, paper fan, whistle, sunscreen tube, starfish, binoculars, blank postcard, wooden toy turtle, crab, seagull figurine, small anchor, compass.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 sandcastle, 2 sun visor, 3 inflatable flamingo, 4 smoothie, 5 surf wax, 6 hula skirt, 7 dolphin figurine, 8 beach mat, 9 papaya, 10 tiki mask, 11 bongo drum, 12 maracas, 13 deck chair, 14 cotton candy, 15 hot dog, 16 volleyball, 17 water balloon, 18 aloe plant, 19 toucan, 20 gecko, 21 mango, 22 beach bag, 23 toy submarine, 24 lighthouse model, 25 glass float.
```

2. mesaj:

```
S03 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S03 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 sandcastle, 2 sun visor, 3 inflatable flamingo, 4 smoothie, 5 surf wax, 6 hula skirt, 7 dolphin figurine, 8 beach mat, 9 papaya, 10 tiki mask, 11 bongo drum, 12 maracas, 13 deck chair, 14 cotton candy, 15 hot dog, 16 volleyball, 17 water balloon, 18 aloe plant, 19 toucan, 20 gecko, 21 mango, 22 beach bag, 23 toy submarine, 24 lighthouse model, 25 glass float. Wide magenta gaps, no text, no floor, no shadows.
```


### S11 · Büyükannenin mutfağı · boş resim `s11_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S11 FULL B
The picture I uploaded is the empty picture of this place: grandmother's country kitchen: a black iron stove, a wooden dresser of plates, a checked tablecloth, a pie and bread, hanging herbs. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 potato masher, 2 colander, 3 butter churn, 4 pin cushion, 5 crochet hook, 6 photo album, 7 duckling, 8 pumpkin, 9 radish, 10 leek, 11 cabbage, 12 grapefruit, 13 almond, 14 rolling pin, 15 bread bin, 16 gravy boat, 17 jelly mold, 18 funnel, 19 can opener, 20 tea cosy, 21 trivet, 22 clothespin, 23 hair roller, 24 muffin, 25 jam tart.
None of these old objects of this scene may appear: ball of yarn, knitting needles, sleeping cat, reading glasses, egg whisk, star cookie cutter, egg timer, salt shaker, honey dipper, teapot, coffee grinder, oven mitt, thimble, wooden recipe box, lemon squeezer, walnut, carrot, milk bottle, cheese wedge, cherry, egg, kitchen scale, butterfly, toy mouse, old radio.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 potato masher, 2 colander, 3 butter churn, 4 pin cushion, 5 crochet hook, 6 photo album, 7 duckling, 8 pumpkin, 9 radish, 10 leek, 11 cabbage, 12 grapefruit, 13 almond, 14 rolling pin, 15 bread bin, 16 gravy boat, 17 jelly mold, 18 funnel, 19 can opener, 20 tea cosy, 21 trivet, 22 clothespin, 23 hair roller, 24 muffin, 25 jam tart.
```

2. mesaj:

```
S11 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S11 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 potato masher, 2 colander, 3 butter churn, 4 pin cushion, 5 crochet hook, 6 photo album, 7 duckling, 8 pumpkin, 9 radish, 10 leek, 11 cabbage, 12 grapefruit, 13 almond, 14 rolling pin, 15 bread bin, 16 gravy boat, 17 jelly mold, 18 funnel, 19 can opener, 20 tea cosy, 21 trivet, 22 clothespin, 23 hair roller, 24 muffin, 25 jam tart. Wide magenta gaps, no text, no floor, no shadows.
```


### S02 · Manav · boş resim `s02_bos.jpg`

1. mesaj (boş resmi de ekleyin):

```
S02 FULL B
The picture I uploaded is the empty picture of this place: an outdoor greengrocer stall: a striped awning, crates and baskets of vegetables and fruit, a hanging scale, chalkboards, cobblestones. Edit it: keep the place, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 artichoke, 2 dragon fruit, 3 kiwi, 4 watermelon slice, 5 garden hose, 6 wheelbarrow, 7 pitchfork, 8 rake, 9 scarecrow doll, 10 cash box, 11 pruning shears, 12 net bag, 13 robin, 14 tortoise, 15 bunch of tulips, 16 hen, 17 honeycomb, 18 hazelnut, 19 pepper grinder, 20 jar of olives, 21 clipboard, 22 dandelion, 23 pea pod, 24 folding stool, 25 bicycle pump.
None of these old objects of this scene may appear: frog, red rain boot, bicycle bell, straw hat, ladybug, wooden spoon, copper kettle, garden glove, pinwheel, birdhouse, old radio, accordion, scissors, hourglass, bee, lantern, paintbrush, sunglasses, garden trowel, cat figurine, hammer, teacup, ball of yarn, snail, whistle.
Hide the 25 with craft, never side by side, lit and shaded like the place, spread over the whole picture, a third easy, a third medium, a third hard. Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 artichoke, 2 dragon fruit, 3 kiwi, 4 watermelon slice, 5 garden hose, 6 wheelbarrow, 7 pitchfork, 8 rake, 9 scarecrow doll, 10 cash box, 11 pruning shears, 12 net bag, 13 robin, 14 tortoise, 15 bunch of tulips, 16 hen, 17 honeycomb, 18 hazelnut, 19 pepper grinder, 20 jar of olives, 21 clipboard, 22 dandelion, 23 pea pod, 24 folding stool, 25 bicycle pump.
```

2. mesaj:

```
S02 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S02 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 artichoke, 2 dragon fruit, 3 kiwi, 4 watermelon slice, 5 garden hose, 6 wheelbarrow, 7 pitchfork, 8 rake, 9 scarecrow doll, 10 cash box, 11 pruning shears, 12 net bag, 13 robin, 14 tortoise, 15 bunch of tulips, 16 hen, 17 honeycomb, 18 hazelnut, 19 pepper grinder, 20 jar of olives, 21 clipboard, 22 dandelion, 23 pea pod, 24 folding stool, 25 bicycle pump. Wide magenta gaps, no text, no floor, no shadows.
```

