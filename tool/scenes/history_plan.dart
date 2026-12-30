// Checks the plan of the history scenes and writes the Gemini prompt (V6)
// and the content sheet (texts and object lists) from it.
//
//   dart run tool/scenes/history_plan.dart          # check only
//   dart run tool/scenes/history_plan.dart --write  # check, then write files
//
// Every spot of a place is one scene with two pictures: list A (FULL) and
// list B (FULL B), so each of its two levels has objects of its own. A
// list is ordered by difficulty: the first `easy` objects, then `medium`,
// then `hard`. Only a spot with a layout and places is in the prompt: left
// to choose, Gemini puts small objects together in one tray. Rules:
//   - each list has exactly `objectsPerList` different objects;
//   - easy + medium + hard = objectsPerList;
//   - A and B share no object;
//   - no two objects of the same kind in one list (same last word);
//   - no banned word;
//   - no object in more than `maxScenesPerObject` spots;
//   - a spot in the prompt gives every object a place of its own: five rows
//     of five places, each used once by list A and once by list B;
//   - every spot has a brief, a full look, an intro and two cards, and no
//     two spots in a row share a light, colors or camera.

import 'dart:convert';
import 'dart:io';

const _dir = 'tool/scenes';
const _lookFields = ['light', 'colors', 'camera'];

class Spot {
  Spot(this.place, Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      brief = json['brief'] as String,
      look = (json['look'] as Map).cast<String, String>(),
      intro = json['intro'] as String,
      cards = [
        for (final c in (json['cards'] as List).cast<Map<String, dynamic>>())
          (name: c['name'] as String, text: c['text'] as String),
      ],
      clutter = json['clutter'] as String? ?? '',
      layout = (json['layout'] as List? ?? []).cast<String>(),
      placesA = (json['placesA'] as List? ?? []).cast<String>(),
      placesB = (json['placesB'] as List? ?? []).cast<String>(),
      forgotten = (json['forgotten'] as List? ?? []).cast<String>(),
      a = (json['a'] as List).cast<String>(),
      b = (json['b'] as List).cast<String>();

  final Place place;
  final String id;
  final String title;
  final String brief;
  final Map<String, String> look;
  final String intro;
  final List<({String name, String text})> cards;

  /// The only kinds of things the clutter is made of.
  final String clutter;

  /// The rows of places, back to front; five places each, left to right.
  final List<String> layout;

  /// Where each object of [a] and [b] goes: "row 2, place 3: ...".
  final List<String> placesA;
  final List<String> placesB;

  /// What an EMPTY picture left in or could: objects of [a], or a piece of
  /// clutter that looks like one. EMPTY names them again.
  final List<String> forgotten;
  final List<String> a;
  final List<String> b;

  bool get listed => a.isNotEmpty || b.isNotEmpty;
  bool get placed => layout.isNotEmpty;
  Set<String> get all => {...a.map(key), ...b.map(key)};
}

class Place {
  Place(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      intro = json['intro'] as String,
      era = json['era'] as String {
    spots = [
      for (final s in (json['spots'] as List).cast<Map<String, dynamic>>())
        Spot(this, s),
    ];
  }

  final String id;
  final String title;
  final String intro;

  /// When the place is shown: today, or as it was in its heyday.
  final String era;
  late final List<Spot> spots;
}

/// The same object however it is written.
String key(String name) {
  var k = name.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  k = k.replaceFirst(RegExp(r'^(a|an|the|single) '), '');
  return k;
}

/// The kind of an object: its last word, without a plural s.
String kind(String name) {
  var w = key(name).split(RegExp(r'[ -]')).last;
  if (w.length > 3 && w.endsWith('s') && !w.endsWith('ss')) {
    w = w.substring(0, w.length - 1);
  }
  return w;
}

typedef Tiers = ({int easy, int medium, int hard});

void main(List<String> args) {
  final plan =
      jsonDecode(File('$_dir/history_plan.json').readAsStringSync())
          as Map<String, dynamic>;
  final rules = plan['rules'] as Map<String, dynamic>;
  final perList = rules['objectsPerList'] as int;
  final tiers = (
    easy: rules['easy'] as int,
    medium: rules['medium'] as int,
    hard: rules['hard'] as int,
  );
  final maxSpots = rules['maxScenesPerObject'] as int;
  final banned = (rules['banned'] as List).cast<String>();
  final places = [
    for (final p in (plan['places'] as List).cast<Map<String, dynamic>>())
      Place(p),
  ];
  final spots = [for (final p in places) ...p.spots];

  final errors = <String>[];
  if (tiers.easy + tiers.medium + tiers.hard != perList) {
    errors.add('kolay + orta + zor = $perList olmalı');
  }
  final usedIn = <String, List<String>>{};
  for (final s in spots) {
    for (final o in s.all) {
      usedIn.putIfAbsent(o, () => []).add(s.id);
    }
  }
  final ids = <String>{};
  for (var i = 0; i < spots.length; i++) {
    final s = spots[i];
    if (!ids.add(s.id)) errors.add('${s.id} iki kez');
    if (s.brief.trim().isEmpty) errors.add('${s.id}: brief yok');
    if (s.intro.trim().isEmpty) errors.add('${s.id}: giriş metni yok');
    if (s.cards.length != 2) errors.add('${s.id}: iki eser kartı olmalı');
    for (final field in _lookFields) {
      if ((s.look[field] ?? '').trim().isEmpty) {
        errors.add('${s.id}: görünümde "$field" yok');
      }
      if (i > 0 && s.look[field] == spots[i - 1].look[field]) {
        errors.add('${spots[i - 1].id} ile ${s.id}: "$field" aynı');
      }
    }
    if (!s.listed) continue;
    if (s.placed) {
      if (s.clutter.isEmpty) errors.add('${s.id}: dağınıklık listesi yok');
      if (s.layout.length != 5 ||
          s.layout.any((row) => row.split(';').length != 5)) {
        errors.add('${s.id}: 5 sıra, her sırada 5 yer olmalı');
      }
      for (final (name, places) in [('A', s.placesA), ('B', s.placesB)]) {
        final spots = {
          for (final p in places)
            ?RegExp(r'^row [1-5], place [1-5](?=: .)').stringMatch(p),
        };
        if (places.length != perList || spots.length != perList) {
          errors.add('${s.id} $name: her nesnenin ayrı bir yeri olmalı');
        }
      }
    }
    for (final (name, list) in [('A', s.a), ('B', s.b)]) {
      if (list.length != perList) {
        errors.add('${s.id} $name: ${list.length} nesne, $perList olmalı');
      }
      final seen = <String>{};
      final kinds = <String, String>{};
      for (final o in list) {
        if (!seen.add(key(o))) errors.add('${s.id} $name: "$o" iki kez');
        final k = kind(o);
        if (kinds.containsKey(k)) {
          errors.add('${s.id} $name: "${kinds[k]}" ile "$o" aynı türden');
        }
        kinds[k] = o;
        for (final w in banned) {
          if (RegExp('\\b$w\\b').hasMatch(key(o))) {
            errors.add('${s.id} $name: "$o" yasak ("$w")');
          }
        }
        final n = usedIn[key(o)]!.length;
        if (n > maxSpots) {
          errors.add(
            '${s.id} $name: "$o" $n sahnede '
            '(${usedIn[key(o)]!.join(' ')}), en çok $maxSpots',
          );
        }
      }
    }
    final shared = s.a.map(key).toSet().intersection(s.b.map(key).toSet());
    if (shared.isNotEmpty) {
      errors.add('${s.id}: A ve B ortak: ${shared.join(', ')}');
    }
  }

  final listed = spots.where((s) => s.listed).toList();
  if (errors.isEmpty) {
    stdout.writeln(
      'Kurallar tamam: ${places.length} yer, ${spots.length} nokta, '
      '${listed.length} noktanın listesi hazır, ${usedIn.length} farklı nesne.',
    );
  } else {
    stdout.writeln('${errors.length} kural hatası:');
    for (final e in errors) {
      stdout.writeln('  - $e');
    }
  }

  if (args.contains('--write')) {
    if (errors.isNotEmpty) {
      stderr.writeln('Hatalar varken dosya yazılmadı.');
      exitCode = 1;
      return;
    }
    File(
      '$_dir/GEMINI_TARIH_V6.md',
    ).writeAsStringSync(_prompt([...listed.where((s) => s.placed)], perList, tiers));
    File('$_dir/TARIH_ICERIK.md').writeAsStringSync(_content(places, tiers));
    stdout.writeln('Yazıldı: GEMINI_TARIH_V6.md, TARIH_ICERIK.md');
  } else if (errors.isNotEmpty) {
    exitCode = 1;
  }
}

/// One object a line, with its place.
String _placed(List<String> list, List<String> places) => [
  for (var i = 0; i < list.length; i++) '${i + 1}. ${list[i]} - ${places[i]}',
].join('\n');

String _numbered(List<String> list) =>
    [for (var i = 0; i < list.length; i++) '${i + 1} ${list[i]}'].join(', ');

/// "1-15", "16-21", "22-25".
({String easy, String medium, String hard}) _ranges(Tiers t) => (
  easy: '1-${t.easy}',
  medium: '${t.easy + 1}-${t.easy + t.medium}',
  hard: '${t.easy + t.medium + 1}-${t.easy + t.medium + t.hard}',
);

String _content(List<Place> places, Tiers t) {
  final r = _ranges(t);
  final b = StringBuffer()
    ..writeln('# Tarihin İzinde: içerik')
    ..writeln()
    ..writeln(
      'Bu dosya `tool/scenes/history_plan.json` dosyasından '
      '`dart run tool/scenes/history_plan.dart --write` ile üretilir. '
      'Metinleri ve nesneleri orada değiştirin, burada değil.',
    )
    ..writeln()
    ..writeln(
      'Her nokta bir sahnedir ve iki bölüm verir: A listesiyle 1. bölüm, '
      'B listesiyle 2. bölüm. Listeler zorluğa göre sıralıdır: '
      '${r.easy} kolay, ${r.medium} orta, ${r.hard} zor.',
    );
  for (final p in places) {
    b
      ..writeln()
      ..writeln('## ${p.title}')
      ..writeln()
      ..writeln('> ${p.intro}')
      ..writeln()
      ..writeln('Dönem: ${p.era}.');
    for (final s in p.spots) {
      b
        ..writeln()
        ..writeln('### ${s.id} · ${s.title}')
        ..writeln()
        ..writeln('**Giriş:** ${s.intro}')
        ..writeln();
      for (var i = 0; i < s.cards.length; i++) {
        b.writeln(
          '- **${i + 1}. bölüm eser kartı, ${s.cards[i].name}:** '
          '${s.cards[i].text}',
        );
      }
      b.writeln();
      if (!s.listed) {
        b.writeln('_Nesne listeleri bu yere sıra gelince hazırlanacak._');
        continue;
      }
      for (final (name, list) in [('A', s.a), ('B', s.b)]) {
        b
          ..writeln('**Liste $name:**')
          ..writeln('- Kolay: ${list.take(t.easy).join(', ')}')
          ..writeln(
            '- Orta: ${list.skip(t.easy).take(t.medium).join(', ')}',
          )
          ..writeln('- Zor: ${list.skip(t.easy + t.medium).join(', ')}')
          ..writeln();
      }
    }
  }
  return b.toString();
}

String _prompt(List<Spot> spots, int n, Tiers t) {
  final r = _ranges(t);
  final b = StringBuffer()
    ..writeln('# Gemini: tarihi yerler (V6)')
    ..writeln()
    ..writeln(
      'Bu dosya `tool/scenes/history_plan.json` dosyasından '
      '`dart run tool/scenes/history_plan.dart --write` ile üretilir. '
      'Nesneleri orada değiştirin, burada değil.',
    )
    ..writeln()
    ..writeln(
      '**V5\'ten farkı:** Görseller gerçekçi, fotoğrafa yakın; kontur '
      'çizgisi yok, her yer net. Her yer gerçek ve tanınır özellikleriyle '
      'çizilir. Nesneler zorluğa göre sıralı: ${r.easy} kolay, ${r.medium} orta, '
      '${r.hard} gerçekten dikkat isteyen.',
    )
    ..writeln()
    ..writeln('## Nasıl kullanılır')
    ..writeln()
    ..writeln('Her nokta için beş mesaj gönderin, her mesajda bir blok:')
    ..writeln()
    ..writeln('1. **`TNN FULL`:** Sahne, A listesindeki $n nesne saklanarak çizilir.')
    ..writeln('2. **`TNN EMPTY`:** Aynı resimden nesneler silinir.')
    ..writeln('3. **`TNN ICONS`:** A listesinin nesneleri tek tek, macenta zemine.')
    ..writeln('4. **`TNN FULL B`:** Boş resme B listesindeki $n yeni nesne saklanır.')
    ..writeln('5. **`TNN ICONS B`:** B listesinin nesneleri tek tek, macenta zemine.')
    ..writeln()
    ..writeln(
      'Beş görseli gönderdiğiniz sırayla `images\\deneme1\\` klasörüne '
      'kaydedin; klasörde yalnızca o noktanın 5 görseli olsun. Adlar önemli '
      'değil, sıra önemli.',
    )
    ..writeln()
    ..writeln('Başlarken:')
    ..writeln('1. Gemini\'de **yeni bir sohbet** açın ve görsel üreten en iyi modeli seçin. Eski resimleri eklemeyin, eski sohbeti kullanmayın.')
    ..writeln('2. Aşağıdaki **kurulum mesajını** gönderin. Gemini yalnızca "Ready" demeli.')
    ..writeln('3. Her nokta için yeni sohbet açın ve kurulum mesajını yeniden gönderin.')
    ..writeln()
    ..writeln(
      '**Çözünürlük:** Görseli "indir / tam boyut" ile kaydedin, ekran '
      'görüntüsü almayın. 1530 × 2720 civarı yeterli.',
    )
    ..writeln()
    ..writeln('**FULL ve FULL B gelince bakın:**')
    ..writeln(
      '- **Yer tanınıyor mu?** Değilse: `This does not look like the place in '
      'the brief. Redraw TNN FULL with its famous features as described.`',
    )
    ..writeln(
      '- **Çizim gibi mi, kontur çizgileri var mı?** `Redraw it realistic, '
      'close to a photograph: real materials and light, no outlines, no '
      'illustration look, sharp everywhere.`',
    )
    ..writeln(
      '- **Nesneler var mı?** Çoğu yoksa: `Many listed objects are missing. '
      'Redraw it with all $n objects in the picture.`',
    )
    ..writeln(
      '- **Hepsi çok mu belli?** `Objects ${r.medium} are too easy: make them '
      'smaller, put them in shade or a quarter behind something. Objects '
      '${r.hard} must need real attention: small, colors matching what is '
      'around them, half hidden. Change nothing else.`',
    )
    ..writeln(
      '- **Nesneler boş zeminde sergilenir gibi mi?** En önemli kontrol bu. '
      'Boş kaldırımda, boş bankta tek başına duruyorlarsa: `The objects are '
      'laid out for show on empty ground. Redraw TNN FULL: fill the '
      'space between the 25 places with the listed clutter, and keep every '
      'object in its given place.`',
    )
    ..writeln(
      '- **Kolay olanlar sırıtıyor mu?** Ortada, parlak, sahneye yapıştırılmış '
      'gibi duruyorsa: `The easy objects stand out too much: let them sit '
      'naturally in the scene, away from the center, in colors that belong '
      'there. Change nothing else.`',
    )
    ..writeln(
      '- **Zor olan hiç görünmüyor mu?** `The iron key is impossible to see: '
      'show a little more of it, the shape must be recognizable. Change '
      'nothing else.`',
    )
    ..writeln(
      '- **Bir nesne iki kez mi?** En sık hata bu; her nesneyi sayın. '
      '`There are two walnuts. Remove the one on the upper shelf, keep the '
      'other. Change nothing else.`',
    )
    ..writeln(
      '- **İki nesne çok mu yakın?** `The astrolabe is too close to the '
      'tray. Move the astrolabe far from every other hidden object. Change '
      'nothing else.`',
    )
    ..writeln(
      '- **Küçükler aynı kutuda mı?** Pusula, yüzük, fındık gibi küçükler '
      'çoğu zaman tek bölmeli kutuya konuyor. `The compass, the ring and the '
      'hazelnut are in the same tray. Leave only the compass there; move the '
      'others to two different places far apart. Change nothing else.`',
    )
    ..writeln(
      '- **Yazı var mı?** Nesnede, tabelada ya da duvar süslemesinde harf '
      'olmamalı: `Remove the letters on the sign: no writing anywhere, '
      'ornaments are patterns only. Change nothing else.`',
    )
    ..writeln(
      '- **İnsan var mı?** `Remove the people: the place is empty. Change '
      'nothing else.` (Heykeller kalabilir.)',
    )
    ..writeln(
      '- **FULL B\'de A listesinden bir nesne mi var?** `Remove the teddy '
      'bear: it is not on this list. Change nothing else.`',
    )
    ..writeln()
    ..writeln(
      '**EMPTY gelince bakın:** Aynı yer mi, listedeki her nesne silinmiş '
      'mi? Tek bir nesne kalsa bile: `Edit the TNN FULL image instead: '
      'remove only the hidden objects, change nothing else.`',
    )
    ..writeln()
    ..writeln(
      '**ICONS ve ICONS B gelince bakın:** Zemin düz macenta mı, nesneler '
      'tek tek ve ayrı mı? Gemini yine bir sahne çizdiyse aynı bloğu tekrar '
      'gönderin.',
    )
    ..writeln()
    ..writeln(
      '**Kurallar:** Markalar, logolar, gerçek kişiler, dini semboller ve '
      'yazı yok. Oyunda domuz yoktur.',
    )
    ..writeln()
    ..writeln('## Kurulum mesajı (tamamını kopyalayın)')
    ..writeln()
    ..writeln('```')
    ..writeln(_setup(n, t))
    ..writeln('```')
    ..writeln()
    ..writeln('## Noktalar')
    ..writeln()
    ..writeln('| Nokta | Yer | Konu |')
    ..writeln('|---|---|---|');
  for (final s in spots) {
    b.writeln('| ${s.id} | ${s.place.title} | ${s.title} |');
  }
  for (final s in spots) {
    b
      ..writeln()
      ..writeln(
        '### ${s.id} · ${s.place.title}: ${s.title}',
      )
      ..writeln();
    final blocks = _blocks(s, n, t);
    for (var i = 0; i < blocks.length; i++) {
      b
        ..writeln('${i + 1}. mesaj:')
        ..writeln()
        ..writeln('```')
        ..writeln(blocks[i])
        ..writeln('```')
        ..writeln();
    }
  }
  return b.toString();
}

String _setup(int n, Tiers t) {
  final r = _ranges(t);
  return '''
You are my illustrator for a mobile hidden-object game set in real
historical places. For each scene I send five commands, one per message,
and you draw exactly one image per command. NN is the scene number.

- "TNN FULL" (with a brief, a layout of $n places and a numbered list A
  of $n objects, each with its own place): draw the scene with every
  object of list A hidden in its place.
- "TNN EMPTY": edit the TNN FULL image and remove the $n objects.
- "TNN ICONS": draw each of the $n list A objects alone on a flat magenta
  background, as a grid: an icon sheet, never a scene.
- "TNN FULL B" (with a numbered list B of $n NEW objects, each with its
  place): edit the TNN EMPTY image and hide the $n list B objects in it.
- "TNN ICONS B": the icon sheet of the $n list B objects, as in FULL B.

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
pile, and all $n are in the picture. Every place is crowded with clutter,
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
${_hiddenRules(n, r)}

EMPTY RULES
An edit, never a new drawing: the TNN FULL image pixel for pixel, with
only the $n objects removed and their spots filled with what would be
behind them. Every one of the $n goes, the small and half-hidden ones
too. Before finishing, go down the list one by one and check each one
is gone. Same framing, colors and light; everything else unchanged.

FULL B RULES
An edit of the TNN EMPTY image, never a new drawing: the same place, the
same camera, the same clutter. Hide the $n objects of list B in it, each
once, with the FULL SCENE RULES and the same difficulty by number. List
B objects are NEW: none of the list A objects appears in FULL B. Add no
clutter of the same kind as a list B object. Count each one at the end:
exactly 1, never two. Everything else unchanged.

ICONS RULES (ICONS and ICONS B)
Not a scene: no room, no floor, no furniture. Background one flat pure
magenta (#FF00FF) everywhere, no gradient, no shadows. The $n objects of
the list, each looking exactly as in its picture (FULL for ICONS, FULL B
for ICONS B), in the same realistic style, like a product photo, but
whole, upright,
unobstructed and in full light, even the hard ones, in a grid of 5
columns and 5 rows in list order, left to right, top to bottom, with
wide magenta gaps so none touch. No text, numbers, labels or frames.

Do not draw anything now. If you understand, reply only with: Ready.''';
}

String _hiddenRules(int n, ({String easy, String medium, String hard}) r) =>
    '''
Hidden objects, painted INTO the scene, never pasted on top:
- All $n, each EXACTLY ONCE, resting on or leaning against something,
  in the scene's light, casting its own shadow, in the scene's style.
- HIDDEN, never displayed: no hidden object stands alone on open
  ground, an empty bench, an empty step or an empty surface. Each one
  sits among clutter of a similar size and similar colors, so the eye
  has to pick it out. Seen from afar, the picture looks like one busy
  place, not like objects laid out for show.
- Difficulty by list number:
  ${r.easy} EASY: found by a careful look, but never on display: sitting
    naturally where such a thing would be, normal size, away from the
    center of attention, in colors that belong to the scene; never
    glowing, never the brightest thing around.
  ${r.medium} MEDIUM: smaller, or in shade, or a quarter behind
    something, or lying on the side.
  ${r.hard} HARD: need real attention: small (about 1/25 of the
    picture's width), colors close to what is around them, or half
    behind something, among clutter of a similar size. The shape is
    still recognizable to a player who knows what to look for.
- ONE OBJECT PER PLACE, the most important rule: each hidden object is
  exactly where its line says, and each of the $n places holds exactly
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
- Complete: before drawing, go through the $n lines and set each object
  in its place. An image missing even one of the $n is wrong.''';

List<String> _blocks(Spot s, int n, Tiers t) {
  final r = _ranges(t);
  final a = _numbered(s.a);
  final bl = _numbered(s.b);
  final rules =
      'Difficulty by number: ${r.easy} easy but never on display, '
      '${r.medium} medium, ${r.hard} hard, needing real attention.\n'
      'One object per place, exactly where its line says, each exactly once, '
      'at its true size, touching no other hidden object, with clutter around '
      'it. No people, no writing.';
  final look =
      'Tall vertical 9:16 portrait, realistic, close to a photograph, no '
      'outlines, sharp everywhere.';
  final layout = [
    for (var i = 0; i < s.layout.length; i++) 'Row ${i + 1}: ${s.layout[i]}.',
  ].join('\n');
  return [
    '${s.id} FULL\n'
        'A completely new picture.\n'
        'Place: ${s.place.title}, ${s.place.era}.\n'
        'Scene brief: ${s.brief}\n'
        'Look: light: ${s.look['light']}. Main colors: '
        '${s.look['colors']}. Camera: ${s.look['camera']}.\n'
        '$look\n\n'
        'Layout of the lower two thirds: five rows, row 1 at the back, row 5 '
        'at the front edge; five places in each row, place 1 at the left, '
        'place 5 at the right; every place is separate from the others.\n'
        '$layout\n'
        'The clutter is only of these kinds: ${s.clutter}. Nothing else lies '
        'in the scene but this clutter and the $n hidden objects.\n'
        'Every place is CROWDED: at least eight pieces of clutter of '
        'different sizes are heaped on it, under it and around it. No bare '
        'table top, seat, shelf or floor. Each hidden object lies between '
        'pieces of clutter that touch it or cover a little of it.\n\n'
        'Hidden objects, list A ($n), each in its own place:\n'
        '${_placed(s.a, s.placesA)}\n\n'
        '$rules\n'
        'Before you finish, go through the $n lines: each object is there, '
        'in its place, and the picture has no second one of it.',
    '${s.id} EMPTY\n'
        'Edit the ${s.id} FULL image you just drew, never a new drawing: '
        'remove these $n objects and fill each spot with what is behind it. '
        'They are in these places:\n'
        '${_placed(s.a, s.placesA)}\n\n'
        'Remove them all, also the small and half-hidden ones and those that '
        'look like part of the clutter. If one is there more than once, '
        'remove every copy. '
        '${s.forgotten.isEmpty ? '' : 'Easily forgotten, so check them twice: ${s.forgotten.join(', ')}. '}'
        'The furniture and the clutter stay, also the things right beside an '
        'object. Remove '
        'nothing else and change nothing else: same framing, same light. '
        'Before you finish, go through the $n lines and check each object is '
        'gone.',
    '${s.id} ICONS\n'
        'An icon sheet, not a scene: the $n hidden objects of ${s.id} FULL, '
        'each alone, whole, upright and in full light, looking exactly as in '
        'that picture: the same colors, the same shape, open or closed as '
        'there, without any writing, on one flat pure magenta (#FF00FF) background, in a '
        'grid of 5 columns and 5 rows in this order: $a. Wide magenta gaps, '
        'no text, no floor, no shadows.',
    '${s.id} FULL B\n'
        'Edit the ${s.id} EMPTY image, never a new drawing: the place, the '
        'camera, the light, the size and every piece of clutter stay exactly '
        'as they are. Add these $n NEW objects, list B, each in its own '
        'place (rows and places as in ${s.id} FULL):\n'
        '${_placed(s.b, s.placesB)}\n\n'
        '$rules\n'
        'Nothing of list A comes back. Before you finish, go through the $n '
        'lines: each object is there, in its place, and the picture has no '
        'second one of it.',
    '${s.id} ICONS B\n'
        'An icon sheet, not a scene: the $n hidden objects of ${s.id} FULL B '
        '(list B), each alone, whole, upright and in full light, looking '
        'exactly as in that picture: the same colors, the same shape, open or '
        'closed as there, without any writing, on one flat pure magenta (#FF00FF) '
        'background, in a grid of 5 columns and 5 rows in this order: $bl. '
        'Wide magenta gaps, no text, no floor, no shadows.',
  ];
}
