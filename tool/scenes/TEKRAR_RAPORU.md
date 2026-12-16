# Nesne tekrar raporu

`dart run tool/scenes/scene_plan.dart --write` ile üretilir; elle düzenlemeyin.

Sahne başına iki liste vardır: A ilk çizimde, B ikinci çizimde saklanır. Çizilmiş eski sahnelerde (S01–S11) iki çizim de aynı listeyi kullanır; yeni B listesi yazılanlarınki (GEMINI_ESKI_B.md) burada sayılır. Kural: bir nesne en çok 3 sahnede.

## Sahneler

| Sahne | Konu | Farklı nesne | Başka sahnede de olan | Sınırı aşan |
|---|---|---|---|---|
| S01 | Mahalle bakkalı | 50 | 19 | 10 |
| S02 | Manav | 50 | 11 | 0 |
| S03 | Plaj dükkânı ve kafe | 50 | 12 | 1 |
| S04 | Sinema lobisi (uydurma afişler) | 50 | 12 | 6 |
| S05 | Çizgi film stüdyosu (uydurma karakterler) | 50 | 14 | 6 |
| S06 | Orman ağaç evi | 50 | 22 | 11 |
| S07 | Şekerci dükkânı | 50 | 15 | 9 |
| S08 | Batık gemi, su altı | 50 | 14 | 4 |
| S09 | Karlı dağ evi | 50 | 13 | 4 |
| S10 | Gün batımında çarşı | 50 | 5 | 4 |
| S11 | Büyükannenin mutfağı | 50 | 12 | 0 |
| S12 | Eski kütüphane | 50 | 2 | 0 |
| S13 | Büyücü kulesi | 50 | 1 | 0 |
| S14 | Korsan limanı | 50 | 6 | 0 |
| S15 | Gölde kamp alanı, akşam | 50 | 5 | 0 |
| S16 | Oyuncakçı dükkânı | 50 | 0 | 0 |
| S17 | Antikacı dükkânı | 50 | 2 | 0 |
| S18 | Mahalle fırını | 50 | 6 | 0 |
| S19 | Balıkçı iskelesi | 50 | 3 | 0 |
| S20 | Eski tren garı | 50 | 2 | 0 |
| S21 | Japon çay bahçesi | 50 | 0 | 0 |

## Birden çok sahnede geçen nesneler

| Nesne | Sahne sayısı | Sahneler |
|---|---|---|
| compass | 7 | S01, S03, S06, S07, S08, S09, S10 |
| pocket watch | 6 | S01, S04, S06, S07, S08, S10 |
| harmonica | 5 | S01, S04, S06, S07, S09 |
| yo-yo | 5 | S01, S04, S05, S06, S07 |
| magnifying glass | 5 | S01, S05, S06, S07, S10 |
| rubber duck | 5 | S01, S05, S06, S07, S08 |
| golden key | 5 | S01, S04, S05, S06, S09 |
| alarm clock | 5 | S01, S05, S06, S07, S09 |
| teddy bear | 4 | S01, S04, S06, S07 |
| kite | 4 | S01, S05, S06, S07 |
| crown | 4 | S04, S06, S08, S10 |
| teapot | 3 | S07, S09, S11 |
| butterfly | 3 | S01, S07, S11 |
| teacup | 3 | S02, S06, S08 |
| bow tie | 3 | S04, S05, S20 |
| snow globe | 3 | S05, S07, S09 |
| old radio | 2 | S02, S11 |
| pair of dice | 2 | S01, S10 |
| closed umbrella | 2 | S01, S06 |
| frog | 2 | S02, S06 |
| straw hat | 2 | S02, S03 |
| wooden spoon | 2 | S02, S09 |
| copper kettle | 2 | S02, S09 |
| trumpet | 2 | S01, S06 |
| hourglass | 2 | S02, S08 |
| paintbrush | 2 | S02, S06 |
| paper crown | 2 | S01, S07 |
| ball of yarn | 2 | S02, S11 |
| whistle | 2 | S02, S03 |
| pineapple | 2 | S03, S14 |
| ukulele | 2 | S03, S15 |
| ice cream cone | 2 | S03, S18 |
| flip-flop | 2 | S03, S19 |
| bottle with a message | 2 | S03, S08 |
| sunscreen tube | 2 | S03, S15 |
| starfish | 2 | S03, S08 |
| binoculars | 2 | S03, S06 |
| crab | 2 | S03, S19 |
| top hat | 2 | S04, S17 |
| light bulb | 2 | S01, S05 |
| umbrella | 2 | S04, S07 |
| magic wand | 2 | S04, S13 |
| lipstick | 2 | S04, S20 |
| camera | 2 | S04, S05 |
| spinning top | 2 | S01, S07 |
| cherry | 2 | S11, S18 |
| banana | 2 | S05, S14 |
| pair of glasses | 2 | S05, S06 |
| snail | 2 | S01, S02 |
| baseball | 2 | S05, S06 |
| slingshot | 2 | S06, S15 |
| flashlight | 2 | S06, S15 |
| feather | 2 | S01, S09 |
| spyglass | 2 | S08, S14 |
| anchor | 2 | S08, S14 |
| oil lantern | 2 | S08, S09 |
| seahorse | 2 | S08, S19 |
| rolled map | 2 | S08, S12 |
| sand dollar | 2 | S08, S14 |
| pinecone | 2 | S09, S15 |
| reading glasses | 2 | S09, S11 |
| orange | 2 | S09, S18 |
| knitting needles | 2 | S11, S12 |
| salt shaker | 2 | S11, S18 |
| honey dipper | 2 | S11, S18 |
| coffee grinder | 2 | S11, S17 |
| oven mitt | 2 | S11, S18 |
| cheese wedge | 2 | S11, S14 |
| sneaker | 2 | S05, S06 |

## Eski sahnelerde yenileme sırası

İkinci çizimi (FULL B) yeni bir B listesiyle yeniden çizilecek sahneler, tekrarı en çok olandan başlayarak. Puan: sahnedeki her nesnenin (A listesi) geçtiği diğer sahne sayılarının toplamı.

| Sıra | Sahne | Konu | Puan | En çok tekrar edenler | Yeni B listesi |
|---|---|---|---|---|---|
| 1 | S06 | Orman ağaç evi | 56 | compass (7), pocket watch (6), harmonica (5), alarm clock (5), yo-yo (5) | var |
| 2 | S01 | Mahalle bakkalı | 51 | compass (7), pocket watch (6), alarm clock (5), harmonica (5), yo-yo (5) | var |
| 3 | S07 | Şekerci dükkânı | 46 | compass (7), pocket watch (6), magnifying glass (5), rubber duck (5), yo-yo (5) | var |
| 4 | S05 | Çizgi film stüdyosu (uydurma karakterler) | 33 | rubber duck (5), alarm clock (5), magnifying glass (5), yo-yo (5), golden key (5) | var |
| 5 | S04 | Sinema lobisi (uydurma afişler) | 30 | pocket watch (6), yo-yo (5), golden key (5), harmonica (5), teddy bear (4) | var |
| 6 | S08 | Batık gemi, su altı | 29 | compass (7), pocket watch (6), rubber duck (5), crown (4), teacup (3) | var |
| 7 | S09 | Karlı dağ evi | 29 | compass (7), harmonica (5), golden key (5), alarm clock (5), snow globe (3) | var |
| 8 | S10 | Gün batımında çarşı | 19 | compass (7), pocket watch (6), magnifying glass (5), crown (4), pair of dice (2) | var |
| 9 | S03 | Plaj dükkânı ve kafe | 17 | compass (7), pineapple (2), ukulele (2), straw hat (2), ice cream cone (2) | var |
| 10 | S11 | Büyükannenin mutfağı | 14 | teapot (3), butterfly (3), ball of yarn (2), knitting needles (2), reading glasses (2) | var |
| 11 | S02 | Manav | 12 | teacup (3), frog (2), straw hat (2), wooden spoon (2), copper kettle (2) | var |
