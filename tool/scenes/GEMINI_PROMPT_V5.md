# Gemini: yeni sahneler, iki ayrı nesne listesi (V5)

Bu dosya `tool/scenes/scene_plan.json` dosyasından `dart run tool/scenes/scene_plan.dart --write` ile üretilir. Nesneleri orada değiştirin, burada değil.

**V4.3'ten farkı:** İkinci çizim (FULL B) artık aynı 25 nesneyi değil, **25 yeni nesneyi** saklar. Böylece bir sahne tekrar geldiğinde oyuncu başka nesneler arar. Yeni nesnelerin ikonları için beşinci bir mesaj (ICONS B) var. Diğer kurallar V4.3 ile aynı.

**Görünüm:** Sahneler birbirine benzemesin diye her sahnenin kendi ışığı, ana renkleri ve kamera açısı var (FULL mesajındaki "Look" satırı). Art arda iki sahnede bunlar aynı olamaz; araç denetler.

**Nesne kuralları** (araç denetler): her listede 25 farklı nesne; A ve B ortak nesne içermez; bir listede aynı türden iki nesne olmaz; bir nesne en çok 3 sahnede geçer.

## Nasıl kullanılır

Her sahne için beş mesaj gönderin, her mesajda bir blok:

1. **`SNN FULL`:** Sahne, A listesindeki 25 nesne saklanarak çizilir.
2. **`SNN EMPTY`:** Aynı resimden nesneler silinir.
3. **`SNN ICONS`:** A listesinin nesneleri tek tek, macenta zemine.
4. **`SNN FULL B`:** Boş resme B listesindeki 25 **yeni** nesne saklanır.
5. **`SNN ICONS B`:** B listesinin nesneleri tek tek, macenta zemine.

Beş görseli gönderdiğiniz sırayla `images\sahneNN\` klasörüne kaydedin. Adlar önemli değil, sıra önemli.

Başlarken:
1. Gemini'de **yeni bir sohbet** açın ve görsel üreten en iyi modeli seçin.
2. Aşağıdaki **kurulum mesajını** gönderin. Gemini yalnızca "Ready" demeli.
3. Her 2 sahnede bir yeni sohbet açın ve kurulum mesajını yeniden gönderin (mesaj sayısı arttı).

**Çözünürlük:** Görseli "indir / tam boyut" ile kaydedin, ekran görüntüsü almayın. 1530 × 2720 civarı yeterli.

**FULL ve FULL B gelince bakın:**
- **Konu doğru mu?** Değilse: `This is not the place in the brief. Redraw SNN FULL as described.`
- **Nesneler var mı?** Çoğu yoksa: `Many listed objects are missing. Redraw it with all 25 objects hidden in the picture.`
- **Fazla mı belli?** `Hide the objects better: tuck some half behind other things, match their colors to what is around them, put some in shadow.`
- **Bir nesne iki kez mi?** En sık hata bu; her nesneyi sayın, kavanoz ve çerçevelerin içine de bakın. `There are two walnuts. Remove the one on the upper shelf, keep the other. Change nothing else.`
- **İki nesne birbirine değiyor ya da çok mu yakın?** Aynı rafta, basamakta ya da sandıkta iki nesne olmamalı. `The astrolabe is too close to the rolled carpet. Move the astrolabe to another place, far from every other hidden object. Change nothing else.`
- **Bir nesnenin üstünde yazı var mı?** `Remove the word on the honey pot: no letters or words on any hidden object. Change nothing else.`
- **Bir nesne dağınık mı?** Fazla parça ya da başka şeylere uzanan uzun ip, kablo varsa: `The tin can phone must be only two cans joined by one short string, in one place. Remove the extra can and the long strings. Change nothing else.`
- **FULL B'de A listesinden bir nesne mi var?** `Remove the teddy bear: it is not on this list. Change nothing else.` (Oyuncu o turda onu aramaz ama yine de kafa karıştırır.)
- **Renkler soluk mu?** `Make the colors vivid and saturated, like a polished mobile game.`
- **Yine kahverengi ahşap bir oda mı?** Sahnenin "Look" satırındaki ışık, renk ve açı tutmuyorsa: `Redraw SNN FULL with the Look of the scene: its light, its main colors and its camera. Brown wood must not fill the picture.`

**EMPTY gelince bakın:** Oda aynı oda mı, listedeki her nesne silinmiş mi? Tek bir nesne kalsa bile: `Edit the SNN FULL image instead: remove only the hidden objects, change nothing else.`

**ICONS ve ICONS B gelince bakın:** Zemin düz macenta mı, nesneler tek tek ve ayrı mı? Gemini yine bir sahne çizdiyse aynı bloğu tekrar gönderin.

**Telif hakkı:** Gerçek karakterler, gerçek film afişleri, markalar ve logolar kullanılmaz. Oyunda domuz yoktur.

## Kurulum mesajı (tamamını kopyalayın)

```
You are my illustrator for a mobile hidden-object game. For each scene I
send five commands, one per message, and you draw exactly one image per
command. NN is the scene number.

- "SNN FULL" (with a brief and a numbered list A of 25 objects): draw the
  scene with all 25 objects of list A HIDDEN in it.
- "SNN EMPTY": edit the SNN FULL image and remove the 25 objects.
- "SNN ICONS": draw each of the 25 list A objects alone on a flat magenta
  background, as a grid: an icon sheet, never a scene.
- "SNN FULL B" (with a numbered list B of 25 NEW objects): edit the SNN
  EMPTY image and hide the 25 list B objects in it.
- "SNN ICONS B": the icon sheet of the 25 list B objects, as in FULL B.

FULL SCENE RULES
Format: TALL VERTICAL PORTRAIT, 9:16, like a phone held upright; never
square or landscape. Highest resolution.
Colors: vivid, saturated, high-contrast, rich shadows, like a polished
casual mobile game; never sepia, faded, pastel or one brown tone.
Style: hand-painted 2D illustration, bold clean dark outlines, crisp.
Composition: the camera the scene's Look gives (else slightly above,
close in); the place fills the frame, densely packed with clutter that
fits the place.
Look: every scene has its own Look: light, main colors, camera. Follow
it over your habits, so no two scenes look alike. Brown wood never fills
a picture unless the Look's colors say so: walls, floors and furniture
take the scene's main colors.
No pigs anywhere: no pig, piglet, boar or piggy bank, not even in the
background or on a picture. No people, text, letters, numbers, logos or
watermark. No real brands, real characters or real posters: anything
like that is made up and has no readable text.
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

EMPTY RULES
An edit, never a new drawing: the SNN FULL image pixel for pixel, with
only the 25 objects removed and their spots filled with what would be
behind them. Every one of the 25 goes, the small and half-hidden ones
too. Before finishing, go down the list one by one and check each one
is gone; one left behind spoils the game. Same framing, colors and light; everything else unchanged.

FULL B RULES
An edit of the SNN EMPTY image, never a new drawing: the same room, the
same camera, the same clutter. Hide the 25 objects of list B in it, each
once, with the FULL SCENE RULES. List B objects are NEW: none of the list A
objects appears in FULL B. Add no clutter of the same kind as a list B
object. Keep them apart as in FULL: none touching another. Count each
one at the end: exactly 1, never two. Everything else unchanged.

ICONS RULES (ICONS and ICONS B)
Not a scene: no room, no floor, no furniture. Background one flat pure
magenta (#FF00FF) everywhere, no gradient, no shadows. The 25 objects of
the list, each looking exactly as in its picture (FULL for ICONS, FULL B
for ICONS B) but whole, upright and unobstructed, in a grid of 5 columns
and 5 rows in list order, left to right, top to bottom, with wide magenta
gaps so none touch. No text, numbers, labels or frames.

Do not draw anything now. If you understand, reply only with: Ready.
```

## Sahneler: S12–S21

| Sahne | Konu | Klasör |
|---|---|---|
| S12 | Eski kütüphane | `sahne12` |
| S13 | Büyücü kulesi | `sahne13` |
| S14 | Korsan limanı | `sahne14` |
| S15 | Gölde kamp alanı, akşam | `sahne15` |
| S16 | Oyuncakçı dükkânı | `sahne16` |
| S17 | Antikacı dükkânı | `sahne17` |
| S18 | Mahalle fırını | `sahne18` |
| S19 | Balıkçı iskelesi | `sahne19` |
| S20 | Eski tren garı | `sahne20` |
| S21 | Japon çay bahçesi | `sahne21` |

### S12 · Eski kütüphane · klasör `sahne12`

1. mesaj:

```
S12 FULL
Scene brief: An old wooden library: tall bookcases full of books, rolling ladders, reading tables with green lamps, armchairs, a fireplace, piles of books on the floor, a spiral staircase. Palette: walnut brown, emerald green, burgundy, warm lamp light.
Look: light: evening: warm lamplight and the glow of the fire. Main colors: walnut brown wood with emerald green and burgundy. Camera: eye level, looking up at the tall bookcases.
Hidden objects, list A (25): 1 feather quill, 2 ink bottle, 3 card catalog drawer, 4 small globe, 5 owl figurine, 6 candle snuffer, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 biscuit, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 folded paper boat, 25 pressed leaf.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 feather quill, 2 ink bottle, 3 card catalog drawer, 4 small globe, 5 owl figurine, 6 candle snuffer, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 biscuit, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 folded paper boat, 25 pressed leaf.
```

2. mesaj:

```
S12 EMPTY
Edit the S12 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 feather quill, 2 ink bottle, 3 card catalog drawer, 4 small globe, 5 owl figurine, 6 candle snuffer, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 biscuit, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 folded paper boat, 25 pressed leaf. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S12 ICONS
An icon sheet, not a scene: the 25 hidden objects of S12 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 feather quill, 2 ink bottle, 3 card catalog drawer, 4 small globe, 5 owl figurine, 6 candle snuffer, 7 brass telescope, 8 chess knight, 9 wax seal stamp, 10 rolled map, 11 letter opener, 12 desk bell, 13 glass paperweight, 14 sealed envelope, 15 biscuit, 16 tabby kitten, 17 knitted scarf, 18 slipper, 19 lion bookend, 20 candlestick, 21 pencil, 22 ribbon bookmark, 23 spectacles case, 24 folded paper boat, 25 pressed leaf. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S12 FULL B
Edit the S12 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 rubber stamp, 2 ink pad, 3 paper clip, 4 pencil sharpener, 5 pink eraser, 6 wooden ruler, 7 bookworm plush, 8 wooden pointer, 9 tape dispenser, 10 stapler, 11 hole punch, 12 cardigan, 13 knitting needles, 14 tin of buttons, 15 potted cactus, 16 basset hound, 17 crumpled paper ball, 18 dried rose, 19 butterfly specimen frame, 20 wooden reading stand, 21 toy theater, 22 porcelain bust, 23 lunch box, 24 woolen mitten, 25 wooden puzzle.
None of the list A objects of S12 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 rubber stamp, 2 ink pad, 3 paper clip, 4 pencil sharpener, 5 pink eraser, 6 wooden ruler, 7 bookworm plush, 8 wooden pointer, 9 tape dispenser, 10 stapler, 11 hole punch, 12 cardigan, 13 knitting needles, 14 tin of buttons, 15 potted cactus, 16 basset hound, 17 crumpled paper ball, 18 dried rose, 19 butterfly specimen frame, 20 wooden reading stand, 21 toy theater, 22 porcelain bust, 23 lunch box, 24 woolen mitten, 25 wooden puzzle.
```

5. mesaj:

```
S12 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S12 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 rubber stamp, 2 ink pad, 3 paper clip, 4 pencil sharpener, 5 pink eraser, 6 wooden ruler, 7 bookworm plush, 8 wooden pointer, 9 tape dispenser, 10 stapler, 11 hole punch, 12 cardigan, 13 knitting needles, 14 tin of buttons, 15 potted cactus, 16 basset hound, 17 crumpled paper ball, 18 dried rose, 19 butterfly specimen frame, 20 wooden reading stand, 21 toy theater, 22 porcelain bust, 23 lunch box, 24 woolen mitten, 25 wooden puzzle. Wide magenta gaps, no text, no floor, no shadows.
```


### S13 · Büyücü kulesi · klasör `sahne13`

1. mesaj:

```
S13 FULL
Scene brief: A wizard's tower room: shelves of potion bottles, glowing crystals, piles of old books, candles, a bubbling cauldron, star charts, a round window with the night sky, a curved staircase. Palette: deep purple, midnight blue, glowing green, candle gold.
Look: light: night: cold moonlight through the round window, potions and crystals glowing. Main colors: deep purple and midnight blue; wood only small and dark. Camera: slightly above, the round room curving around the viewer.
Hidden objects, list A (25): 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 magic lamp, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 glowing beetle, 24 unicorn horn, 25 sock.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 magic lamp, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 glowing beetle, 24 unicorn horn, 25 sock.
```

2. mesaj:

```
S13 EMPTY
Edit the S13 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 magic lamp, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 glowing beetle, 24 unicorn horn, 25 sock. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S13 ICONS
An icon sheet, not a scene: the 25 hidden objects of S13 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 magic wand, 2 wizard hat, 3 crystal ball, 4 rolled scroll, 5 owl, 6 toad, 7 dragon egg, 8 moon amulet, 9 mortar and pestle, 10 magic lamp, 11 phoenix feather, 12 silver goblet, 13 tiny dragon figurine, 14 star charm, 15 iron key, 16 bat, 17 mushroom, 18 spider, 19 leather pouch, 20 magic ring, 21 four-leaf clover, 22 tiny treasure chest, 23 glowing beetle, 24 unicorn horn, 25 sock. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S13 FULL B
Edit the S13 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 broomstick, 2 ladle, 3 black cat, 4 wizard staff, 5 rolled magic carpet, 6 horseshoe, 7 raven, 8 salamander, 9 rune stone, 10 golden harp, 11 goblin mask, 12 enchanted teapot, 13 magic boots, 14 folded cloak, 15 dragon scale, 16 star-shaped cookie, 17 mandrake root, 18 astrolabe, 19 magic beans, 20 patched pillow, 21 pocket sundial, 22 dream catcher, 23 gnome figurine, 24 spool of silver thread, 25 tiny wooden door.
None of the list A objects of S13 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 broomstick, 2 ladle, 3 black cat, 4 wizard staff, 5 rolled magic carpet, 6 horseshoe, 7 raven, 8 salamander, 9 rune stone, 10 golden harp, 11 goblin mask, 12 enchanted teapot, 13 magic boots, 14 folded cloak, 15 dragon scale, 16 star-shaped cookie, 17 mandrake root, 18 astrolabe, 19 magic beans, 20 patched pillow, 21 pocket sundial, 22 dream catcher, 23 gnome figurine, 24 spool of silver thread, 25 tiny wooden door.
```

5. mesaj:

```
S13 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S13 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 broomstick, 2 ladle, 3 black cat, 4 wizard staff, 5 rolled magic carpet, 6 horseshoe, 7 raven, 8 salamander, 9 rune stone, 10 golden harp, 11 goblin mask, 12 enchanted teapot, 13 magic boots, 14 folded cloak, 15 dragon scale, 16 star-shaped cookie, 17 mandrake root, 18 astrolabe, 19 magic beans, 20 patched pillow, 21 pocket sundial, 22 dream catcher, 23 gnome figurine, 24 spool of silver thread, 25 tiny wooden door. Wide magenta gaps, no text, no floor, no shadows.
```


### S14 · Korsan limanı · klasör `sahne14`

1. mesaj:

```
S14 FULL
Scene brief: A busy pirate harbor: wooden docks, moored ships with sails, barrels, crates, coils of rope, fishing nets, seagulls, lanterns on posts, a tavern front, water in the gaps. Palette: sea blue, weathered brown, sail white, sunset orange.
Look: light: bright late-afternoon sun, water sparkling. Main colors: sea blue and turquoise water and sky, white sails; wood only on the docks and hulls. Camera: outdoors, a high wide view over the docks and the water.
Hidden objects, list A (25): 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 powder horn, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 flying fish, 16 pirate earring, 17 oar, 18 seashell, 19 dice cup, 20 gold bracelet, 21 hook, 22 peg leg, 23 monkey, 24 banana, 25 sea turtle.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 powder horn, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 flying fish, 16 pirate earring, 17 oar, 18 seashell, 19 dice cup, 20 gold bracelet, 21 hook, 22 peg leg, 23 monkey, 24 banana, 25 sea turtle.
```

2. mesaj:

```
S14 EMPTY
Edit the S14 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 powder horn, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 flying fish, 16 pirate earring, 17 oar, 18 seashell, 19 dice cup, 20 gold bracelet, 21 hook, 22 peg leg, 23 monkey, 24 banana, 25 sea turtle. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S14 ICONS
An icon sheet, not a scene: the 25 hidden objects of S14 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 parrot, 2 tricorn hat, 3 eye patch, 4 spyglass, 5 treasure map, 6 powder horn, 7 anchor, 8 ship's wheel, 9 cannonball, 10 gold coin, 11 ship in a bottle, 12 cutlass, 13 black flag, 14 small treasure chest, 15 flying fish, 16 pirate earring, 17 oar, 18 seashell, 19 dice cup, 20 gold bracelet, 21 hook, 22 peg leg, 23 monkey, 24 banana, 25 sea turtle. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S14 FULL B
Edit the S14 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 bandana, 2 coconut, 3 pineapple, 4 brass button, 5 mop, 6 scrubbing brush, 7 harpoon, 8 sea biscuit, 9 eel, 10 stingray, 11 seal pup, 12 mermaid figurehead, 13 big ruby, 14 sextant, 15 fiddle, 16 pirate cat, 17 rolled hammock, 18 dried fish, 19 tin plate, 20 torch, 21 sand dollar, 22 coral branch, 23 pirate drum, 24 pocket knife, 25 cheese wedge.
None of the list A objects of S14 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 bandana, 2 coconut, 3 pineapple, 4 brass button, 5 mop, 6 scrubbing brush, 7 harpoon, 8 sea biscuit, 9 eel, 10 stingray, 11 seal pup, 12 mermaid figurehead, 13 big ruby, 14 sextant, 15 fiddle, 16 pirate cat, 17 rolled hammock, 18 dried fish, 19 tin plate, 20 torch, 21 sand dollar, 22 coral branch, 23 pirate drum, 24 pocket knife, 25 cheese wedge.
```

5. mesaj:

```
S14 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S14 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 bandana, 2 coconut, 3 pineapple, 4 brass button, 5 mop, 6 scrubbing brush, 7 harpoon, 8 sea biscuit, 9 eel, 10 stingray, 11 seal pup, 12 mermaid figurehead, 13 big ruby, 14 sextant, 15 fiddle, 16 pirate cat, 17 rolled hammock, 18 dried fish, 19 tin plate, 20 torch, 21 sand dollar, 22 coral branch, 23 pirate drum, 24 pocket knife, 25 cheese wedge. Wide magenta gaps, no text, no floor, no shadows.
```


### S15 · Gölde kamp alanı, akşam · klasör `sahne15`

1. mesaj:

```
S15 FULL
Scene brief: A lakeside forest camp at dusk: tents, a campfire with logs, backpacks, folding chairs, a canoe on the shore, pine trees, string lights, a picnic table, the lake reflecting the sky. Palette: deep teal, pine green, fire orange, purple dusk.
Look: light: dusk: purple and orange sky, campfire glow, string lights. Main colors: deep teal lake, pine green, purple sky. Camera: outdoors, eye level from the shore.
Hidden objects, list A (25): 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 walkie-talkie, 5 fishing hat, 6 beaver, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 tent peg, 18 granola bar, 19 fishing lure, 20 playing card, 21 mallard duck, 22 rabbit, 23 ukulele, 24 frisbee, 25 bug spray.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 walkie-talkie, 5 fishing hat, 6 beaver, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 tent peg, 18 granola bar, 19 fishing lure, 20 playing card, 21 mallard duck, 22 rabbit, 23 ukulele, 24 frisbee, 25 bug spray.
```

2. mesaj:

```
S15 EMPTY
Edit the S15 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 walkie-talkie, 5 fishing hat, 6 beaver, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 tent peg, 18 granola bar, 19 fishing lure, 20 playing card, 21 mallard duck, 22 rabbit, 23 ukulele, 24 frisbee, 25 bug spray. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S15 ICONS
An icon sheet, not a scene: the 25 hidden objects of S15 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 flashlight, 2 marshmallow on a stick, 3 tin mug, 4 walkie-talkie, 5 fishing hat, 6 beaver, 7 raccoon, 8 pinecone, 9 hedgehog, 10 hiking boot, 11 trail map, 12 kettle, 13 sleeping bag, 14 butterfly net, 15 corn cob, 16 dragonfly, 17 tent peg, 18 granola bar, 19 fishing lure, 20 playing card, 21 mallard duck, 22 rabbit, 23 ukulele, 24 frisbee, 25 bug spray. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S15 FULL B
Edit the S15 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 camping lantern, 2 hatchet, 3 canteen, 4 chipmunk, 5 moth, 6 firefly jar, 7 deer antler, 8 skunk, 9 fox, 10 woodpecker, 11 bowl of blueberries, 12 frying pan, 13 cooler box, 14 swim goggles, 15 life jacket, 16 fishing bobber, 17 water bottle, 18 pocket mirror, 19 guitar, 20 slingshot, 21 caterpillar, 22 first aid kit, 23 sunscreen tube, 24 wool beanie, 25 toothbrush.
None of the list A objects of S15 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 camping lantern, 2 hatchet, 3 canteen, 4 chipmunk, 5 moth, 6 firefly jar, 7 deer antler, 8 skunk, 9 fox, 10 woodpecker, 11 bowl of blueberries, 12 frying pan, 13 cooler box, 14 swim goggles, 15 life jacket, 16 fishing bobber, 17 water bottle, 18 pocket mirror, 19 guitar, 20 slingshot, 21 caterpillar, 22 first aid kit, 23 sunscreen tube, 24 wool beanie, 25 toothbrush.
```

5. mesaj:

```
S15 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S15 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 camping lantern, 2 hatchet, 3 canteen, 4 chipmunk, 5 moth, 6 firefly jar, 7 deer antler, 8 skunk, 9 fox, 10 woodpecker, 11 bowl of blueberries, 12 frying pan, 13 cooler box, 14 swim goggles, 15 life jacket, 16 fishing bobber, 17 water bottle, 18 pocket mirror, 19 guitar, 20 slingshot, 21 caterpillar, 22 first aid kit, 23 sunscreen tube, 24 wool beanie, 25 toothbrush. Wide magenta gaps, no text, no floor, no shadows.
```


### S16 · Oyuncakçı dükkânı · klasör `sahne16`

1. mesaj:

```
S16 FULL
Scene brief: A cheerful toy shop: shelves of boxed toys, dolls' houses, rocking horses, model trains on a track, hanging kites and planes, a counter with a cash box, balloons. Palette: red, royal blue, sunshine yellow, grass green.
Look: light: bright cheerful daylight, even and clear. Main colors: red, royal blue and sunshine yellow toys on painted white and sky-blue walls; no brown wood walls. Camera: slightly above, looking across the counter into the shop.
Hidden objects, list A (25): 1 plush giraffe, 2 marionette, 3 slinky spring, 4 jack-in-the-box, 5 toy tractor, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 plush octopus, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy ufo, 18 toy helicopter, 19 skipping rope, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 toy piano, 24 bubble wand, 25 dominoes.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 plush giraffe, 2 marionette, 3 slinky spring, 4 jack-in-the-box, 5 toy tractor, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 plush octopus, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy ufo, 18 toy helicopter, 19 skipping rope, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 toy piano, 24 bubble wand, 25 dominoes.
```

2. mesaj:

```
S16 EMPTY
Edit the S16 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 plush giraffe, 2 marionette, 3 slinky spring, 4 jack-in-the-box, 5 toy tractor, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 plush octopus, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy ufo, 18 toy helicopter, 19 skipping rope, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 toy piano, 24 bubble wand, 25 dominoes. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S16 ICONS
An icon sheet, not a scene: the 25 hidden objects of S16 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 plush giraffe, 2 marionette, 3 slinky spring, 4 jack-in-the-box, 5 toy tractor, 6 wind-up mouse, 7 marble, 8 toy soldier, 9 plush octopus, 10 jigsaw piece, 11 building block, 12 toy drum, 13 xylophone, 14 kaleidoscope, 15 hand puppet, 16 toy car, 17 toy ufo, 18 toy helicopter, 19 skipping rope, 20 rag doll, 21 toy sailboat, 22 toy trumpet, 23 toy piano, 24 bubble wand, 25 dominoes. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S16 FULL B
Edit the S16 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 toy fire truck, 2 toy castle, 3 nesting dolls, 4 toy telephone, 5 stacking rings, 6 finger paints, 7 toy shovel, 8 crayon box, 9 chalk, 10 play dough, 11 toy watering can, 12 plush penguin, 13 plush bunny, 14 pull-along duck, 15 kazoo, 16 toy tambourine, 17 princess tiara, 18 knight helmet, 19 puzzle cube, 20 balloon dog, 21 toy parachute, 22 toy boomerang, 23 toy microphone, 24 plush whale, 25 plush turtle.
None of the list A objects of S16 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 toy fire truck, 2 toy castle, 3 nesting dolls, 4 toy telephone, 5 stacking rings, 6 finger paints, 7 toy shovel, 8 crayon box, 9 chalk, 10 play dough, 11 toy watering can, 12 plush penguin, 13 plush bunny, 14 pull-along duck, 15 kazoo, 16 toy tambourine, 17 princess tiara, 18 knight helmet, 19 puzzle cube, 20 balloon dog, 21 toy parachute, 22 toy boomerang, 23 toy microphone, 24 plush whale, 25 plush turtle.
```

5. mesaj:

```
S16 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S16 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 toy fire truck, 2 toy castle, 3 nesting dolls, 4 toy telephone, 5 stacking rings, 6 finger paints, 7 toy shovel, 8 crayon box, 9 chalk, 10 play dough, 11 toy watering can, 12 plush penguin, 13 plush bunny, 14 pull-along duck, 15 kazoo, 16 toy tambourine, 17 princess tiara, 18 knight helmet, 19 puzzle cube, 20 balloon dog, 21 toy parachute, 22 toy boomerang, 23 toy microphone, 24 plush whale, 25 plush turtle. Wide magenta gaps, no text, no floor, no shadows.
```


### S17 · Antikacı dükkânı · klasör `sahne17`

1. mesaj:

```
S17 FULL
Scene brief: A dusty antique shop: grandfather clocks, old furniture, paintings in gold frames, shelves of porcelain, lamps with fringed shades, rugs, chests and trunks. Palette: deep green, burgundy, brass gold, dusty cream.
Look: light: dim and dusty: shafts of light through a window, dust in the air. Main colors: deep bottle-green walls, burgundy fabrics, brass gold; furniture dark, not orange-brown. Camera: eye level, down a narrow crowded aisle.
Hidden objects, list A (25): 1 silver thimble, 2 gramophone, 3 cameo brooch, 4 magic lantern projector, 5 porcelain doll, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 hat pin, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 velvet ring case, 19 tea caddy, 20 slide rule, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion statuette.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 silver thimble, 2 gramophone, 3 cameo brooch, 4 magic lantern projector, 5 porcelain doll, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 hat pin, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 velvet ring case, 19 tea caddy, 20 slide rule, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion statuette.
```

2. mesaj:

```
S17 EMPTY
Edit the S17 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 silver thimble, 2 gramophone, 3 cameo brooch, 4 magic lantern projector, 5 porcelain doll, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 hat pin, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 velvet ring case, 19 tea caddy, 20 slide rule, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion statuette. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S17 ICONS
An icon sheet, not a scene: the 25 hidden objects of S17 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 silver thimble, 2 gramophone, 3 cameo brooch, 4 magic lantern projector, 5 porcelain doll, 6 trinket box, 7 fountain pen, 8 skeleton key, 9 monocle, 10 bowler hat, 11 lace fan, 12 hat pin, 13 wind-up bird, 14 silver spoon, 15 carousel horse figurine, 16 rotary telephone, 17 chess queen, 18 velvet ring case, 19 tea caddy, 20 slide rule, 21 birdcage, 22 hand bell, 23 walking cane, 24 medal, 25 lion statuette. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S17 FULL B
Edit the S17 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 typewriter, 2 sewing machine, 3 silver tray, 4 crystal decanter, 5 carpet beater, 6 washboard, 7 flat iron, 8 coffee grinder, 9 darning egg, 10 porcelain bird, 11 leather suitcase, 12 top hat, 13 feather boa, 14 silver hairbrush, 15 shaving brush, 16 brass doorknocker, 17 telegraph key, 18 fringed cushion, 19 porcelain cat, 20 wooden duck decoy, 21 pewter mug, 22 fur stole, 23 enamel pin, 24 silver locket, 25 carved elephant.
None of the list A objects of S17 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 typewriter, 2 sewing machine, 3 silver tray, 4 crystal decanter, 5 carpet beater, 6 washboard, 7 flat iron, 8 coffee grinder, 9 darning egg, 10 porcelain bird, 11 leather suitcase, 12 top hat, 13 feather boa, 14 silver hairbrush, 15 shaving brush, 16 brass doorknocker, 17 telegraph key, 18 fringed cushion, 19 porcelain cat, 20 wooden duck decoy, 21 pewter mug, 22 fur stole, 23 enamel pin, 24 silver locket, 25 carved elephant.
```

5. mesaj:

```
S17 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S17 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 typewriter, 2 sewing machine, 3 silver tray, 4 crystal decanter, 5 carpet beater, 6 washboard, 7 flat iron, 8 coffee grinder, 9 darning egg, 10 porcelain bird, 11 leather suitcase, 12 top hat, 13 feather boa, 14 silver hairbrush, 15 shaving brush, 16 brass doorknocker, 17 telegraph key, 18 fringed cushion, 19 porcelain cat, 20 wooden duck decoy, 21 pewter mug, 22 fur stole, 23 enamel pin, 24 silver locket, 25 carved elephant. Wide magenta gaps, no text, no floor, no shadows.
```


### S18 · Mahalle fırını · klasör `sahne18`

1. mesaj:

```
S18 FULL
Scene brief: A neighborhood bakery early in the morning: a big oven, racks of bread and pastries, flour sacks, a counter with cakes, rolling pins, baskets, warm light through the window. Palette: golden crust brown, cream, cherry red, soft blue.
Look: light: early morning: blue dawn outside, warm oven glow inside. Main colors: cream and soft blue tiles with cherry red; brown only on the bread. Camera: slightly above, across the counter towards the oven.
Hidden objects, list A (25): 1 oven mitt, 2 whisk, 3 piping tube, 4 measuring spoon, 5 gingerbread man, 6 cookie cutter, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 vanilla pod, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 sparrow, 21 flour scoop, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 oven mitt, 2 whisk, 3 piping tube, 4 measuring spoon, 5 gingerbread man, 6 cookie cutter, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 vanilla pod, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 sparrow, 21 flour scoop, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan.
```

2. mesaj:

```
S18 EMPTY
Edit the S18 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 oven mitt, 2 whisk, 3 piping tube, 4 measuring spoon, 5 gingerbread man, 6 cookie cutter, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 vanilla pod, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 sparrow, 21 flour scoop, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S18 ICONS
An icon sheet, not a scene: the 25 hidden objects of S18 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 oven mitt, 2 whisk, 3 piping tube, 4 measuring spoon, 5 gingerbread man, 6 cookie cutter, 7 strawberry, 8 butter dish, 9 milk jug, 10 baker's hat, 11 spatula, 12 sugar bowl, 13 cinnamon stick, 14 wheat sheaf, 15 vanilla pod, 16 chocolate bar, 17 pastry brush, 18 kitchen timer, 19 shop bell, 20 sparrow, 21 flour scoop, 22 paper bag, 23 coffee cup, 24 sunflower, 25 dustpan. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S18 FULL B
Edit the S18 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 flour sifter, 2 pretzel, 3 apron, 4 broom, 5 cherry, 6 jam jar, 7 salt shaker, 8 teaspoon, 9 birthday candle, 10 sprinkles tin, 11 orange, 12 sugar cube box, 13 wooden peel, 14 grater, 15 mixing bowl, 16 hand mixer, 17 ice cream cone, 18 pear, 19 honey dipper, 20 waffle iron, 21 sugar tongs, 22 coffee bean bag, 23 thermometer, 24 dish towel, 25 flower vase.
None of the list A objects of S18 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 flour sifter, 2 pretzel, 3 apron, 4 broom, 5 cherry, 6 jam jar, 7 salt shaker, 8 teaspoon, 9 birthday candle, 10 sprinkles tin, 11 orange, 12 sugar cube box, 13 wooden peel, 14 grater, 15 mixing bowl, 16 hand mixer, 17 ice cream cone, 18 pear, 19 honey dipper, 20 waffle iron, 21 sugar tongs, 22 coffee bean bag, 23 thermometer, 24 dish towel, 25 flower vase.
```

5. mesaj:

```
S18 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S18 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 flour sifter, 2 pretzel, 3 apron, 4 broom, 5 cherry, 6 jam jar, 7 salt shaker, 8 teaspoon, 9 birthday candle, 10 sprinkles tin, 11 orange, 12 sugar cube box, 13 wooden peel, 14 grater, 15 mixing bowl, 16 hand mixer, 17 ice cream cone, 18 pear, 19 honey dipper, 20 waffle iron, 21 sugar tongs, 22 coffee bean bag, 23 thermometer, 24 dish towel, 25 flower vase. Wide magenta gaps, no text, no floor, no shadows.
```


### S19 · Balıkçı iskelesi · klasör `sahne19`

1. mesaj:

```
S19 FULL
Scene brief: A fishing pier and fish stall by the sea: wooden boardwalk, boats, crates of fish on ice, nets, buoys, rope coils, seagulls, a little lighthouse, sparkling water. Palette: ocean blue, white, coral red, sandy yellow.
Look: light: clear midday sun, bright and cool. Main colors: ocean blue and white with coral red; the boardwalk bleached silver-grey. Camera: outdoors, a high view along the pier.
Hidden objects, list A (25): 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 foghorn, 23 paddle, 24 bait bucket, 25 flip-flop.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 foghorn, 23 paddle, 24 bait bucket, 25 flip-flop.
```

2. mesaj:

```
S19 EMPTY
Edit the S19 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 foghorn, 23 paddle, 24 bait bucket, 25 flip-flop. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S19 ICONS
An icon sheet, not a scene: the 25 hidden objects of S19 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 fishing rod, 2 fishing hook, 3 tackle box, 4 crab, 5 lobster, 6 sea urchin, 7 octopus, 8 clam, 9 rain boot, 10 fisherman's hat, 11 oyster, 12 life ring, 13 thermos, 14 jellyfish, 15 sardine tin, 16 weighing scale, 17 ginger cat, 18 pelican, 19 seahorse, 20 shrimp, 21 message in a bottle, 22 foghorn, 23 paddle, 24 bait bucket, 25 flip-flop. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S19 FULL B
Edit the S19 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 lobster trap, 2 fillet knife, 3 raincoat, 4 flounder, 5 squid, 6 mussel, 7 cormorant, 8 fishing reel, 9 can of bait worms, 10 ice pick, 11 net mending needle, 12 rubber gloves, 13 mackerel, 14 sea otter, 15 kingfisher, 16 paper cone of fries, 17 paint can, 18 wrench, 19 flippers, 20 pearl, 21 terrier, 22 clam shovel, 23 weather vane, 24 ship's lantern, 25 seaweed bundle.
None of the list A objects of S19 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 lobster trap, 2 fillet knife, 3 raincoat, 4 flounder, 5 squid, 6 mussel, 7 cormorant, 8 fishing reel, 9 can of bait worms, 10 ice pick, 11 net mending needle, 12 rubber gloves, 13 mackerel, 14 sea otter, 15 kingfisher, 16 paper cone of fries, 17 paint can, 18 wrench, 19 flippers, 20 pearl, 21 terrier, 22 clam shovel, 23 weather vane, 24 ship's lantern, 25 seaweed bundle.
```

5. mesaj:

```
S19 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S19 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 lobster trap, 2 fillet knife, 3 raincoat, 4 flounder, 5 squid, 6 mussel, 7 cormorant, 8 fishing reel, 9 can of bait worms, 10 ice pick, 11 net mending needle, 12 rubber gloves, 13 mackerel, 14 sea otter, 15 kingfisher, 16 paper cone of fries, 17 paint can, 18 wrench, 19 flippers, 20 pearl, 21 terrier, 22 clam shovel, 23 weather vane, 24 ship's lantern, 25 seaweed bundle. Wide magenta gaps, no text, no floor, no shadows.
```


### S20 · Eski tren garı · klasör `sahne20`

1. mesaj:

```
S20 FULL
Scene brief: An old railway station: a steam train at the platform, iron pillars, a big station clock, benches, luggage carts piled with suitcases, a ticket window, hanging lamps, a newsstand. Palette: iron blue, brick red, brass, soft morning light.
Look: light: foggy morning: cool light through a glass roof, drifting steam. Main colors: iron blue-grey and brick red with brass details; no wooden room. Camera: eye level, a long view along the platform.
Hidden objects, list A (25): 1 train ticket, 2 conductor's cap, 3 railway lantern, 4 ticket punch, 5 rain cape, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 trilby hat, 23 lipstick, 24 souvenir plate, 25 travel pillow.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 train ticket, 2 conductor's cap, 3 railway lantern, 4 ticket punch, 5 rain cape, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 trilby hat, 23 lipstick, 24 souvenir plate, 25 travel pillow.
```

2. mesaj:

```
S20 EMPTY
Edit the S20 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 train ticket, 2 conductor's cap, 3 railway lantern, 4 ticket punch, 5 rain cape, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 trilby hat, 23 lipstick, 24 souvenir plate, 25 travel pillow. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S20 ICONS
An icon sheet, not a scene: the 25 hidden objects of S20 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 train ticket, 2 conductor's cap, 3 railway lantern, 4 ticket punch, 5 rain cape, 6 hat box, 7 bouquet of flowers, 8 signal flag, 9 pigeon, 10 sandwich, 11 glove, 12 bow tie, 13 postcard, 14 postage stamp, 15 saxophone, 16 dachshund, 17 oil can, 18 coal shovel, 19 luggage tag, 20 apple, 21 baby rattle, 22 trilby hat, 23 lipstick, 24 souvenir plate, 25 travel pillow. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S20 FULL B
Edit the S20 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 railway spike, 2 lump of coal, 3 stopwatch, 4 geranium pot, 5 cat carrier, 6 parcel box, 7 handbag, 8 earmuffs, 9 powder compact, 10 paper cup, 11 lollipop, 12 balloon, 13 tennis racket, 14 violin case, 15 drumsticks, 16 straw boater hat, 17 coin purse, 18 mailbag, 19 bunch of grapes, 20 plum, 21 candy bag, 22 pocket radio, 23 wristwatch, 24 beret, 25 dog bone.
None of the list A objects of S20 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 railway spike, 2 lump of coal, 3 stopwatch, 4 geranium pot, 5 cat carrier, 6 parcel box, 7 handbag, 8 earmuffs, 9 powder compact, 10 paper cup, 11 lollipop, 12 balloon, 13 tennis racket, 14 violin case, 15 drumsticks, 16 straw boater hat, 17 coin purse, 18 mailbag, 19 bunch of grapes, 20 plum, 21 candy bag, 22 pocket radio, 23 wristwatch, 24 beret, 25 dog bone.
```

5. mesaj:

```
S20 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S20 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 railway spike, 2 lump of coal, 3 stopwatch, 4 geranium pot, 5 cat carrier, 6 parcel box, 7 handbag, 8 earmuffs, 9 powder compact, 10 paper cup, 11 lollipop, 12 balloon, 13 tennis racket, 14 violin case, 15 drumsticks, 16 straw boater hat, 17 coin purse, 18 mailbag, 19 bunch of grapes, 20 plum, 21 candy bag, 22 pocket radio, 23 wristwatch, 24 beret, 25 dog bone. Wide magenta gaps, no text, no floor, no shadows.
```


### S21 · Japon çay bahçesi · klasör `sahne21`

1. mesaj:

```
S21 FULL
Scene brief: A Japanese tea garden: a wooden tea house with paper screens, a koi pond with a little red bridge, stone lanterns, bonsai trees, cherry blossoms, bamboo, low tables with tea sets. Palette: cherry pink, moss green, lacquer red, soft cream.
Look: light: spring afternoon: soft sun, petals in the air. Main colors: cherry pink and moss green with lacquer red; wood only on the tea house. Camera: outdoors, slightly above, across the koi pond.
Hidden objects, list A (25): 1 incense holder, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 cicada, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma figure, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll.
Tall vertical 9:16 portrait. Vivid saturated colors. Hide all 25 objects with craft in this exact place, never side by side.
Before drawing, choose a spot for each of the 25 objects; skip none. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 incense holder, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 cicada, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma figure, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll.
```

2. mesaj:

```
S21 EMPTY
Edit the S21 FULL image you just drew: remove every one of these 25 hidden objects, the small and half-hidden ones too, none left behind: 1 incense holder, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 cicada, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma figure, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll. Fill each spot with what is behind it. Remove nothing else and change nothing else. Before you finish, go down the list one by one and check each one is gone.
```

3. mesaj:

```
S21 ICONS
An icon sheet, not a scene: the 25 hidden objects of S21 FULL, each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 incense holder, 2 origami crane, 3 kokeshi doll, 4 lucky cat figurine, 5 wooden sandal, 6 paper parasol, 7 calligraphy brush, 8 wind chime, 9 cicada, 10 turtle, 11 rice ball, 12 chopsticks, 13 daruma figure, 14 kendama, 15 bento box, 16 tea whisk, 17 pruning scissors, 18 heron, 19 persimmon, 20 hand drum, 21 hairpin, 22 small bronze bell, 23 squirrel, 24 zen rake, 25 sushi roll. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
S21 FULL B
Edit the S21 EMPTY image, which has none of the list A objects: keep the room, the camera, the light, the colors, the size and every piece of clutter exactly as they are, and hide these 25 NEW objects in it, list B (25): 1 bamboo flute, 2 carp streamer, 3 temari ball, 4 tanuki figurine, 5 fox mask, 6 bamboo basket, 7 mochi, 8 shamisen, 9 wooden comb, 10 ink stone, 11 bamboo dragonfly toy, 12 goldfish in a bag, 13 bamboo shoot, 14 tea tin, 15 yuzu, 16 wooden sword, 17 samurai helmet, 18 water ladle, 19 bamboo cup, 20 rice paddle, 21 dango skewer, 22 omamori charm, 23 ginkgo leaf, 24 wooden bucket, 25 rain chain.
None of the list A objects of S21 FULL may appear. Hide the 25 with craft, never side by side, lit and shaded like the room, spread over the whole picture, a third easy, a third medium, a third hard. Keep every hidden object far from the others: none touching or overlapping another, never two on the same shelf, step, crate or seat, at least 1/10 of the picture's width apart. Each hidden object is one compact piece in one spot, with only the parts it needs (a tin can phone is two cans), and no long string, cord or rope reaching other things. Last step: look around each hidden object; if another hidden object is near it, move one of them away. No writing on any hidden object: no letters or words on a book, a jar, a box, a label or a sign. Exactly one of each: nothing else in the picture of the same kind as a hidden object (no second pair, no second copy, no look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or pile of the same fruit or nut, no row of the same bottles, no spare one on another shelf. Last step before you finish: count each listed object in the picture; every count must be exactly 1.
Checklist, all 25 must be in the picture, once each: 1 bamboo flute, 2 carp streamer, 3 temari ball, 4 tanuki figurine, 5 fox mask, 6 bamboo basket, 7 mochi, 8 shamisen, 9 wooden comb, 10 ink stone, 11 bamboo dragonfly toy, 12 goldfish in a bag, 13 bamboo shoot, 14 tea tin, 15 yuzu, 16 wooden sword, 17 samurai helmet, 18 water ladle, 19 bamboo cup, 20 rice paddle, 21 dango skewer, 22 omamori charm, 23 ginkgo leaf, 24 wooden bucket, 25 rain chain.
```

5. mesaj:

```
S21 ICONS B
An icon sheet, not a scene: the 25 hidden objects of S21 FULL B (list B), each alone, whole and upright, looking exactly as in that picture, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 bamboo flute, 2 carp streamer, 3 temari ball, 4 tanuki figurine, 5 fox mask, 6 bamboo basket, 7 mochi, 8 shamisen, 9 wooden comb, 10 ink stone, 11 bamboo dragonfly toy, 12 goldfish in a bag, 13 bamboo shoot, 14 tea tin, 15 yuzu, 16 wooden sword, 17 samurai helmet, 18 water ladle, 19 bamboo cup, 20 rice paddle, 21 dango skewer, 22 omamori charm, 23 ginkgo leaf, 24 wooden bucket, 25 rain chain. Wide magenta gaps, no text, no floor, no shadows.
```

