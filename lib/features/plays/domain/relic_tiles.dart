import 'dart:math' as math;

/// Where a tile lies: its left upper corner in half tiles, and its [layer].
typedef TilePlace = ({int layer, int x, int y});

/// Mahjong with a tray of four: a tile can be taken if nothing lies on it
/// and its left or its right side is open. It goes to the tray, where two of
/// a kind leave together; the tray full of four different ones is the end.
///
/// Pure Dart and immutable, so every rule is unit-testable.
class RelicTiles {
  const RelicTiles._(
    this.places,
    this.kinds,
    this.tray,
    this.gone, {
    this.shuffles = 0,
    this.undos = 0,
    this.hints = 0,
    this.revived = false,
    this.before,
  });

  /// Tiles of [kinds] on [places], in pairs, dealt so that there is a way
  /// through. The share [tangled] of the pairs cannot be seen as a pair at
  /// first: the more, the harder.
  factory RelicTiles.deal(
    List<TilePlace> places,
    List<String> kinds,
    math.Random random, {
    double tangled = 0.5,
  }) => RelicTiles._(
    places,
    List.unmodifiable(
      _deal(
        places,
        const {},
        [for (var i = 0; i < places.length ~/ 2; i++) kinds[i % kinds.length]],
        const [],
        random,
        tangled,
      ),
    ),
    const [],
    const {},
  );

  /// One of the [boards], as tangled as it has to be to need thought:
  /// whoever takes every pair in sight and else whatever comes hardly ever
  /// clears it. Whoever looks at what opens the most clears one in three, and
  /// with the four helps three in four.
  factory RelicTiles.hard(List<String> kinds, math.Random random) =>
      RelicTiles.deal(
        boards[random.nextInt(boards.length)],
        [...kinds]..shuffle(random),
        random,
        tangled: 0.8,
      );

  /// Gives kinds out to the places not in [away] while taking them apart as
  /// a player would: two each of [pairs], and one each of [held], which the
  /// tray has already. The tray never fills on the way.
  static List<String> _deal(
    List<TilePlace> places,
    Set<int> away,
    List<String> pairs,
    List<String> held,
    math.Random random,
    double tangled,
  ) {
    final dealt = List.filled(places.length, '');
    final taken = {...away};
    final fresh = [...pairs]..shuffle(random);
    // What the tray holds, and what else was free when it came there.
    final open = <(String, Set<int>)>[for (final kind in held) (kind, {})];
    while (taken.length < places.length) {
      final free = [
        for (var i = 0; i < places.length; i++)
          if (_isFree(places, taken, i)) i,
      ]..shuffle(random);
      final hides = random.nextDouble() < tangled;
      if (fresh.isNotEmpty &&
          (open.isEmpty || (open.length < slots - 1 && hides))) {
        final tile = free.first;
        dealt[tile] = fresh.removeLast();
        taken.add(tile);
        open.add((dealt[tile], free.toSet()));
      } else {
        final (kind, seen) = open.removeAt(random.nextInt(open.length));
        final tile = hides
            ? free.firstWhere(
                (i) => !seen.contains(i),
                orElse: () => free.first,
              )
            : free.first;
        dealt[tile] = kind;
        taken.add(tile);
      }
    }
    return dealt;
  }

  static bool _isFree(List<TilePlace> places, Set<int> away, int tile) {
    if (away.contains(tile)) return false;
    final at = places[tile];
    var left = true;
    var right = true;
    for (var i = 0; i < places.length; i++) {
      final other = places[i];
      if (other.layer < at.layer || (other.y - at.y).abs() >= 2) continue;
      final dx = other.x - at.x;
      if (dx > 2 || dx < -2 || i == tile || away.contains(i)) continue;
      if (other.layer > at.layer) {
        if (dx.abs() < 2) return false;
      } else if (dx == -2) {
        left = false;
      } else if (dx == 2) {
        right = false;
      }
    }
    return left || right;
  }

  /// Places in the tray.
  static const int slots = 4;

  /// Helps in a game: hints, tiles put back and mixing all take from these.
  static const int helps = 4;

  /// Tiles across and down, of the whole board.
  static const int columns = 7;
  static const int rows = 8;

  /// The ways the tiles can lie: heaps that look good and are not too long.
  static final List<List<TilePlace>> boards = [
    for (final seed in const [0, 3, 5, 6, 7, 8, 9, 11]) heap(seed),
  ];

  /// The most tiles on top of each other.
  static const int layers = 6;

  /// A heap of tiles, the same on its left and right, drawn from [seed]:
  /// one to four hills on a full table. Each layer lies across the joints of
  /// the one below, and its columns are shifted against each other, so that
  /// a tile keeps several others from being taken.
  static List<TilePlace> heap(int seed) {
    final random = math.Random(seed);
    const middle = columns - 1.0;
    final hills = [
      for (var i = 0; i < 2 + random.nextInt(2); i++)
        (
          // How far from the middle, and how far down.
          x: i == 0 && random.nextBool() ? 0.0 : 1.5 + random.nextDouble() * 3,
          y: 2.5 + random.nextDouble() * (2 * rows - 7),
          top: layers - 0.4 - (i == 0 ? 0 : random.nextDouble() * 1.5),
        ),
    ];
    double height(int x, int y) => hills
        .map((hill) {
          final dx = (x - middle).abs() - hill.x;
          final dy = (y - hill.y) * 0.8;
          return hill.top - math.sqrt(dx * dx + dy * dy) * 0.95;
        })
        .reduce(math.max);

    final places = <TilePlace>[];
    var below = <(int, int)>{};
    for (var layer = 0; layer < layers; layer++) {
      final cells = <(int, int)>{};
      for (var x = layer.isOdd ? 1 : 0; x <= middle; x += 2) {
        for (var y = random.nextInt(2); y <= 2 * rows - 2; y += 2) {
          final under = [
            for (final dx in const [0, 1])
              for (final dy in const [0, 1])
                if (below.contains((x + dx, y + dy))) 1,
          ].length;
          final lies = layer == 0
              ? height(x, y) > -0.6 || random.nextDouble() < 0.4
              : under >= 3 && height(x, y) + random.nextDouble() > layer;
          if (!lies) continue;
          for (final at in {x, 2 * columns - 2 - x}) {
            places.add((layer: layer, x: at, y: y));
            cells.addAll([
              for (final dx in const [0, 1])
                for (final dy in const [0, 1]) (at + dx, y + dy),
            ]);
          }
        }
      }
      below = cells;
    }
    // Tiles come in pairs: one of the uppermost goes if one is too many.
    if (places.length.isOdd) places.removeLast();
    return List.unmodifiable(places);
  }

  final List<TilePlace> places;

  /// What is on each tile.
  final List<String> kinds;

  /// What the tray holds, no two of a kind.
  final List<int> tray;

  /// What left it.
  final Set<int> gone;

  final int shuffles;
  final int undos;
  final int hints;

  /// It went on after it was lost.
  final bool revived;

  /// As it was before the last tile was taken; null if that cannot be undone.
  final RelicTiles? before;

  int get left => places.length - gone.length;
  bool get isDone => left == 0;
  bool get isLost => tray.length >= slots;
  bool get isOver => isDone || isLost;
  int get helpsLeft => helps - hints - undos - shuffles;

  /// Three without help, two with one or two, else one, as when it was lost
  /// on the way.
  int get stars => revived ? 1 : 3 - (helps - helpsLeft + 1) ~/ 2;

  bool onBoard(int tile) => !gone.contains(tile) && !tray.contains(tile);

  /// What is not on the board any more.
  Set<int> get away => {...gone, ...tray};

  /// The tiles on the board in the order to draw them, seen from the upper
  /// left: a tile shows its right and its lower side, and a neighbour of the
  /// same height there hides them. Else it would seem to lie on top of it.
  List<int> get fromBelow =>
      [
        for (var i = 0; i < places.length; i++)
          if (onBoard(i)) i,
      ]..sort((a, b) {
        final p = places[a];
        final q = places[b];
        if (p.layer != q.layer) return p.layer - q.layer;
        return p.x != q.x ? p.x - q.x : p.y - q.y;
      });

  bool isFree(int tile) => _isFree(places, away, tile);

  /// What keeps [tile] from being taken: all that lies on it, or else its
  /// neighbours at both sides.
  List<int> blockers(int tile) {
    if (isFree(tile)) return const [];
    final away = this.away;
    final at = places[tile];
    final near = [
      for (var i = 0; i < places.length; i++)
        if (i != tile && !away.contains(i) && (places[i].y - at.y).abs() < 2) i,
    ];
    final over = [
      for (final i in near)
        if (places[i].layer > at.layer && (places[i].x - at.x).abs() < 2) i,
    ];
    if (over.isNotEmpty) return over;
    return [
      for (final i in near)
        if (places[i].layer == at.layer && (places[i].x - at.x).abs() == 2) i,
    ];
  }

  /// The one in the tray that [tile] would leave with.
  int? partnerOf(int tile) =>
      tray.where((other) => kinds[other] == kinds[tile]).firstOrNull;

  /// Takes [tile] to the tray.
  RelicTiles take(int tile) {
    if (isOver || !isFree(tile)) return this;
    final partner = partnerOf(tile);
    return RelicTiles._(
      places,
      kinds,
      partner == null
          ? [...tray, tile]
          : [
              for (final other in tray)
                if (other != partner) other,
            ],
      partner == null ? gone : {...gone, tile, partner},
      shuffles: shuffles,
      undos: undos,
      hints: hints,
      revived: revived,
      before: this,
    );
  }

  bool get canUndo => !isOver && helpsLeft > 0 && before != null;

  /// Puts the last tile back.
  RelicTiles undo() {
    final before = this.before;
    if (!canUndo || before == null) return this;
    return RelicTiles._(
      places,
      kinds,
      before.tray,
      before.gone,
      shuffles: shuffles,
      undos: undos + 1,
      hints: hints,
      revived: revived,
      before: before.before,
    );
  }

  /// The pair a hint takes away, wherever it is: one for the tray if that
  /// holds any, and the least covered.
  (int, int)? get hint {
    if (isOver || helpsLeft == 0) return null;
    (int, int)? best;
    var least = 1 << 30;
    for (var a = 0; a < places.length; a++) {
      if (gone.contains(a)) continue;
      for (var b = a + 1; b < places.length; b++) {
        if (gone.contains(b) || kinds[a] != kinds[b]) continue;
        var cost = blockers(a).length + blockers(b).length;
        if (tray.contains(a)) cost = blockers(b).length - 100;
        if (tray.contains(b)) cost = blockers(a).length - 100;
        if (cost < least) {
          least = cost;
          best = (a, b);
        }
      }
    }
    return best;
  }

  RelicTiles useHint() {
    final pair = hint;
    if (pair == null) return this;
    final (a, b) = pair;
    return RelicTiles._(
      places,
      kinds,
      [
        for (final tile in tray)
          if (tile != a && tile != b) tile,
      ],
      {...gone, a, b},
      shuffles: shuffles,
      undos: undos,
      hints: hints + 1,
      revived: revived,
    );
  }

  bool get canShuffle => !isOver && helpsLeft > 0;

  /// Mixes what is still on the board, again with a way through.
  RelicTiles shuffle(math.Random random) {
    if (!canShuffle) return this;
    return _mixed(random, tray, shuffles: shuffles + 1, revived: revived);
  }

  /// Goes on after a full tray: its tiles go back where they lay, and all
  /// are mixed. It takes none of the helps.
  RelicTiles revive(math.Random random) => isLost
      ? _mixed(random, const [], shuffles: shuffles, revived: true)
      : this;

  /// All but what is in [tray] dealt again on the board.
  RelicTiles _mixed(
    math.Random random,
    List<int> tray, {
    required int shuffles,
    required bool revived,
  }) {
    final away = {...gone, ...tray};
    final held = [for (final tile in tray) kinds[tile]];
    final names = [
      for (var i = 0; i < places.length; i++)
        if (!away.contains(i)) kinds[i],
    ];
    held.forEach(names.remove);
    names.sort();
    final dealt = _deal(
      places,
      away,
      [for (var i = 0; i < names.length; i += 2) names[i]],
      held,
      random,
      0.3,
    );
    return RelicTiles._(
      places,
      List.unmodifiable([
        for (var i = 0; i < kinds.length; i++)
          dealt[i].isEmpty ? kinds[i] : dealt[i],
      ]),
      tray,
      gone,
      shuffles: shuffles,
      undos: undos,
      hints: hints,
      revived: revived,
    );
  }
}
