// Checks the hidden-object plan and writes the Gemini prompt and the
// repetition report from it.
//
//   dart run tool/scenes/scene_plan.dart          # check only
//   dart run tool/scenes/scene_plan.dart --write  # check, then write files
//
// Scenes S01-S11 are already drawn: their one list (used by both pictures)
// is read from GEMINI_PROMPT_V4.md. The "old" part of scene_plan.json gives
// them a new list B, for a second picture drawn on their empty picture
// (GEMINI_ESKI_B.md). Scenes from S12 on come from scene_plan.json, each
// with list A (first picture) and list B (second picture). Rules for new
// scenes, and for the new B lists of old ones:
//   - each list has exactly `objectsPerList` different objects;
//   - A and B share no object;
//   - no two objects of the same kind in one list (same last word);
//   - no banned word;
//   - no object in more than `maxScenesPerObject` scenes, counting S01 on.
// Old scenes only get warnings, in the report.

import 'dart:convert';
import 'dart:io';

const _dir = 'tool/scenes';
const _lookFields = ['light', 'colors', 'camera'];

class Scene {
  Scene(this.id, this.title, this.a, this.b,
      {this.brief = '',
      this.palette = '',
      this.look = const {},
      this.drawn = false,
      this.place = ''});

  final String id;
  final String title;
  final String brief;
  final String palette;

  /// How the picture looks: its light, main colors and camera, so scenes
  /// do not all come out as the same warm wooden room.
  final Map<String, String> look;
  final List<String> a;
  final List<String> b;
  final bool drawn;

  /// For an old scene with a new list B: what its empty picture shows.
  final String place;

  /// An old scene whose second picture gets a list of its own.
  bool get newB => drawn && place.isNotEmpty;

  int get number => int.parse(id.substring(1));
  Set<String> get all => {...a.map(key), ...b.map(key)};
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

List<Scene> _drawnScenes() {
  final md = File('$_dir/GEMINI_PROMPT_V4.md').readAsStringSync();
  final head = RegExp(r'^### (S\d\d) · (.+?) · klasör', multiLine: true);
  final titles = {
    for (final m in head.allMatches(md)) m.group(1)!: m.group(2)!,
  };
  final full = RegExp(r'^(S\d\d) FULL\nScene brief: .*\nHidden objects \(\d+\): (.*)$',
      multiLine: true);
  final out = <Scene>[];
  for (final m in full.allMatches(md)) {
    final id = m.group(1)!;
    if (int.parse(id.substring(1)) > 11) continue;
    final items = m
        .group(2)!
        .replaceFirst(RegExp(r'\.$'), '')
        .split(RegExp(r',\s*'))
        .map((s) => s.replaceFirst(RegExp(r'^\d+ '), '').trim())
        .toList();
    out.add(Scene(id, titles[id] ?? id, items, items, drawn: true));
  }
  return out;
}

void main(List<String> args) {
  final plan = jsonDecode(File('$_dir/scene_plan.json').readAsStringSync())
      as Map<String, dynamic>;
  final rules = plan['rules'] as Map<String, dynamic>;
  final perList = rules['objectsPerList'] as int;
  final maxScenes = rules['maxScenesPerObject'] as int;
  final banned = (rules['banned'] as List).cast<String>();

  final oldPlan = [
    for (final o in ((plan['old'] ?? []) as List).cast<Map<String, dynamic>>())
      (o['id'] as String, o['place'] as String, (o['b'] as List).cast<String>()),
  ];
  final drawn = {for (final s in _drawnScenes()) s.id: s};
  for (final (id, place, b) in oldPlan) {
    final s = drawn[id];
    if (s == null) throw StateError('$id is not a drawn scene');
    drawn[id] = Scene(s.id, s.title, s.a, b, drawn: true, place: place);
  }

  final scenes = [
    ...drawn.values,
    for (final s in (plan['scenes'] as List).cast<Map<String, dynamic>>())
      Scene(
        s['id'] as String,
        s['title'] as String,
        (s['a'] as List).cast<String>(),
        (s['b'] as List).cast<String>(),
        brief: s['brief'] as String,
        palette: s['palette'] as String,
        look: ((s['look'] ?? <String, dynamic>{}) as Map)
            .cast<String, String>(),
      ),
  ]..sort((x, y) => x.number.compareTo(y.number));

  final usedIn = <String, List<String>>{};
  for (final s in scenes) {
    for (final o in s.all) {
      usedIn.putIfAbsent(o, () => []).add(s.id);
    }
  }

  final errors = <String>[];
  void checkLists(Scene s, List<(String, List<String>)> lists) {
    for (final (name, list) in lists) {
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
      }
      for (final o in list.map(key)) {
        final n = usedIn[o]!.length;
        if (n > maxScenes) {
          errors.add('${s.id} $name: "$o" $n sahnede '
              '(${usedIn[o]!.join(' ')}), en çok $maxScenes');
        }
      }
    }
    final shared = s.a.map(key).toSet().intersection(s.b.map(key).toSet());
    if (shared.isNotEmpty) {
      errors.add('${s.id}: A ve B ortak: ${shared.join(', ')}');
    }
  }

  final newScenes = scenes.where((s) => !s.drawn).toList();
  for (var i = 0; i < newScenes.length; i++) {
    final s = newScenes[i];
    for (final field in _lookFields) {
      if ((s.look[field] ?? '').trim().isEmpty) {
        errors.add('${s.id}: görünümde "$field" yok');
      }
    }
    if (i > 0) {
      final prev = newScenes[i - 1];
      for (final field in _lookFields) {
        if (s.look[field] != null && s.look[field] == prev.look[field]) {
          errors.add('${prev.id} ile ${s.id}: "$field" aynı');
        }
      }
    }
    checkLists(s, [('A', s.a), ('B', s.b)]);
  }
  // An old scene keeps its list A as drawn; only its new list B is held to
  // the rules.
  for (final s in scenes.where((s) => s.newB)) {
    checkLists(s, [('B', s.b)]);
  }

  if (errors.isEmpty) {
    stdout.writeln('Kurallar tamam: ${scenes.length} sahne, '
        '${usedIn.length} farklı nesne.');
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
    File('$_dir/TEKRAR_RAPORU.md')
        .writeAsStringSync(_report(scenes, usedIn, maxScenes));
    File('$_dir/GEMINI_PROMPT_V5.md').writeAsStringSync(
        _prompt(scenes.where((s) => !s.drawn).toList(), perList));
    final order = [for (final (id, _, _) in oldPlan) id];
    File('$_dir/GEMINI_ESKI_B.md').writeAsStringSync(_promptOld(
        [for (final id in order) scenes.firstWhere((s) => s.id == id)],
        perList));
    stdout.writeln(
        'Yazıldı: TEKRAR_RAPORU.md, GEMINI_PROMPT_V5.md, GEMINI_ESKI_B.md');
  } else if (errors.isNotEmpty) {
    exitCode = 1;
  }
}

String _report(
    List<Scene> scenes, Map<String, List<String>> usedIn, int maxScenes) {
  final b = StringBuffer()
    ..writeln('# Nesne tekrar raporu')
    ..writeln()
    ..writeln('`dart run tool/scenes/scene_plan.dart --write` ile üretilir; '
        'elle düzenlemeyin.')
    ..writeln()
    ..writeln('Sahne başına iki liste vardır: A ilk çizimde, B ikinci çizimde '
        'saklanır. Çizilmiş eski sahnelerde (S01–S11) iki çizim de aynı '
        'listeyi kullanır; yeni B listesi yazılanlarınki (GEMINI_ESKI_B.md) '
        'burada sayılır. Kural: bir nesne en çok $maxScenes sahnede.')
    ..writeln()
    ..writeln('## Sahneler')
    ..writeln()
    ..writeln('| Sahne | Konu | Farklı nesne | Başka sahnede de olan | '
        'Sınırı aşan |')
    ..writeln('|---|---|---|---|---|');
  for (final s in scenes) {
    final shared = s.all.where((o) => usedIn[o]!.length > 1).length;
    final over = s.all.where((o) => usedIn[o]!.length > maxScenes).length;
    b.writeln('| ${s.id} | ${s.title} | ${s.all.length} | $shared | $over |');
  }
  final top = usedIn.entries.where((e) => e.value.length > 1).toList()
    ..sort((x, y) => y.value.length.compareTo(x.value.length));
  b
    ..writeln()
    ..writeln('## Birden çok sahnede geçen nesneler')
    ..writeln()
    ..writeln('| Nesne | Sahne sayısı | Sahneler |')
    ..writeln('|---|---|---|');
  for (final e in top) {
    b.writeln('| ${e.key} | ${e.value.length} | ${e.value.join(', ')} |');
  }
  final old = scenes.where((s) => s.drawn).toList()
    ..sort((x, y) => _repeatScore(y, usedIn) - _repeatScore(x, usedIn));
  b
    ..writeln()
    ..writeln('## Eski sahnelerde yenileme sırası')
    ..writeln()
    ..writeln('İkinci çizimi (FULL B) yeni bir B listesiyle yeniden çizilecek '
        'sahneler, tekrarı en çok olandan başlayarak. Puan: sahnedeki her '
        'nesnenin (A listesi) geçtiği diğer sahne sayılarının toplamı.')
    ..writeln()
    ..writeln('| Sıra | Sahne | Konu | Puan | En çok tekrar edenler | '
        'Yeni B listesi |')
    ..writeln('|---|---|---|---|---|---|');
  for (var i = 0; i < old.length; i++) {
    final s = old[i];
    final worst = s.a.map(key).toList()
      ..sort((x, y) => usedIn[y]!.length - usedIn[x]!.length);
    final names = worst
        .where((o) => usedIn[o]!.length > 1)
        .take(5)
        .map((o) => '$o (${usedIn[o]!.length})')
        .join(', ');
    b.writeln('| ${i + 1} | ${s.id} | ${s.title} | '
        '${_repeatScore(s, usedIn)} | $names | ${s.newB ? 'var' : 'yok'} |');
  }
  return b.toString();
}

int _repeatScore(Scene s, Map<String, List<String>> usedIn) =>
    s.a.map(key).fold(0, (sum, o) => sum + usedIn[o]!.length - 1);

String _numbered(List<String> list) =>
    [for (var i = 0; i < list.length; i++) '${i + 1} ${list[i]}'].join(', ');

String _prompt(List<Scene> scenes, int n) {
  final first = scenes.first.id;
  final last = scenes.last.id;
  final b = StringBuffer()
    ..writeln('# Gemini: yeni sahneler, iki ayrı nesne listesi (V5)')
    ..writeln()
    ..writeln('Bu dosya `tool/scenes/scene_plan.json` dosyasından '
        '`dart run tool/scenes/scene_plan.dart --write` ile üretilir. '
        'Nesneleri orada değiştirin, burada değil.')
    ..writeln()
    ..writeln('**V4.3\'ten farkı:** İkinci çizim (FULL B) artık aynı $n nesneyi '
        'değil, **$n yeni nesneyi** saklar. Böylece bir sahne tekrar '
        'geldiğinde oyuncu başka nesneler arar. Yeni nesnelerin ikonları için '
        'beşinci bir mesaj (ICONS B) var. Diğer kurallar V4.3 ile aynı.')
    ..writeln()
    ..writeln('**Görünüm:** Sahneler birbirine benzemesin diye her sahnenin '
        'kendi ışığı, ana renkleri ve kamera açısı var (FULL mesajındaki '
        '"Look" satırı). Art arda iki sahnede bunlar aynı olamaz; araç '
        'denetler.')
    ..writeln()
    ..writeln('**Nesne kuralları** (araç denetler): her listede $n farklı nesne; '
        'A ve B ortak nesne içermez; bir listede aynı türden iki nesne '
        'olmaz; bir nesne en çok 3 sahnede geçer.')
    ..writeln()
    ..writeln('## Nasıl kullanılır')
    ..writeln()
    ..writeln('Her sahne için beş mesaj gönderin, her mesajda bir blok:')
    ..writeln()
    ..writeln('1. **`SNN FULL`:** Sahne, A listesindeki $n nesne saklanarak '
        'çizilir.')
    ..writeln('2. **`SNN EMPTY`:** Aynı resimden nesneler silinir.')
    ..writeln('3. **`SNN ICONS`:** A listesinin nesneleri tek tek, macenta '
        'zemine.')
    ..writeln('4. **`SNN FULL B`:** Boş resme B listesindeki $n **yeni** '
        'nesne saklanır.')
    ..writeln('5. **`SNN ICONS B`:** B listesinin nesneleri tek tek, macenta '
        'zemine.')
    ..writeln()
    ..writeln('Beş görseli gönderdiğiniz sırayla `images\\sahneNN\\` '
        'klasörüne kaydedin. Adlar önemli değil, sıra önemli.')
    ..writeln()
    ..writeln('Başlarken:')
    ..writeln('1. Gemini\'de **yeni bir sohbet** açın ve görsel üreten en iyi '
        'modeli seçin.')
    ..writeln('2. Aşağıdaki **kurulum mesajını** gönderin. Gemini yalnızca '
        '"Ready" demeli.')
    ..writeln('3. Her 2 sahnede bir yeni sohbet açın ve kurulum mesajını '
        'yeniden gönderin (mesaj sayısı arttı).')
    ..writeln()
    ..writeln('**Çözünürlük:** Görseli "indir / tam boyut" ile kaydedin, '
        'ekran görüntüsü almayın. 1530 × 2720 civarı yeterli.')
    ..writeln()
    ..writeln('**FULL ve FULL B gelince bakın:**')
    ..writeln('- **Konu doğru mu?** Değilse: `This is not the place in the '
        'brief. Redraw SNN FULL as described.`')
    ..writeln('- **Nesneler var mı?** Çoğu yoksa: `Many listed objects are '
        'missing. Redraw it with all $n objects hidden in the picture.`')
    ..writeln('- **Fazla mı belli?** `Hide the objects better: tuck some half '
        'behind other things, match their colors to what is around them, put '
        'some in shadow.`')
    ..writeln('- **Bir nesne iki kez mi?** En sık hata bu; her nesneyi '
        'sayın, kavanoz ve çerçevelerin içine de bakın. `There are two walnuts. '
        'Remove the one on the upper shelf, keep the other. Change nothing '
        'else.`')
    ..writeln('- **İki nesne birbirine değiyor ya da çok mu yakın?** Aynı '
        'rafta, basamakta ya da sandıkta iki nesne olmamalı. `The astrolabe '
        'is too close to the rolled carpet. Move the astrolabe to another '
        'place, far from every other hidden object. Change nothing else.`')
    ..writeln('- **Bir nesnenin üstünde yazı var mı?** `Remove the word on '
        'the honey pot: no letters or words on any hidden object. Change '
        'nothing else.`')
    ..writeln('- **Bir nesne dağınık mı?** Fazla parça ya da başka şeylere '
        'uzanan uzun ip, kablo varsa: `The tin can phone must be only two '
        'cans joined by one short string, in one place. Remove the extra '
        'can and the long strings. Change nothing else.`')
    ..writeln('- **FULL B\'de A listesinden bir nesne mi var?** `Remove the '
        'teddy bear: it is not on this list. Change nothing else.` (Oyuncu o '
        'turda onu aramaz ama yine de kafa karıştırır.)')
    ..writeln('- **Renkler soluk mu?** `Make the colors vivid and saturated, '
        'like a polished mobile game.`')
    ..writeln('- **Yine kahverengi ahşap bir oda mı?** Sahnenin "Look" '
        'satırındaki ışık, renk ve açı tutmuyorsa: `Redraw SNN FULL with the '
        'Look of the scene: its light, its main colors and its camera. Brown '
        'wood must not fill the picture.`')
    ..writeln()
    ..writeln('**EMPTY gelince bakın:** Oda aynı oda mı, listedeki her nesne '
        'silinmiş mi? Tek bir nesne kalsa bile: `Edit the SNN FULL image instead: remove only the hidden '
        'objects, change nothing else.`')
    ..writeln()
    ..writeln('**ICONS ve ICONS B gelince bakın:** Zemin düz macenta mı, '
        'nesneler tek tek ve ayrı mı? Gemini yine bir sahne çizdiyse aynı '
        'bloğu tekrar gönderin.')
    ..writeln()
    ..writeln('**Telif hakkı:** Gerçek karakterler, gerçek film afişleri, '
        'markalar ve logolar kullanılmaz. Oyunda domuz yoktur.')
    ..writeln()
    ..writeln('## Kurulum mesajı (tamamını kopyalayın)')
    ..writeln()
    ..writeln('```')
    ..writeln(_setup(n))
    ..writeln('```')
    ..writeln()
    ..writeln('## Sahneler: $first–$last')
    ..writeln()
    ..writeln('| Sahne | Konu | Klasör |')
    ..writeln('|---|---|---|');
  for (final s in scenes) {
    b.writeln('| ${s.id} | ${s.title} | `sahne${s.id.substring(1)}` |');
  }
  for (final s in scenes) {
    b
      ..writeln()
      ..writeln('### ${s.id} · ${s.title} · klasör `sahne${s.id.substring(1)}`')
      ..writeln();
    final blocks = _blocks(s, n);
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

String _setup(int n) => '''
You are my illustrator for a mobile hidden-object game. For each scene I
send five commands, one per message, and you draw exactly one image per
command. NN is the scene number.

- "SNN FULL" (with a brief and a numbered list A of $n objects): draw the
  scene with all $n objects of list A HIDDEN in it.
- "SNN EMPTY": edit the SNN FULL image and remove the $n objects.
- "SNN ICONS": draw each of the $n list A objects alone on a flat magenta
  background, as a grid: an icon sheet, never a scene.
- "SNN FULL B" (with a numbered list B of $n NEW objects): edit the SNN
  EMPTY image and hide the $n list B objects in it.
- "SNN ICONS B": the icon sheet of the $n list B objects, as in FULL B.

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
${_hiddenRules(n)}

EMPTY RULES
An edit, never a new drawing: the SNN FULL image pixel for pixel, with
only the $n objects removed and their spots filled with what would be
behind them. Every one of the $n goes, the small and half-hidden ones
too. Before finishing, go down the list one by one and check each one
is gone; one left behind spoils the game. Same framing, colors and light; everything else unchanged.

FULL B RULES
An edit of the SNN EMPTY image, never a new drawing: the same room, the
same camera, the same clutter. Hide the $n objects of list B in it, each
once, with the FULL SCENE RULES. List B objects are NEW: none of the list A
objects appears in FULL B. Add no clutter of the same kind as a list B
object. Keep them apart as in FULL: none touching another. Count each
one at the end: exactly 1, never two. Everything else unchanged.

ICONS RULES (ICONS and ICONS B)
Not a scene: no room, no floor, no furniture. Background one flat pure
magenta (#FF00FF) everywhere, no gradient, no shadows. The $n objects of
the list, each looking exactly as in its picture (FULL for ICONS, FULL B
for ICONS B) but whole, upright and unobstructed, in a grid of 5 columns
and 5 rows in list order, left to right, top to bottom, with wide magenta
gaps so none touch. No text, numbers, labels or frames.

Do not draw anything now. If you understand, reply only with: Ready.''';

List<String> _blocks(Scene s, int n) {
  final a = _numbered(s.a);
  final bl = _numbered(s.b);
  return [
    '${s.id} FULL\n'
        'Scene brief: ${s.brief} Palette: ${s.palette}.\n'
        'Look: light: ${s.look['light']}. Main colors: '
        '${s.look['colors']}. Camera: ${s.look['camera']}.\n'
        'Hidden objects, list A ($n): $a.\n'
        'Tall vertical 9:16 portrait. Vivid saturated colors. Hide all $n '
        'objects with craft in this exact place, never side by side.\n'
        'Before drawing, choose a spot for each of the $n objects; skip '
        'none. $apart $noText $unique\n'
        'Checklist, all $n must be in the picture, once each: $a.',
    '${s.id} EMPTY\n'
        'Edit the ${s.id} FULL image you just drew: remove every one of these '
        '$n hidden objects, the small and half-hidden ones too, none left '
        'behind: $a. Fill each spot with what is behind it. Remove nothing '
        'else and change nothing else. Before you finish, go down the list '
        'one by one and check each one is gone.',
    '${s.id} ICONS\n'
        'An icon sheet, not a scene: the $n hidden objects of ${s.id} FULL, '
        'each alone, whole and upright, looking exactly as in that picture, '
        'on one flat pure magenta (#FF00FF) background, in a grid of 5 '
        'columns and 5 rows in this order: $a. Wide magenta gaps, no text, '
        'no floor, no shadows.',
    '${s.id} FULL B\n'
        'Edit the ${s.id} EMPTY image, which has none of the list A objects: '
        'keep the room, the camera, the light, the colors, the size and every '
        'piece of clutter exactly as they are, and hide these $n NEW objects in it, list B '
        '($n): $bl.\n'
        'None of the list A objects of ${s.id} FULL may appear. Hide the $n '
        'with craft, never side by side, lit and shaded like the room, spread '
        'over the whole picture, a third easy, a third medium, a third hard. '
        '$apart $noText $unique\n'
        'Checklist, all $n must be in the picture, once each: $bl.',
    '${s.id} ICONS B\n'
        'An icon sheet, not a scene: the $n hidden objects of ${s.id} FULL B '
        '(list B), each alone, whole and upright, looking exactly as in that '
        'picture, on one flat pure magenta (#FF00FF) background, in a grid of '
        '5 columns and 5 rows in this order: $bl. Wide magenta gaps, no text, '
        'no floor, no shadows.',
  ];
}

const apart = 'Keep every hidden object far from the others: none '
    'touching or overlapping another, never two on the same shelf, step, '
    'crate or seat, at least 1/10 of the picture\'s width apart. Each '
    'hidden object is one compact piece in one spot, with only the parts '
    'it needs (a tin can phone is two cans), and no long string, cord or '
    'rope reaching other things. Last step: look around each hidden '
    'object; if another hidden object is near it, move one of them away.';
const noText = 'No writing on any hidden object: no letters or words on '
    'a book, a jar, a box, a label or a sign.';
const unique = 'Exactly one of each: nothing else in the picture of the '
    'same kind as a hidden object (no second pair, no second copy, no '
    'look-alike, none inside a jar, a box or a frame). The clutter never repeats a hidden object: no bowl or '
    'pile of the same fruit or nut, no row of the same bottles, no spare '
    'one on another shelf. Last step before you finish: count each listed '
    'object in the picture; every count must be exactly 1.';

String _hiddenRules(int n) => '''
Hidden objects, painted INTO the scene, never pasted on top:
- All $n, each EXACTLY ONCE, resting on or leaning against something.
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
  An image missing even one of the $n is wrong.''';

String _promptOld(List<Scene> scenes, int n) {
  final b = StringBuffer()
    ..writeln('# Gemini: eski sahnelere yeni nesne listesi (B)')
    ..writeln()
    ..writeln('Bu dosya `tool/scenes/scene_plan.json` dosyasının "old" '
        'kısmından `dart run tool/scenes/scene_plan.dart --write` ile '
        'üretilir. Nesneleri orada değiştirin, burada değil.')
    ..writeln()
    ..writeln('Eski sahnelerin (S01–S11) ikinci çizimi bugün aynı $n nesneyi '
        'başka yerlerde saklıyor. Burada her eski sahnenin **boş resmine** '
        '$n **yeni** nesne saklanır; oyunun 3. ve 4. turunda oyuncu bu '
        'yeni nesneleri arar. Boş resim zaten var, bu yüzden her sahne için '
        'yalnızca **iki görsel** çizilir.')
    ..writeln()
    ..writeln('## Nasıl kullanılır')
    ..writeln()
    ..writeln('1. Gemini\'de **yeni bir sohbet** açın ve görsel üreten en iyi '
        'modeli seçin.')
    ..writeln('2. Aşağıdaki **kurulum mesajını** gönderin. Gemini yalnızca '
        '"Ready" demeli.')
    ..writeln('3. Her sahne için iki mesaj gönderin:')
    ..writeln('   1. Sahnenin boş resmini yükleyin '
        '(`images\\eski_bos\\sNN_bos.jpg`) ve **aynı mesaja** `SNN FULL B` '
        'bloğunu yapıştırın. Çıkan resmi kaydedin.')
    ..writeln('   2. `SNN ICONS B` bloğunu gönderin. Çıkan ikon sayfasını '
        'kaydedin.')
    ..writeln('4. İki görseli bu sırayla (önce FULL B, sonra ICONS B) '
        '`images\\deneme1` klasörüne kaydedin. Adlar önemli değil, sıra '
        'önemli. Birkaç sahneyi birlikte verebilirsiniz; hangi sahneler '
        'olduğunu yazmanız yeter.')
    ..writeln('5. Her 3 sahnede bir yeni sohbet açın ve kurulum mesajını '
        'yeniden gönderin.')
    ..writeln()
    ..writeln('**Çözünürlük:** Görseli "indir / tam boyut" ile kaydedin, '
        'ekran görüntüsü almayın.')
    ..writeln()
    ..writeln('**FULL B gelince bakın:**')
    ..writeln('- **Oda aynı oda mı?** En önemli kontrol bu. Oda, eşyalar, '
        'açı, ışık ve renkler yüklediğiniz resimle aynı olmalı; yalnızca '
        'nesneler eklenmiş olmalı. Değiştiyse: `You changed the room. Edit '
        'the picture I uploaded instead: keep everything exactly as it is, '
        'only add the $n hidden objects. Redraw SNN FULL B.`')
    ..writeln('- **Nesneler var mı?** Çoğu yoksa: `Many listed objects are '
        'missing. Redraw it with all $n objects hidden in the picture.`')
    ..writeln('- **Fazla mı belli?** `Hide the objects better: tuck some half '
        'behind other things, match their colors to what is around them, put '
        'some in shadow.`')
    ..writeln('- **Bir nesne iki kez mi?** En sık hata bu; her nesneyi '
        'sayın, kavanoz ve çerçevelerin içine de bakın. `There are two '
        'hazelnuts. Remove the one on the upper shelf, keep the other. Change '
        'nothing else.`')
    ..writeln('- **İki nesne birbirine değiyor ya da çok mu yakın?** Aynı '
        'rafta, basamakta ya da sandıkta iki nesne olmamalı. `The magnet is '
        'too close to the periscope. Move the magnet to another place, far '
        'from every other hidden object. Change nothing else.`')
    ..writeln('- **Bir nesnenin üstünde yazı var mı?** `Remove the word on '
        'the honey pot: no letters or words on any hidden object. Change '
        'nothing else.`')
    ..writeln('- **Bir nesne dağınık mı?** Fazla parça ya da başka şeylere '
        'uzanan uzun ip, kablo varsa: `The tin can phone must be only two '
        'cans joined by one short string, in one place. Remove the extra '
        'can and the long strings. Change nothing else.`')
    ..writeln('- **Sahnenin eski nesnelerinden biri mi var?** Bloğun '
        '"None of these old objects" kısmındaki bir nesne çizildiyse: '
        '`Remove the teddy bear: it is not on this list. Change nothing '
        'else.`')
    ..writeln()
    ..writeln('**ICONS B gelince bakın:** Zemin düz macenta mı, nesneler tek '
        'tek ve ayrı mı, sayı $n mi? Gemini yine bir sahne çizdiyse aynı '
        'bloğu tekrar gönderin.')
    ..writeln()
    ..writeln('**Telif hakkı:** Gerçek karakterler, gerçek film afişleri, '
        'markalar ve logolar kullanılmaz. Oyunda domuz yoktur.')
    ..writeln()
    ..writeln('## Kurulum mesajı (tamamını kopyalayın)')
    ..writeln()
    ..writeln('```')
    ..writeln(_setupOld(n))
    ..writeln('```')
    ..writeln()
    ..writeln('## Sahneler, çizim sırasıyla')
    ..writeln()
    ..writeln('Sıra, en çok tekrar eden nesneleri olan sahneden başlar.')
    ..writeln()
    ..writeln('| Sıra | Sahne | Konu | Yüklenecek boş resim |')
    ..writeln('|---|---|---|---|');
  for (var i = 0; i < scenes.length; i++) {
    final s = scenes[i];
    b.writeln('| ${i + 1} | ${s.id} | ${s.title} | '
        '`images\\eski_bos\\${s.id.toLowerCase()}_bos.jpg` |');
  }
  for (final s in scenes) {
    b
      ..writeln()
      ..writeln('### ${s.id} · ${s.title} · boş resim '
          '`${s.id.toLowerCase()}_bos.jpg`')
      ..writeln();
    final blocks = _blocksOld(s, n);
    for (var i = 0; i < blocks.length; i++) {
      b
        ..writeln(i == 0
            ? '1. mesaj (boş resmi de ekleyin):'
            : '${i + 1}. mesaj:')
        ..writeln()
        ..writeln('```')
        ..writeln(blocks[i])
        ..writeln('```')
        ..writeln();
    }
  }
  return b.toString();
}

String _setupOld(int n) => '''
You are my illustrator for a mobile hidden-object game. For each scene I
upload its EMPTY picture: a finished place with no hidden objects in it.
Then I send two commands, one per message, and you draw exactly one image
per command. NN is the scene number.

- "SNN FULL B" (sent with the uploaded EMPTY picture and a numbered list B
  of $n objects): edit the uploaded picture and hide the $n list B objects
  in it.
- "SNN ICONS B": draw each of the $n list B objects alone on a flat magenta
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
${_hiddenRules(n)}
- Old objects: each command names objects the scene had before; none of
  them may appear.

ICONS B RULES
Not a scene: no room, no floor, no furniture. Background one flat pure
magenta (#FF00FF) everywhere, no gradient, no shadows. The $n objects of
the list, each looking exactly as in its picture in FULL B
but whole, upright and unobstructed, in a grid of 5 columns
and 5 rows in list order, left to right, top to bottom, with wide magenta
gaps so none touch. No text, numbers, labels or frames.

Do not draw anything now. If you understand, reply only with: Ready.''';

List<String> _blocksOld(Scene s, int n) {
  final a = s.a.join(', ');
  final bl = _numbered(s.b);
  return [
    '${s.id} FULL B\n'
        'The picture I uploaded is the empty picture of this place: '
        '${s.place}. Edit it: keep the '
        'place, the camera, the light, the colors, the size and every piece '
        'of clutter exactly as they are, and hide these $n NEW objects in '
        'it, list B ($n): $bl.\n'
        'None of these old objects of this scene may appear: $a.\n'
        'Hide the $n with craft, never side by side, lit and shaded like the '
        'place, spread over the whole picture, a third easy, a third medium, '
        'a third hard. Before drawing, choose a spot for each of the $n '
        'objects; skip none. $apart $noText $unique\n'
        'Checklist, all $n must be in the picture, once each: $bl.',
    '${s.id} ICONS B\n'
        'An icon sheet, not a scene: the $n hidden objects of ${s.id} FULL B '
        '(list B), each alone, whole and upright, looking exactly as in that '
        'picture, on one flat pure magenta (#FF00FF) background, in a grid of '
        '5 columns and 5 rows in this order: $bl. Wide magenta gaps, no text, '
        'no floor, no shadows.',
  ];
}
