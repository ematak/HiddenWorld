# DURUN: BU ESKİ PROMPT, KULLANMAYIN. Yenisi: T01_YENI_PROMPT.txt

# Gemini: tarihi yerler (V6)

Bu dosya `tool/scenes/history_plan.json` dosyasından `dart run tool/scenes/history_plan.dart --write` ile üretilir. Nesneleri orada değiştirin, burada değil.

**V5'ten farkı:** Görseller gerçekçi, fotoğrafa yakın; kontur çizgisi yok, her yer net. Her yer gerçek ve tanınır özellikleriyle çizilir. Nesneler zorluğa göre sıralı: 1-15 kolay, 16-21 orta, 22-25 gerçekten dikkat isteyen.

## Nasıl kullanılır

Her nokta için beş mesaj gönderin, her mesajda bir blok:

1. **`TNN FULL`:** Sahne, A listesindeki 25 nesne saklanarak çizilir.
2. **`TNN EMPTY`:** Aynı resimden nesneler silinir.
3. **`TNN ICONS`:** A listesinin nesneleri tek tek, macenta zemine.
4. **`TNN FULL B`:** Boş resme B listesindeki 25 yeni nesne saklanır.
5. **`TNN ICONS B`:** B listesinin nesneleri tek tek, macenta zemine.

Beş görseli gönderdiğiniz sırayla `images\deneme1\` klasörüne kaydedin; klasörde yalnızca o noktanın 5 görseli olsun. Adlar önemli değil, sıra önemli.

Başlarken:
1. Gemini'de **yeni bir sohbet** açın ve görsel üreten en iyi modeli seçin. Eski resimleri eklemeyin, eski sohbeti kullanmayın.
2. Aşağıdaki **kurulum mesajını** gönderin. Gemini yalnızca "Ready" demeli.
3. Her nokta için yeni sohbet açın ve kurulum mesajını yeniden gönderin.

**Çözünürlük:** Görseli "indir / tam boyut" ile kaydedin, ekran görüntüsü almayın. 1530 × 2720 civarı yeterli.

**FULL ve FULL B gelince bakın:**
- **Yer tanınıyor mu?** Değilse: `This does not look like the place in the brief. Redraw TNN FULL with its famous features as described.`
- **Çizim gibi mi, kontur çizgileri var mı?** `Redraw it realistic, close to a photograph: real materials and light, no outlines, no illustration look, sharp everywhere.`
- **Nesneler var mı?** Çoğu yoksa: `Many listed objects are missing. Redraw it with all 25 objects in the picture.`
- **Hepsi çok mu belli?** `Objects 16-21 are too easy: make them smaller, put them in shade or a quarter behind something. Objects 22-25 must need real attention: small, colors matching what is around them, half hidden. Change nothing else.`
- **Nesneler boş zeminde sergilenir gibi mi?** En önemli kontrol bu. Boş kaldırımda, boş bankta tek başına duruyorlarsa: `The objects are laid out for show on empty ground. Redraw TNN FULL: fill the space between the 25 places with the listed clutter, and keep every object in its given place.`
- **Kolay olanlar sırıtıyor mu?** Ortada, parlak, sahneye yapıştırılmış gibi duruyorsa: `The easy objects stand out too much: let them sit naturally in the scene, away from the center, in colors that belong there. Change nothing else.`
- **Zor olan hiç görünmüyor mu?** `The iron key is impossible to see: show a little more of it, the shape must be recognizable. Change nothing else.`
- **Bir nesne iki kez mi?** En sık hata bu; her nesneyi sayın. `There are two walnuts. Remove the one on the upper shelf, keep the other. Change nothing else.`
- **İki nesne çok mu yakın?** `The astrolabe is too close to the tray. Move the astrolabe far from every other hidden object. Change nothing else.`
- **Küçükler aynı kutuda mı?** Pusula, yüzük, fındık gibi küçükler çoğu zaman tek bölmeli kutuya konuyor. `The compass, the ring and the hazelnut are in the same tray. Leave only the compass there; move the others to two different places far apart. Change nothing else.`
- **Yazı var mı?** Nesnede, tabelada ya da duvar süslemesinde harf olmamalı: `Remove the letters on the sign: no writing anywhere, ornaments are patterns only. Change nothing else.`
- **İnsan var mı?** `Remove the people: the place is empty. Change nothing else.` (Heykeller kalabilir.)
- **FULL B'de A listesinden bir nesne mi var?** `Remove the teddy bear: it is not on this list. Change nothing else.`

**EMPTY gelince bakın:** Aynı yer mi, listedeki her nesne silinmiş mi? Tek bir nesne kalsa bile: `Edit the TNN FULL image instead: remove only the hidden objects, change nothing else.`

**ICONS ve ICONS B gelince bakın:** Zemin düz macenta mı, nesneler tek tek ve ayrı mı? Gemini yine bir sahne çizdiyse aynı bloğu tekrar gönderin.

**Kurallar:** Markalar, logolar, gerçek kişiler, dini semboller ve yazı yok. Oyunda domuz yoktur.

## Kurulum mesajı (tamamını kopyalayın)

```
You are my illustrator for a mobile hidden-object game set in real
historical places. For each scene I send five commands, one per message,
and you draw exactly one image per command. NN is the scene number.

- "TNN FULL" (with a brief, a layout of 25 places and a numbered list A
  of 25 objects, each with its own place): draw the scene with every
  object of list A hidden in its place.
- "TNN EMPTY": edit the TNN FULL image and remove the 25 objects.
- "TNN ICONS": draw each of the 25 list A objects alone on a flat magenta
  background, as a grid: an icon sheet, never a scene.
- "TNN FULL B" (with a numbered list B of 25 NEW objects, each with its
  place): edit the TNN EMPTY image and hide the 25 list B objects in it.
- "TNN ICONS B": the icon sheet of the 25 list B objects, as in FULL B.

FULL SCENE RULES
Format: TALL VERTICAL PORTRAIT, 9:16, like a phone held upright; never
square or landscape. Highest resolution.
Style: REALISTIC, close to a photograph: a detailed cinematic digital
matte painting, like a premium realistic hidden-object game. Real
materials and textures (worn stone, polished brass, aged wood, woven
wool), real natural light and soft real shadows, true proportions. No
outlines at all, no cartoon, no flat colors, no illustration look.
Sharp everywhere: no depth-of-field blur, no haze, no motion blur;
every corner is in focus, so small hidden things can still be found.
Colors: rich, warm and clear, natural; never gloomy, muddy, sepia or
washed out.
The place is real: draw exactly the place in the brief and keep its
famous, recognizable features true to life.
Clutter: a hidden-object scene, so the picture is DENSELY packed with
clutter that fits the place and its time, everywhere from edge to edge
in the lower two thirds: no wide empty floor, pavement, water or wall.
The clutter gives the hidden objects somewhere to hide. It is made only
of the kinds of things the command lists as clutter, nothing else.
Layout: the command gives five rows, back to front, of five places each,
left to right. Every place is a separate piece of furniture or a separate
pile, and all 25 are in the picture. Every place is crowded with clutter,
on it, under it and around it; no surface is bare. Only clutter fills the gaps between
them, never a hidden object.
The scene's Look (light, main colors, camera) comes first, so no two
scenes look alike.
Empty of people: no people anywhere (statues are fine). No animals
except a hidden object. No pigs at all: no pig, piglet, boar or piggy
bank. No writing anywhere: no letters, numbers, inscriptions,
calligraphy, signs, logos or watermark; ornaments are patterns only. No
religious symbols or books. No modern things (cars, phones, plastic)
unless the brief has them.
Hidden objects, painted INTO the scene, never pasted on top:
- All 25, each EXACTLY ONCE, resting on or leaning against something,
  in the scene's light, casting its own shadow, in the scene's style.
- HIDDEN, never displayed: no hidden object stands alone on open
  ground, an empty bench, an empty step or an empty surface. Each one
  sits among clutter of a similar size and similar colors, so the eye
  has to pick it out. Seen from afar, the picture looks like one busy
  place, not like objects laid out for show.
- Difficulty by list number:
  1-15 EASY: found by a careful look, but never on display: sitting
    naturally where such a thing would be, normal size, away from the
    center of attention, in colors that belong to the scene; never
    glowing, never the brightest thing around.
  16-21 MEDIUM: smaller, or in shade, or a quarter behind
    something, or lying on the side.
  22-25 HARD: need real attention: small (about 1/25 of the
    picture's width), colors close to what is around them, or half
    behind something, among clutter of a similar size. The shape is
    still recognizable to a player who knows what to look for.
- ONE OBJECT PER PLACE, the most important rule: each hidden object is
  exactly where its line says, and each of the 25 places holds exactly
  one hidden object. Never two on the same table, shelf, tray, crate,
  bench or seat, even when both are tiny. Never gather small objects
  (coins, rings, marbles, nuts) in one tray or box. At least 1/8 of the
  picture's width lies between any two hidden objects.
- Compact: each hidden object is one compact piece in one spot, with
  only the parts it needs, and no long string, cord, rope or chain
  reaching over other things.
- Neighbours: as a last step, look around each hidden object; if another
  hidden object is near it, one of them is in the wrong place: put it
  back in its own place.
- No writing on any hidden object.
- Unique: nothing else in the picture is of the same kind as a hidden
  object, not even small, far away or inside a jar, a box or a frame.
  The clutter never repeats a hidden object.
- Count: as the last step, count each listed object in the picture.
  Every count is exactly 1; paint out any extra copy.
- Complete: before drawing, go through the 25 lines and set each object
  in its place. An image missing even one of the 25 is wrong.

EMPTY RULES
An edit, never a new drawing: the TNN FULL image pixel for pixel, with
only the 25 objects removed and their spots filled with what would be
behind them. Every one of the 25 goes, the small and half-hidden ones
too. Before finishing, go down the list one by one and check each one
is gone. Same framing, colors and light; everything else unchanged.

FULL B RULES
An edit of the TNN EMPTY image, never a new drawing: the same place, the
same camera, the same clutter. Hide the 25 objects of list B in it, each
once, with the FULL SCENE RULES and the same difficulty by number. List
B objects are NEW: none of the list A objects appears in FULL B. Add no
clutter of the same kind as a list B object. Count each one at the end:
exactly 1, never two. Everything else unchanged.

ICONS RULES (ICONS and ICONS B)
Not a scene: no room, no floor, no furniture. Background one flat pure
magenta (#FF00FF) everywhere, no gradient, no shadows. The 25 objects of
the list, each looking exactly as in its picture (FULL for ICONS, FULL B
for ICONS B), in the same realistic style, like a product photo, but
whole, upright,
unobstructed and in full light, even the hard ones, in a grid of 5
columns and 5 rows in list order, left to right, top to bottom, with
wide magenta gaps so none touch. No text, numbers, labels or frames.

Do not draw anything now. If you understand, reply only with: Ready.
```

## Noktalar

| Nokta | Yer | Konu |
|---|---|---|
| T01 | Sultanahmet | Hipodrom |
| T02 | Sultanahmet | Yerebatan Sarnıcı |
| T03 | Sultanahmet | Arasta Çarşısı |
| T04 | Sultanahmet | İbrahim Paşa Sarayı |

### T01 · Sultanahmet: Hipodrom

1. mesaj:

```
T01 FULL
A completely new picture.
Place: Sultanahmet, today, timeless and empty, as at dawn before visitors come.
Scene brief: An early morning antiques market in Sultanahmet Square in Istanbul, the old Hippodrome, just before it opens. Behind the market rise the tall Egyptian obelisk on its carved marble base, the bronze Serpent Column and the octagonal domed German Fountain with green and gold mosaics, with the domes of the Blue Mosque far behind. The monuments and the sky fill the upper third; the crowded market under striped awnings fills the lower two thirds, edge to edge.
Look: light: early morning, a golden sunrise with long soft shadows. Main colors: honey-colored stone, clear sky blue, fresh green trees, turquoise and gold mosaics. Camera: slightly above, close over the crowded stalls, the monuments rising behind them.
Tall vertical 9:16 portrait, realistic, close to a photograph, no outlines, sharp everywhere.

Layout of the lower two thirds: five rows, row 1 at the back, row 5 at the front edge; five places in each row, place 1 at the left, place 5 at the right; every place is separate from the others.
Row 1: a far stall hung with rugs; a stack of closed crates; a small table of folded rugs; a rack of hanging iron pans; a shelf of ceramic plates and vases.
Row 2: the post of the left awning, with blankets hung beside it; a barrel holding rolled rugs; a long table of brass trays and lidded jars; a shelf of vases and empty picture frames; an old wooden dresser.
Row 3: a table of closed books; a low bench with folded blankets; an open crate of ceramic bowls; a pile of rolled rugs; a round table of lidded brass jars.
Row 4: a low shelf of folded blankets; an old wooden chair; a heap of burlap sacks; an open wooden trunk full of cloth; a stack of crates with iron pans.
Row 5: a crate covered with burlap; a metal tub of plain solid wooden sticks without any holes; an open crate of rug pieces; a stool crowded with glass bottles; the corner of a table with metal plates.
The clutter is only of these kinds: folded and rolled rugs, plain blankets, wooden crates, burlap sacks, lidded brass jars, brass trays, ceramic plates and bowls, vases, empty picture frames, closed books without titles, dusty glass bottles, iron pans, plain solid wooden sticks without any holes. Nothing else lies in the scene but this clutter and the 25 hidden objects.
Every place is CROWDED: at least eight pieces of clutter of different sizes are heaped on it, under it and around it. No bare table top, seat, shelf or floor. Each hidden object lies between pieces of clutter that touch it or cover a little of it.

Hidden objects, list A (25), each in its own place:
1. sesame simit - row 5, place 1: on the burlap, among its folds
2. tulip tea glass - row 2, place 5: on top of the dresser
3. red fez - row 5, place 3: in the open crate, among the rug pieces
4. brass pocket watch - row 3, place 1: lying on a closed book
5. paper kite - row 1, place 1: hanging flat against the rugs of the far stall, short tail
6. leather satchel - row 4, place 4: in the open trunk, half covered with cloth
7. paper cone of chestnuts - row 4, place 3: plain brown paper without any print, standing between the closed burlap sacks
8. wooden spinning top - row 5, place 4: lying on the stool, between two bottles
9. straw hat - row 2, place 2: on top of the rolled rugs in the barrel
10. copper coffee pot - row 3, place 5: on the round table, behind a brass jar
11. evil eye charm - row 1, place 4: small, hanging on the rack between the iron pans
12. kilim cushion - row 4, place 2: on the seat of the old chair
13. brass bell - row 2, place 3: at the left end of the long table, among the jars
14. tin toy tram - row 2, place 4: on the middle shelf, half behind a picture frame
15. orange cat - row 3, place 2: curled up asleep on the blankets of the bench
16. pomegranate - row 3, place 3: among the ceramic bowls in the crate
17. black umbrella - row 1, place 2: closed, leaning against the stack of crates
18. reed flute - row 5, place 2: leaning in the tub among the plain sticks, the only one with finger holes
19. peacock feather - row 1, place 5: one single feather, in a vase on the shelf
20. silk scarf - row 1, place 3: draped over the folded rugs on the small table
21. brass lantern - row 2, place 1: hanging on the awning post, in the shade
22. old bronze coin - row 5, place 5: lying on the rim of a metal plate
23. tulip brooch - row 4, place 1: pinned to the top blanket of the low shelf
24. glass marble - row 4, place 5: lying in the top iron pan
25. iron key - row 3, place 4: lying on the rolled rugs, partly under a fringe

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

2. mesaj:

```
T01 EMPTY
Edit the T01 FULL image you just drew, never a new drawing: remove these 25 objects and fill each spot with what is behind it. They are in these places:
1. sesame simit - row 5, place 1: on the burlap, among its folds
2. tulip tea glass - row 2, place 5: on top of the dresser
3. red fez - row 5, place 3: in the open crate, among the rug pieces
4. brass pocket watch - row 3, place 1: lying on a closed book
5. paper kite - row 1, place 1: hanging flat against the rugs of the far stall, short tail
6. leather satchel - row 4, place 4: in the open trunk, half covered with cloth
7. paper cone of chestnuts - row 4, place 3: plain brown paper without any print, standing between the closed burlap sacks
8. wooden spinning top - row 5, place 4: lying on the stool, between two bottles
9. straw hat - row 2, place 2: on top of the rolled rugs in the barrel
10. copper coffee pot - row 3, place 5: on the round table, behind a brass jar
11. evil eye charm - row 1, place 4: small, hanging on the rack between the iron pans
12. kilim cushion - row 4, place 2: on the seat of the old chair
13. brass bell - row 2, place 3: at the left end of the long table, among the jars
14. tin toy tram - row 2, place 4: on the middle shelf, half behind a picture frame
15. orange cat - row 3, place 2: curled up asleep on the blankets of the bench
16. pomegranate - row 3, place 3: among the ceramic bowls in the crate
17. black umbrella - row 1, place 2: closed, leaning against the stack of crates
18. reed flute - row 5, place 2: leaning in the tub among the plain sticks, the only one with finger holes
19. peacock feather - row 1, place 5: one single feather, in a vase on the shelf
20. silk scarf - row 1, place 3: draped over the folded rugs on the small table
21. brass lantern - row 2, place 1: hanging on the awning post, in the shade
22. old bronze coin - row 5, place 5: lying on the rim of a metal plate
23. tulip brooch - row 4, place 1: pinned to the top blanket of the low shelf
24. glass marble - row 4, place 5: lying in the top iron pan
25. iron key - row 3, place 4: lying on the rolled rugs, partly under a fringe

Remove them all, also the small and half-hidden ones and those that look like part of the clutter. If one is there more than once, remove every copy. Easily forgotten, so check them twice: brass bell, silk scarf. The furniture and the clutter stay, also the things right beside an object. Remove nothing else and change nothing else: same framing, same light. Before you finish, go through the 25 lines and check each object is gone.
```

3. mesaj:

```
T01 ICONS
An icon sheet, not a scene: the 25 hidden objects of T01 FULL, each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 sesame simit, 2 tulip tea glass, 3 red fez, 4 brass pocket watch, 5 paper kite, 6 leather satchel, 7 paper cone of chestnuts, 8 wooden spinning top, 9 straw hat, 10 copper coffee pot, 11 evil eye charm, 12 kilim cushion, 13 brass bell, 14 tin toy tram, 15 orange cat, 16 pomegranate, 17 black umbrella, 18 reed flute, 19 peacock feather, 20 silk scarf, 21 brass lantern, 22 old bronze coin, 23 tulip brooch, 24 glass marble, 25 iron key. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
T01 FULL B
Edit the T01 EMPTY image, never a new drawing: the place, the camera, the light, the size and every piece of clutter stay exactly as they are. Add these 25 NEW objects, list B, each in its own place (rows and places as in T01 FULL):
1. copper ewer - row 1, place 4: standing on the folded rugs below the hanging pans
2. red balloon - row 1, place 1: small, half behind the awning of the far stall
3. wicker basket - row 2, place 1: on the ground at the foot of the awning post
4. binoculars - row 5, place 2: on the ground in front of the metal tub
5. old film camera - row 2, place 4: on the lowest shelf, below the picture frames
6. roasted corn cob - row 5, place 1: at the front corner of the burlap
7. leather shoe - row 4, place 2: one single shoe, on the ground under the chair
8. backgammon board - row 2, place 2: closed, leaning against the side of the barrel
9. small drum - row 3, place 3: on the ground, leaning against the crate of bowls
10. double teapot - row 2, place 3: at the front edge of the long table, in the middle, among the trays
11. ice cream cone - row 3, place 2: in a small metal stand, at the free end of the bench
12. sleepy street dog - row 1, place 3: curled up under the small table
13. toy sailboat - row 1, place 2: on top of the stack of crates
14. red tulip - row 2, place 5: one single flower in a small vase, in the middle of the dresser top
15. sunglasses - row 3, place 4: at the end of the pile of rolled rugs
16. brass compass - row 5, place 3: on the edge of the open crate
17. folding fan - row 1, place 5: open, on the upper shelf, leaning against the plates
18. wooden spoon - row 4, place 3: sticking out of one of the burlap sacks
19. hand mirror - row 4, place 4: leaning against the inside of the trunk's lid
20. leather glove - row 5, place 5: hanging over the front edge of the table
21. clay bird whistle - row 3, place 5: at the front of the round table, between two jars
22. ladybug - row 4, place 5: on the wooden front of the crate that holds the iron pans, not on the table
23. thimble - row 5, place 4: at the front edge of the stool, beside a bottle
24. silver ring - row 4, place 1: on the lower blankets of the low shelf
25. hazelnut - row 3, place 1: at the front edge of the book table, against a book

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Nothing of list A comes back. Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

5. mesaj:

```
T01 ICONS B
An icon sheet, not a scene: the 25 hidden objects of T01 FULL B (list B), each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 copper ewer, 2 red balloon, 3 wicker basket, 4 binoculars, 5 old film camera, 6 roasted corn cob, 7 leather shoe, 8 backgammon board, 9 small drum, 10 double teapot, 11 ice cream cone, 12 sleepy street dog, 13 toy sailboat, 14 red tulip, 15 sunglasses, 16 brass compass, 17 folding fan, 18 wooden spoon, 19 hand mirror, 20 leather glove, 21 clay bird whistle, 22 ladybug, 23 thimble, 24 silver ring, 25 hazelnut. Wide magenta gaps, no text, no floor, no shadows.
```


### T02 · Sultanahmet: Yerebatan Sarnıcı

1. mesaj:

```
T02 FULL
A completely new picture.
Place: Sultanahmet, today, timeless and empty, as at dawn before visitors come.
Scene brief: The Basilica Cistern under Istanbul during restoration work: endless rows of marble columns with carved capitals rising from still shallow water, under brick vaults. Two stone Medusa heads lie at the base of two columns, one sideways and one upside down; one column is carved with eye and tear patterns. The columns and the vaults fill the upper third; stone ledges, wooden walkways and the materials of the restoration fill the lower two thirds, edge to edge, with strips of still water between them.
Look: light: dim underground, warm orange lights from below reflected in the water. Main colors: deep amber, teal water, dark wet stone. Camera: from a raised walkway, looking down a little, the rows of columns going far away.
Tall vertical 9:16 portrait, realistic, close to a photograph, no outlines, sharp everywhere.

Layout of the lower two thirds: five rows, row 1 at the back, row 5 at the front edge; five places in each row, place 1 at the left, place 5 at the right; every place is separate from the others.
Row 1: the foot of a far column on a stone ledge; the Medusa head lying sideways under its column; a stretch of wooden railing; the Medusa head standing upside down under its column; the base of the column carved with eyes and tears.
Row 2: a heap of bricks; a low scaffold of wooden beams; a stack of stone slabs; a standing barrel; a broken piece of a marble column lying down.
Row 3: a work table with folded canvas; a pile of burlap sacks; a strip of still water with stepping stones; a trestle with planks; a carved marble capital on the ground.
Row 4: a low stone bench; a wooden stool; a heap of grey stones; a handcart loaded with sacks; a barrel lying on its side.
Row 5: a flat stone block; a pile of folded canvas sheets; wet stone steps at the water's edge; a stack of planks; the corner of a low work table.
The clutter is only of these kinds: stone blocks and slabs, broken marble column pieces, bricks, grey stones, wooden planks and beams, burlap sacks, folded canvas sheets, plain barrels, a stool, a handcart, stone chips, wood chips, clay roof tiles. Nothing else lies in the scene but this clutter and the 25 hidden objects.
Every place is CROWDED: at least eight pieces of clutter of different sizes are heaped on it, under it and around it. No bare table top, seat, shelf or floor. Each hidden object lies between pieces of clutter that touch it or cover a little of it.

Hidden objects, list A (25), each in its own place:
1. clay oil lamp - row 4, place 1: on the stone bench, beside a loose stone
2. amphora - row 1, place 4: standing beside the Medusa head, in the shade
3. wooden bucket - row 2, place 2: hanging under a beam of the scaffold
4. coiled rope - row 1, place 3: a tight coil, hanging on a post of the railing
5. byzantine helmet - row 2, place 3: on top of the stone slabs
6. wooden oar - row 1, place 1: leaning against the far column
7. clay jug - row 2, place 1: standing among the bricks
8. copper ladle - row 3, place 4: lying on the planks of the trestle
9. frog - row 2, place 5: sitting on the broken column piece
10. thick candle - row 2, place 4: burning low on top of the barrel
11. round bronze shield - row 1, place 2: leaning against the stone beside the Medusa head
12. fishing basket - row 4, place 4: on the handcart, between the sacks
13. folded fishing net - row 1, place 5: a small folded bundle on the base of the column
14. leather sandal - row 3, place 2: one single sandal, lying on a sack
15. wooden mallet - row 5, place 4: on the stack of planks
16. carp - row 3, place 3: one single fish, under the surface of the water, seen dimly through it
17. glass bottle - row 4, place 2: green, on the stool
18. hourglass - row 4, place 5: on the ground, leaning against the barrel
19. rolled scroll - row 3, place 1: one single scroll, half under the canvas; no other paper on the table
20. golden crown - row 3, place 5: dull old gold, tilted, half behind broken pieces of carved marble on the capital
21. silver goblet - row 5, place 3: lying on its side on a wet step
22. gold coin - row 5, place 1: dull, half stuck in a crack of the stone block, among stone chips
23. snail - row 4, place 3: on one of the grey stones
24. bone dice - row 5, place 5: one single small die, on the table corner, among wood chips and small stones
25. moth - row 5, place 2: with closed wings, in a fold of the canvas, nearly its color

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

2. mesaj:

```
T02 EMPTY
Edit the T02 FULL image you just drew, never a new drawing: remove these 25 objects and fill each spot with what is behind it. They are in these places:
1. clay oil lamp - row 4, place 1: on the stone bench, beside a loose stone
2. amphora - row 1, place 4: standing beside the Medusa head, in the shade
3. wooden bucket - row 2, place 2: hanging under a beam of the scaffold
4. coiled rope - row 1, place 3: a tight coil, hanging on a post of the railing
5. byzantine helmet - row 2, place 3: on top of the stone slabs
6. wooden oar - row 1, place 1: leaning against the far column
7. clay jug - row 2, place 1: standing among the bricks
8. copper ladle - row 3, place 4: lying on the planks of the trestle
9. frog - row 2, place 5: sitting on the broken column piece
10. thick candle - row 2, place 4: burning low on top of the barrel
11. round bronze shield - row 1, place 2: leaning against the stone beside the Medusa head
12. fishing basket - row 4, place 4: on the handcart, between the sacks
13. folded fishing net - row 1, place 5: a small folded bundle on the base of the column
14. leather sandal - row 3, place 2: one single sandal, lying on a sack
15. wooden mallet - row 5, place 4: on the stack of planks
16. carp - row 3, place 3: one single fish, under the surface of the water, seen dimly through it
17. glass bottle - row 4, place 2: green, on the stool
18. hourglass - row 4, place 5: on the ground, leaning against the barrel
19. rolled scroll - row 3, place 1: one single scroll, half under the canvas; no other paper on the table
20. golden crown - row 3, place 5: dull old gold, tilted, half behind broken pieces of carved marble on the capital
21. silver goblet - row 5, place 3: lying on its side on a wet step
22. gold coin - row 5, place 1: dull, half stuck in a crack of the stone block, among stone chips
23. snail - row 4, place 3: on one of the grey stones
24. bone dice - row 5, place 5: one single small die, on the table corner, among wood chips and small stones
25. moth - row 5, place 2: with closed wings, in a fold of the canvas, nearly its color

Remove them all, also the small and half-hidden ones and those that look like part of the clutter. If one is there more than once, remove every copy. Easily forgotten, so check them twice: snail, the tiny curled shaving on the small grey stone just below the snail, which looks like a second snail, moth, gold coin. The furniture and the clutter stay, also the things right beside an object. Remove nothing else and change nothing else: same framing, same light. Before you finish, go through the 25 lines and check each object is gone.
```

3. mesaj:

```
T02 ICONS
An icon sheet, not a scene: the 25 hidden objects of T02 FULL, each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 clay oil lamp, 2 amphora, 3 wooden bucket, 4 coiled rope, 5 byzantine helmet, 6 wooden oar, 7 clay jug, 8 copper ladle, 9 frog, 10 thick candle, 11 round bronze shield, 12 fishing basket, 13 folded fishing net, 14 leather sandal, 15 wooden mallet, 16 carp, 17 glass bottle, 18 hourglass, 19 rolled scroll, 20 golden crown, 21 silver goblet, 22 gold coin, 23 snail, 24 bone dice, 25 moth. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
T02 FULL B
Edit the T02 EMPTY image, never a new drawing: the place, the camera, the light, the size and every piece of clutter stay exactly as they are. Add these 25 NEW objects, list B, each in its own place (rows and places as in T02 FULL):
1. small wooden crate - row 2, place 1: on the ground in front of the bricks
2. bronze statuette - row 4, place 1: standing at the end of the stone bench
3. small marble bust - row 1, place 5: on the ground beside the column base
4. brass bowl - row 4, place 5: on the ground in front of the lying barrel
5. wooden torch - row 1, place 1: burning, in an iron ring on the far column
6. stonemason chisel - row 3, place 4: on the planks of the trestle, among wood chips
7. lyre - row 1, place 4: leaning against the column above the Medusa head
8. olive branch - row 3, place 3: floating on the strip of water
9. leather water flask - row 3, place 1: at the free end of the work table
10. bat - row 1, place 2: small, hanging upside down on the column above the Medusa head
11. loaf of bread - row 2, place 4: on top of the barrel
12. wooden comb - row 4, place 4: on the front board of the handcart
13. toy wooden horse - row 3, place 2: standing between two sacks
14. abacus - row 2, place 3: leaning against the side of the stone slabs
15. tin lantern - row 2, place 2: standing on the top beam of the scaffold
16. turtle - row 2, place 5: on the ground in front of the broken column piece
17. seashell - row 5, place 1: at the front corner of the stone block
18. feather quill - row 5, place 2: lying across the folded canvas
19. red silk ribbon - row 1, place 3: tied to the lower bar of the railing
20. inkwell - row 4, place 2: on the stool
21. gold bracelet - row 5, place 3: on the lowest wet step
22. dragonfly - row 3, place 5: resting on a corner of the capital
23. pearl earring - row 5, place 5: on the table corner, among the wood chips
24. acorn - row 4, place 3: between the grey stones
25. bone button - row 5, place 4: on the end of a plank

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Nothing of list A comes back. Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

5. mesaj:

```
T02 ICONS B
An icon sheet, not a scene: the 25 hidden objects of T02 FULL B (list B), each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 small wooden crate, 2 bronze statuette, 3 small marble bust, 4 brass bowl, 5 wooden torch, 6 stonemason chisel, 7 lyre, 8 olive branch, 9 leather water flask, 10 bat, 11 loaf of bread, 12 wooden comb, 13 toy wooden horse, 14 abacus, 15 tin lantern, 16 turtle, 17 seashell, 18 feather quill, 19 red silk ribbon, 20 inkwell, 21 gold bracelet, 22 dragonfly, 23 pearl earring, 24 acorn, 25 bone button. Wide magenta gaps, no text, no floor, no shadows.
```


### T03 · Sultanahmet: Arasta Çarşısı

1. mesaj:

```
T03 FULL
A completely new picture.
Place: Sultanahmet, today, timeless and empty, as at dawn before visitors come.
Scene brief: The Arasta Bazaar behind the Blue Mosque in Istanbul: a long street of small vaulted shops under cream stone arches, with many colorful mosaic glass lamps hanging above it. The arches and the glowing lamps fill the upper third; the crowded shop fronts with carpets, kilims, painted ceramics, copper and spices fill the lower two thirds, edge to edge.
Look: light: evening, the glow of many colorful mosaic glass lamps. Main colors: ruby red, cobalt blue, turquoise tiles, cream stone arches. Camera: slightly above, looking down the vaulted bazaar street.
Tall vertical 9:16 portrait, realistic, close to a photograph, no outlines, sharp everywhere.

Layout of the lower two thirds: five rows, row 1 at the back, row 5 at the front edge; five places in each row, place 1 at the left, place 5 at the right; every place is separate from the others.
Row 1: a stone arch with a hanging carpet; a wall of painted ceramic plates; a far shop counter with folded cloth; a wooden beam with mosaic lamps; a stack of rolled carpets.
Row 2: a shelf of ceramic bowls; a low stool; an old wooden shop door; a table of copper trays; a rack of hanging kilims.
Row 3: a row of open spice sacks; a wooden counter with painted tiles; a pile of folded kilims; a shelf of clay vases; a chest of drawers.
Row 4: a pile of thick closed books; a low round table; a bench with folded cloth; a heap of rolled carpets; a table of copper pots with lids.
Row 5: a large sack of red spice; a stack of painted tiles; a copper tray on short legs; a folded carpet on the ground; the corner of a shop counter.
The clutter is only of these kinds: rolled carpets, folded kilims, hanging mosaic glass lamps, painted ceramic plates, tiles and bowls, clay vases, copper trays, copper pots with lids, open sacks of ground spices, folded plain cloth, thick closed books, low stools. Nothing else lies in the scene but this clutter and the 25 hidden objects.
Every place is CROWDED: at least eight pieces of clutter of different sizes are heaped on it, under it and around it. No bare table top, seat, shelf or floor. Each hidden object lies between pieces of clutter that touch it or cover a little of it.

Hidden objects, list A (25), each in its own place:
1. plate of turkish delight - row 2, place 4: on the table, among the copper trays
2. red embroidered slipper - row 2, place 3: one single slipper, hanging on the shop door
3. brass scale - row 1, place 4: hanging from the beam, below the lamps
4. wicker birdcage - row 1, place 1: empty, hanging under the arch beside the carpet
5. spice scoop - row 3, place 1: stuck in the spice of the middle sack
6. music box - row 3, place 3: on the pile of kilims
7. rose water bottle - row 3, place 4: on the shelf, between two vases
8. pair of spectacles - row 3, place 2: folded open on the counter, on a tile
9. tabby kitten - row 1, place 5: asleep on the rolled carpets
10. brass mortar and pestle - row 4, place 2: on the round table
11. green embroidered pouch - row 2, place 5: hanging between the kilims of the rack
12. long-necked lute - row 1, place 2: hanging on the wall between the plates
13. kaleidoscope - row 4, place 1: lying on the books
14. watering can - row 1, place 3: on the far counter, beside the cloth
15. clay honey pot - row 2, place 1: among the bowls on the shelf
16. quince - row 2, place 2: on the stool
17. tin soldier - row 3, place 5: standing on the chest of drawers, beside a vase
18. wooden printing block - row 4, place 5: on the table, leaning against a copper pot
19. walnut - row 5, place 4: one single nut, on the folded carpet
20. coral necklace - row 4, place 3: a small heap in a fold of the cloth
21. paintbrush - row 5, place 5: on the shop counter, along its edge
22. bee - row 5, place 1: on the rolled rim of the spice sack
23. turquoise stone - row 5, place 2: on the stack of tiles, on a turquoise pattern
24. pistachio - row 5, place 3: one single nut, on the copper tray
25. blue feather - row 4, place 4: lying on the rolled carpets, on a blue pattern

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

2. mesaj:

```
T03 EMPTY
Edit the T03 FULL image you just drew, never a new drawing: remove these 25 objects and fill each spot with what is behind it. They are in these places:
1. plate of turkish delight - row 2, place 4: on the table, among the copper trays
2. red embroidered slipper - row 2, place 3: one single slipper, hanging on the shop door
3. brass scale - row 1, place 4: hanging from the beam, below the lamps
4. wicker birdcage - row 1, place 1: empty, hanging under the arch beside the carpet
5. spice scoop - row 3, place 1: stuck in the spice of the middle sack
6. music box - row 3, place 3: on the pile of kilims
7. rose water bottle - row 3, place 4: on the shelf, between two vases
8. pair of spectacles - row 3, place 2: folded open on the counter, on a tile
9. tabby kitten - row 1, place 5: asleep on the rolled carpets
10. brass mortar and pestle - row 4, place 2: on the round table
11. green embroidered pouch - row 2, place 5: hanging between the kilims of the rack
12. long-necked lute - row 1, place 2: hanging on the wall between the plates
13. kaleidoscope - row 4, place 1: lying on the books
14. watering can - row 1, place 3: on the far counter, beside the cloth
15. clay honey pot - row 2, place 1: among the bowls on the shelf
16. quince - row 2, place 2: on the stool
17. tin soldier - row 3, place 5: standing on the chest of drawers, beside a vase
18. wooden printing block - row 4, place 5: on the table, leaning against a copper pot
19. walnut - row 5, place 4: one single nut, on the folded carpet
20. coral necklace - row 4, place 3: a small heap in a fold of the cloth
21. paintbrush - row 5, place 5: on the shop counter, along its edge
22. bee - row 5, place 1: on the rolled rim of the spice sack
23. turquoise stone - row 5, place 2: on the stack of tiles, on a turquoise pattern
24. pistachio - row 5, place 3: one single nut, on the copper tray
25. blue feather - row 4, place 4: lying on the rolled carpets, on a blue pattern

Remove them all, also the small and half-hidden ones and those that look like part of the clutter. If one is there more than once, remove every copy. The furniture and the clutter stay, also the things right beside an object. Remove nothing else and change nothing else: same framing, same light. Before you finish, go through the 25 lines and check each object is gone.
```

3. mesaj:

```
T03 ICONS
An icon sheet, not a scene: the 25 hidden objects of T03 FULL, each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 plate of turkish delight, 2 red embroidered slipper, 3 brass scale, 4 wicker birdcage, 5 spice scoop, 6 music box, 7 rose water bottle, 8 pair of spectacles, 9 tabby kitten, 10 brass mortar and pestle, 11 green embroidered pouch, 12 long-necked lute, 13 kaleidoscope, 14 watering can, 15 clay honey pot, 16 quince, 17 tin soldier, 18 wooden printing block, 19 walnut, 20 coral necklace, 21 paintbrush, 22 bee, 23 turquoise stone, 24 pistachio, 25 blue feather. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
T03 FULL B
Edit the T03 EMPTY image, never a new drawing: the place, the camera, the light, the size and every piece of clutter stay exactly as they are. Add these 25 NEW objects, list B, each in its own place (rows and places as in T03 FULL):
1. copper coffee grinder - row 3, place 4: on the lowest board of the shelf
2. ball of orange yarn - row 2, place 2: on the ground under the stool
3. brass candlestick - row 2, place 4: at the back of the table, behind a tray
4. magnifying glass - row 3, place 2: on the counter, across two tiles
5. wooden clogs - row 1, place 5: one pair, side by side, on the ground at the foot of the carpets
6. hammam bowl - row 2, place 1: silver, on the top board of the shelf
7. door knocker - row 2, place 3: brass, fixed on the shop door
8. pair of scissors - row 4, place 3: closed, on the folded cloth
9. wooden toy cart - row 3, place 3: on the ground beside the pile of kilims
10. tray of baklava - row 4, place 2: on the round table
11. lemon - row 3, place 1: on the ground between two spice sacks
12. green parrot - row 1, place 1: perched on the rod that holds the hanging carpet
13. leather shadow puppet - row 1, place 4: hanging flat on the post that holds the beam
14. copper kettle - row 1, place 3: on the ground in front of the far counter
15. mother-of-pearl jewelry chest - row 3, place 5: closed, on top of the chest of drawers
16. apricot - row 5, place 3: on the rim of the copper tray
17. tambourine - row 1, place 2: hanging on the wall below the plates
18. spool of blue thread - row 5, place 2: on the stack of tiles
19. carnation - row 4, place 5: one single flower, lying in front of the copper pots
20. mouse - row 4, place 1: peeping out from behind the books
21. black bow tie - row 2, place 5: hanging on the end of the rack
22. yellow butterfly - row 4, place 4: resting on the end of a rolled carpet
23. almond - row 5, place 5: one single almond, on the shop counter
24. tiny bronze key - row 5, place 4: on the folded carpet, along its pattern
25. cherry - row 5, place 1: one single cherry, on the red spice

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Nothing of list A comes back. Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

5. mesaj:

```
T03 ICONS B
An icon sheet, not a scene: the 25 hidden objects of T03 FULL B (list B), each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 copper coffee grinder, 2 ball of orange yarn, 3 brass candlestick, 4 magnifying glass, 5 wooden clogs, 6 hammam bowl, 7 door knocker, 8 pair of scissors, 9 wooden toy cart, 10 tray of baklava, 11 lemon, 12 green parrot, 13 leather shadow puppet, 14 copper kettle, 15 mother-of-pearl jewelry chest, 16 apricot, 17 tambourine, 18 spool of blue thread, 19 carnation, 20 mouse, 21 black bow tie, 22 yellow butterfly, 23 almond, 24 tiny bronze key, 25 cherry. Wide magenta gaps, no text, no floor, no shadows.
```


### T04 · Sultanahmet: İbrahim Paşa Sarayı

1. mesaj:

```
T04 FULL
A completely new picture.
Place: Sultanahmet, today, timeless and empty, as at dawn before visitors come.
Scene brief: A grand hall of the Ibrahim Pasha Palace in Istanbul, now a museum of Turkish art, while a new exhibition is being set up: huge antique carpets hanging on ivory walls, a dark painted wooden ceiling, tall windows looking out at the obelisk on the square, and on the right a black goat-hair nomad tent. The ceiling, the high walls and the tops of the windows fill the upper third; the furniture and the pieces of the exhibition fill the lower two thirds, edge to edge.
Look: light: midday sun through the tall windows in long beams. Main colors: crimson carpets, ivory walls, dark painted wood, gold. Camera: wide from a raised corner, looking across the hall to the nomad tent.
Tall vertical 9:16 portrait, realistic, close to a photograph, no outlines, sharp everywhere.

Layout of the lower two thirds: five rows, row 1 at the back, row 5 at the front edge; five places in each row, place 1 at the left, place 5 at the right; every place is separate from the others.
Row 1: a tall window with a deep stone sill; a glass display case with ceramic plates; a carved wooden panel on a stand; a wide antique carpet hanging on the wall; the open entrance of the black tent with its wooden poles.
Row 2: a stack of closed museum crates; a carved wooden bench; a wooden carpet loom with a half-woven carpet; a pile of plain cushions; the floor of the tent with clay jars.
Row 3: a low table with ceramic bowls; a folding stand with folded kilims; an open wooden chest with linen; a pile of rolled carpets; a wooden rack with folded blankets.
Row 4: a low shelf of clay jars; an old upholstered armchair; a small round table; a closed wooden chest; a heap of firewood.
Row 5: a stack of folded kilims; an open museum crate full of wood shavings; a low stool; a large floor cushion; the corner of a long wooden table.
The clutter is only of these kinds: hanging, rolled and folded carpets, folded kilims, plain cushions, wooden chests, carved wooden panels, wooden benches and stands, museum crates, painted ceramic plates and bowls, clay jars, folded plain linen, firewood. Nothing else lies in the scene but this clutter and the 25 hidden objects.
Every place is CROWDED: at least eight pieces of clutter of different sizes are heaped on it, under it and around it. No bare table top, seat, shelf or floor. Each hidden object lies between pieces of clutter that touch it or cover a little of it.

Hidden objects, list A (25), each in its own place:
1. wooden loom shuttle - row 3, place 2: on the folded kilims of the stand
2. spinning spindle - row 3, place 4: lying on the rolled carpets
3. copper cauldron - row 2, place 5: on the floor of the tent, behind a jar
4. miniature wooden cradle - row 3, place 5: on the top board of the rack
5. striped red saddlebag - row 1, place 5: hanging on a pole of the tent
6. copper jug - row 4, place 1: on the shelf, between two clay jars
7. recurve bow - row 1, place 4: hanging on the wall beside the carpet
8. brass tray - row 4, place 3: on the round table, tilted against a clay bowl
9. yellow wool skein - row 2, place 3: hanging on the side beam of the loom
10. folded blue kaftan - row 1, place 3: laid over the top of the carved panel
11. brass pen case - row 4, place 4: on the closed chest
12. porcelain cup - row 3, place 1: on the table, among the bowls
13. astrolabe - row 1, place 2: standing on top of the display case
14. small terrestrial globe - row 1, place 1: on the window sill
15. hooded falcon - row 2, place 1: sitting on the stack of crates
16. red apple - row 5, place 3: on the stool
17. felt doll - row 2, place 4: sitting among the cushions
18. red silk tassel - row 3, place 3: hanging from the lid of the open chest
19. white embroidered handkerchief - row 2, place 2: over the arm of the bench
20. emerald brooch - row 4, place 2: pinned to the green back of the armchair
21. pink rose - row 5, place 5: one single flower, lying on the table corner
22. small lizard - row 4, place 5: on a piece of firewood
23. silver hairpin - row 5, place 4: on the floor cushion, along its seam
24. bronze bead - row 5, place 1: on the folded kilims, on a brown pattern
25. grasshopper - row 5, place 2: on the wood shavings in the crate

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

2. mesaj:

```
T04 EMPTY
Edit the T04 FULL image you just drew, never a new drawing: remove these 25 objects and fill each spot with what is behind it. They are in these places:
1. wooden loom shuttle - row 3, place 2: on the folded kilims of the stand
2. spinning spindle - row 3, place 4: lying on the rolled carpets
3. copper cauldron - row 2, place 5: on the floor of the tent, behind a jar
4. miniature wooden cradle - row 3, place 5: on the top board of the rack
5. striped red saddlebag - row 1, place 5: hanging on a pole of the tent
6. copper jug - row 4, place 1: on the shelf, between two clay jars
7. recurve bow - row 1, place 4: hanging on the wall beside the carpet
8. brass tray - row 4, place 3: on the round table, tilted against a clay bowl
9. yellow wool skein - row 2, place 3: hanging on the side beam of the loom
10. folded blue kaftan - row 1, place 3: laid over the top of the carved panel
11. brass pen case - row 4, place 4: on the closed chest
12. porcelain cup - row 3, place 1: on the table, among the bowls
13. astrolabe - row 1, place 2: standing on top of the display case
14. small terrestrial globe - row 1, place 1: on the window sill
15. hooded falcon - row 2, place 1: sitting on the stack of crates
16. red apple - row 5, place 3: on the stool
17. felt doll - row 2, place 4: sitting among the cushions
18. red silk tassel - row 3, place 3: hanging from the lid of the open chest
19. white embroidered handkerchief - row 2, place 2: over the arm of the bench
20. emerald brooch - row 4, place 2: pinned to the green back of the armchair
21. pink rose - row 5, place 5: one single flower, lying on the table corner
22. small lizard - row 4, place 5: on a piece of firewood
23. silver hairpin - row 5, place 4: on the floor cushion, along its seam
24. bronze bead - row 5, place 1: on the folded kilims, on a brown pattern
25. grasshopper - row 5, place 2: on the wood shavings in the crate

Remove them all, also the small and half-hidden ones and those that look like part of the clutter. If one is there more than once, remove every copy. The furniture and the clutter stay, also the things right beside an object. Remove nothing else and change nothing else: same framing, same light. Before you finish, go through the 25 lines and check each object is gone.
```

3. mesaj:

```
T04 ICONS
An icon sheet, not a scene: the 25 hidden objects of T04 FULL, each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 wooden loom shuttle, 2 spinning spindle, 3 copper cauldron, 4 miniature wooden cradle, 5 striped red saddlebag, 6 copper jug, 7 recurve bow, 8 brass tray, 9 yellow wool skein, 10 folded blue kaftan, 11 brass pen case, 12 porcelain cup, 13 astrolabe, 14 small terrestrial globe, 15 hooded falcon, 16 red apple, 17 felt doll, 18 red silk tassel, 19 white embroidered handkerchief, 20 emerald brooch, 21 pink rose, 22 small lizard, 23 silver hairpin, 24 bronze bead, 25 grasshopper. Wide magenta gaps, no text, no floor, no shadows.
```

4. mesaj:

```
T04 FULL B
Edit the T04 EMPTY image, never a new drawing: the place, the camera, the light, the size and every piece of clutter stay exactly as they are. Add these 25 NEW objects, list B, each in its own place (rows and places as in T04 FULL):
1. baby lamb - row 2, place 5: lying on the floor of the tent
2. wooden butter churn - row 1, place 5: standing beside the entrance of the tent
3. purple embroidered vest - row 2, place 3: hanging on the corner of the loom
4. kettle drum - row 2, place 1: on the ground in front of the crates
5. camel figurine - row 2, place 4: standing between two cushions
6. watermelon slice - row 3, place 1: on the table, in front of a bowl
7. brass telescope - row 3, place 4: lying on the rolled carpets
8. rolled map - row 1, place 3: leaning against the foot of the carved panel
9. ottoman helmet - row 1, place 2: on top of the display case
10. tulip vase - row 3, place 5: empty, narrow neck, on the middle board of the rack
11. grey cat - row 2, place 2: asleep on the seat of the bench
12. nightingale - row 1, place 1: sitting on the lower window frame
13. wax seal stamp - row 4, place 2: on the arm of the armchair
14. kemenche fiddle - row 1, place 4: hanging on the wall beside the carpet
15. white felt hat - row 3, place 2: on the folded kilims of the stand
16. pear - row 4, place 1: on the shelf, between two clay jars
17. gold necklace - row 3, place 3: a small heap, on the linen in the open chest
18. candle snuffer - row 4, place 3: on the round table
19. silver spoon - row 5, place 4: across the floor cushion
20. emerald ring - row 4, place 4: on the lid of the closed chest
21. dried fig - row 5, place 2: among the wood shavings in the crate
22. silk cocoon - row 5, place 1: on the folded kilims, on a white pattern
23. green beetle - row 4, place 5: on the cut end of a piece of firewood
24. olive - row 5, place 3: one single olive, on the stool
25. white pebble - row 5, place 5: on the table corner

Difficulty by number: 1-15 easy but never on display, 16-21 medium, 22-25 hard, needing real attention.
One object per place, exactly where its line says, each exactly once, at its true size, touching no other hidden object, with clutter around it. No people, no writing.
Nothing of list A comes back. Before you finish, go through the 25 lines: each object is there, in its place, and the picture has no second one of it.
```

5. mesaj:

```
T04 ICONS B
An icon sheet, not a scene: the 25 hidden objects of T04 FULL B (list B), each alone, whole, upright and in full light, looking exactly as in that picture: the same colors, the same shape, open or closed as there, without any writing, on one flat pure magenta (#FF00FF) background, in a grid of 5 columns and 5 rows in this order: 1 baby lamb, 2 wooden butter churn, 3 purple embroidered vest, 4 kettle drum, 5 camel figurine, 6 watermelon slice, 7 brass telescope, 8 rolled map, 9 ottoman helmet, 10 tulip vase, 11 grey cat, 12 nightingale, 13 wax seal stamp, 14 kemenche fiddle, 15 white felt hat, 16 pear, 17 gold necklace, 18 candle snuffer, 19 silver spoon, 20 emerald ring, 21 dried fig, 22 silk cocoon, 23 green beetle, 24 olive, 25 white pebble. Wide magenta gaps, no text, no floor, no shadows.
```

