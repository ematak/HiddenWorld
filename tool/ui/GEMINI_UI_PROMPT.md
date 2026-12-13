# Gizli Dünya: Gemini arayüz komutları

Oyunun menüleri, butonları ve simgeleri sahnelerle aynı elden çıkmış gibi
görünsün diye bu görselleri de Gemini çizer.

## Nasıl yapılır

1. Gemini'de **yeni bir sohbet** açın.
2. İlk mesaja **herhangi bir sahnenin FULL görselini** ekleyin (örneğin S01).
   Bu görsel yalnızca **çizim tarzı** örneğidir: çizgi kalınlığı, boyama
   tekniği ve ışık. İçeriği (bakkal, raflar) kopyalanmaz; ana ekran bütün
   oyunu temsil eden genel bir sahnedir. Bütün sahneler aynı tarzda
   çizildiği için hangisini eklediğiniz fark etmez.
3. Aşağıdaki 5 mesajı sırayla, her birinde kod kutusunun **tamamını**
   yapıştırarak gönderin. Her mesajda bir görsel gelir.
4. Görselleri `images\arayuz\` klasörüne kaydedin. Dosya adını değiştirmenize
   gerek yok, gönderme sırası yeterli: 1 arka plan, 2 logo, 3 butonlar,
   4 paneller, 5 simgeler.
5. Bir görsel kötü çıkarsa aynı mesajı yeniden gönderin; iyi olanı saklayın.

Kontrol edin:
- 3, 4 ve 5. görsellerin zemini **düz pembe-mor (magenta)** olmalı. Gölge,
  zemin ya da yazı olmamalı.
- Butonların, panellerin ve şeritlerin içi **boş** olmalı. Yazıları oyun
  kendisi yazar.
- Logoda yazı yanlış çıkarsa (harfler bozuk, Ü ya da İ eksik) sorun değil;
  yazıyı ben eklerim.

## 1. mesaj: ana ekran arka planı

```
UI 1 BACKGROUND
The attached picture is one level of my hidden-object game. Use it only as a style reference: copy its hand-painted storybook look, crisp ink outlines, warm vivid colors and soft light, but none of its content (no shop, no shelves, no objects from it). Draw the main menu background of the whole game, a general scene that stands for all its places, in exactly this style.
Picture: a magical little town at golden hour seen from a hill, cozy shops and houses with glowing windows, a winding cobblestone street, a big old tree, an old brass magnifying glass and a golden key lying in the grass in the foreground, fireflies and soft light rays. Mysterious, warm and inviting.
Tall vertical 9:16 portrait. Keep the top quarter calm (sky) for a title and the middle-lower area calm and not busy, for buttons. No text, no letters, no logos, no people, no frame.
```

## 2. mesaj: logo

```
UI 2 LOGO
In the same art style, draw the game's title logo: the words "GİZLİ DÜNYA" (Turkish, keep the dots and umlaut exactly: G-İ-Z-L-İ  D-Ü-N-Y-A) in big chunky golden storybook letters with a dark brown outline and a soft shine, on a curved wooden plaque, with a small brass magnifying glass and a golden key as ornaments and a few sparkles.
The whole logo alone, centered, on one flat pure magenta (#FF00FF) background, wide magenta margins. No other text, no shadow on the background, no floor.
```

## 3. mesaj: butonlar

```
UI 3 BUTTONS
In the same art style, a sheet of 6 empty game buttons, front view, each alone, on one flat pure magenta (#FF00FF) background, in a grid of 3 columns and 2 rows, in this order:
1 a wide rounded green button with a glossy top highlight and a darker bottom edge, 2 a wide rounded orange button in the same style, 3 a wide rounded blue button in the same style,
4 a round wooden button with a brass rim, 5 a round green button with a brass rim, 6 a small wide rounded dark wooden counter frame with a brass rim.
Wide buttons about 4 times wider than tall. All buttons empty: no text, no icons, no letters. Wide magenta gaps, no shadows on the background.
```

## 4. mesaj: paneller ve şeritler

```
UI 4 PANELS
In the same art style, a sheet of 4 empty interface pieces, front view, each alone, on one flat pure magenta (#FF00FF) background, in a grid of 2 columns and 2 rows, in this order:
1 a rectangular window panel: old parchment paper in the middle inside a carved wooden frame with brass corner pieces, the parchment plain and even (no stains, no drawings), the frame the same thickness on all four sides;
2 a red ribbon title banner with folded ends, plain and empty;
3 a long horizontal wooden shelf plank, warm polished wood, plain, about 5 times wider than tall;
4 a round golden medallion with a plain empty center.
No text, no letters, no icons. Wide magenta gaps, no shadows on the background.
```

## 5. mesaj: simgeler

```
UI 5 ICONS
In the same art style, a sheet of 16 game icons, each alone, whole and centered, chunky and readable at a small size, on one flat pure magenta (#FF00FF) background, in a grid of 4 columns and 4 rows, in this order:
1 a brass gear (settings), 2 a pause sign of two rounded wooden bars, 3 a curved left arrow (back), 4 a brass magnifying glass (hint),
5 a speaker with sound waves, 6 a music note, 7 a phone vibrating, 8 a shiny gold coin,
9 a shiny gold star, 10 an empty star outline in dark wood, 11 a yellow lightning bolt, 12 an orange flame,
13 a red gift box with a gold ribbon, 14 a green check mark, 15 a little house (home), 16 a round arrow (replay).
No text, no letters. Wide magenta gaps, no shadows on the background, no floor.
```

Beşi de hazır olunca bana yazın; görselleri kesip oyuna giydiririm.
