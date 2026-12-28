import 'dart:math' as math;

/// Where a tile lies: its left upper corner in half tiles, and its [layer].
typedef TilePlace = ({int layer, int x, int y});

typedef _Ways = ({List<int> over, List<int> left, List<int> right});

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
    this.extraHelps = 0,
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

  /// The board with this number of the [boards], round and round, as tangled
  /// as it has to be to need thought: whoever takes every pair in sight and
  /// else whatever comes hardly ever clears it.
  factory RelicTiles.hard(List<String> kinds, int board, math.Random random) =>
      RelicTiles.deal(
        boards[board % boards.length],
        [...kinds]..shuffle(random),
        random,
        tangled: _tangled[board % boards.length],
      );

  /// A quick game on the small board with this number, round and round, with
  /// fewer kinds.
  factory RelicTiles.mini(List<String> kinds, int board, math.Random random) =>
      RelicTiles.deal(
        miniBoards[board % miniBoards.length],
        ([...kinds]..shuffle(random)).take(16).toList(),
        random,
        tangled: 0.6,
      );

  /// How far apart two places are, in half tiles, whatever their layers: up
  /// to 2 they touch or lie on each other.
  static int gap(TilePlace a, TilePlace b) =>
      math.max((a.x - b.x).abs(), (a.y - b.y).abs());

  /// Two of a kind less than this apart look like neighbours.
  static const int apart = 4;

  /// How many tiles of [kinds] on the board have one of their kind closer
  /// than [reach].
  static int crowded(
    List<TilePlace> places,
    List<String> kinds, {
    int reach = apart,
    Set<int> away = const {},
  }) {
    final near = <int>{};
    for (var a = 0; a < places.length; a++) {
      if (away.contains(a)) continue;
      for (var b = a + 1; b < places.length; b++) {
        if (kinds[a] != kinds[b] || away.contains(b)) continue;
        if (gap(places[a], places[b]) < reach) near.addAll([a, b]);
      }
    }
    return near.length;
  }

  /// The most scattered of some ways to deal: touching is worse than near.
  static List<String> _deal(
    List<TilePlace> places,
    Set<int> away,
    List<String> pairs,
    List<String> held,
    math.Random random,
    double tangled,
  ) {
    var best = const <String>[];
    int? least;
    for (var i = 0; i < 24 && least != 0; i++) {
      final dealt = _dealOnce(places, away, pairs, held, random, tangled);
      final near =
          crowded(places, dealt, away: away) +
          crowded(places, dealt, away: away, reach: 3) * 3;
      if (least != null && near >= least) continue;
      least = near;
      best = dealt;
    }
    return best;
  }

  /// Gives kinds out to the places not in [away] while taking them apart as
  /// a player would: two each of [pairs], and one each of [held], which the
  /// tray has already. The tray never fills on the way. Tiles of a kind lie
  /// [apart] if that can be.
  static List<String> _dealOnce(
    List<TilePlace> places,
    Set<int> away,
    List<String> pairs,
    List<String> held,
    math.Random random,
    double tangled,
  ) {
    final dealt = List.filled(places.length, '');
    final taken = {...away};
    final ways = _ways(places);
    bool isFree(int tile) {
      if (taken.contains(tile)) return false;
      final (:over, :left, :right) = ways[tile];
      return over.every(taken.contains) &&
          (left.every(taken.contains) || right.every(taken.contains));
    }

    final fresh = [...pairs]..shuffle(random);
    final lie = <String, List<TilePlace>>{};
    int room(String kind, int tile) => (lie[kind] ?? const [])
        .map((other) => gap(places[tile], other))
        .fold(apart, math.min);
    void put(String kind, int tile) {
      dealt[tile] = kind;
      taken.add(tile);
      lie.putIfAbsent(kind, () => []).add(places[tile]);
    }

    // What the tray holds, and what else was free when it came there.
    final open = <(String, Set<int>)>[for (final kind in held) (kind, {})];
    while (taken.length < places.length) {
      final free = [
        for (var i = 0; i < places.length; i++)
          if (isFree(i)) i,
      ]..shuffle(random);
      final hides = random.nextDouble() < tangled;
      final canOpen = fresh.isNotEmpty && open.length < slots - 1;

      // The best place for the second of a pair: far from the first, and
      // if it hides, not seen yet when that one was taken.
      ((String, Set<int>), int)? close;
      var most = -1;
      for (final held in [...open]..shuffle(random)) {
        final (kind, seen) = held;
        for (final tile in free) {
          final worth =
              room(kind, tile) * 2 + (hides && !seen.contains(tile) ? 3 : 0);
          if (worth <= most) continue;
          most = worth;
          close = (held, tile);
        }
      }
      if (canOpen && (close == null || hides || most < apart * 2 + 3)) {
        final tile = free.first;
        final far = fresh.lastIndexWhere((kind) => room(kind, tile) >= apart);
        final kind = fresh.removeAt(far < 0 ? fresh.length - 1 : far);
        put(kind, tile);
        open.add((kind, free.toSet()));
      } else {
        final (held, tile) = close!;
        open.remove(held);
        put(held.$1, tile);
      }
    }
    return dealt;
  }

  /// What can keep each tile from being taken, found once for each board.
  static final _waysOf = Expando<List<_Ways>>();
  static List<_Ways> _ways(List<TilePlace> places) => _waysOf[places] ??= [
    for (final at in places)
      () {
        List<int> where(bool Function(TilePlace p) test) => [
          for (final (i, p) in places.indexed)
            if ((p.y - at.y).abs() < 2 && test(p)) i,
        ];
        return (
          over: where((p) => p.layer > at.layer && (p.x - at.x).abs() < 2),
          left: where((p) => p.layer == at.layer && p.x == at.x - 2),
          right: where((p) => p.layer == at.layer && p.x == at.x + 2),
        );
      }(),
  ];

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

  /// The ways the tiles can lie, each another shape. Levels take them in
  /// turn, so two that follow each other never look the same.
  static final List<List<TilePlace>> boards = [
    // Two hills.
    _pile(
      3,
      _Twin.leftRight,
      (x, y) => _peak(x.abs() - 0.55, y * 0.75, 6.6, 7.4),
    ),
    // A dome between four minarets.
    _pile(
      8,
      _Twin.leftRight,
      (x, y) => math.max(
        _peak(x, y, 6.4, 6.4),
        _peak((x.abs() - 0.92) * 1.6, (y.abs() - 0.88) * 1.3, 5.2, 6),
      ),
    ),
    // A road that winds from corner to corner.
    _pile(
      5,
      _Twin.turned,
      (x, y) => 5.6 - (x - 0.75 * math.sin(y * 3.4)).abs() * 6.6,
    ),
    // A court with walls around it.
    _pile(2, _Twin.leftRight, (x, y) {
      final out = math.max(x.abs(), y.abs());
      return out < 0.36 ? -1 : 5.4 - (out - 0.72).abs() * 9;
    }),
    // Steps up to one corner.
    _pile(4, _Twin.none, (x, y) => 2.7 + (x - y) * 2.2),
    // Two roads that cross.
    _pile(7, _Twin.leftRight, (x, y) => 5.6 - (x.abs() - y.abs()).abs() * 8.6),
    // Three walls, higher in turn at one and the other end.
    _pile(6, _Twin.none, (x, y) {
      final wall = (y * 1.5).round().clamp(-1, 1);
      return 4 + (wall.isOdd ? x : -x) * 1.9 - (y - wall * 0.68).abs() * 7;
    }),
    // A lozenge.
    _pile(9, _Twin.turned, (x, y) => 6.8 - (x.abs() + y.abs()) * 4.8),
  ];

  /// Small boards, with less than half of the tiles.
  static final List<List<TilePlace>> miniBoards = [
    // A low hill.
    _pile(3, _Twin.leftRight, (x, y) => _peak(x, y, 3.4, 4.6)),
    // Two hills, one over the other.
    _pile(
      5,
      _Twin.leftRight,
      (x, y) => _peak(x * 0.9, y.abs() - 0.5, 3.2, 5.6),
    ),
    // A lozenge.
    _pile(9, _Twin.turned, (x, y) => 3.6 - (x.abs() + y.abs()) * 3.4),
    // Three towers.
    _pile(
      7,
      _Twin.none,
      (x, y) => _peak(
        x - (y * 1.5).round() * 0.45,
        y - (y * 1.5).round() * 0.62,
        3.6,
        7,
      ),
    ),
  ];

  /// How tangled each of the [boards] has to be: then whoever looks at what
  /// opens the most clears one in three without help.
  static const List<double> _tangled = [
    0.75, 0.8, 0.65, 0.8, 0.9, 0.85, 1, 0.7, //
  ];

  /// A hill as high as [top] in the middle, falling by [slope].
  static double _peak(double x, double y, double top, double slope) =>
      top - math.sqrt(x * x + y * y) * slope;

  /// The most tiles on top of each other.
  static const int layers = 6;

  /// Tiles piled up as [height] says, from -1 to 1 across and down. Each
  /// layer lies across the joints of the one below, and its columns are
  /// shifted against each other, so that a tile keeps several others from
  /// being taken.
  static List<TilePlace> _pile(
    int seed,
    _Twin twin,
    double Function(double x, double y) height,
  ) {
    final random = math.Random(seed);
    const right = 2 * columns - 2;
    const bottom = 2 * rows - 2;
    final places = <TilePlace>[];
    var below = <(int, int)>{};
    for (var layer = 0; layer < layers; layer++) {
      final cells = <(int, int)>{};
      List<(int, int)> under((int, int) at) => [
        for (final dx in const [0, 1])
          for (final dy in const [0, 1]) (at.$1 + dx, at.$2 + dy),
      ];
      for (var x = layer.isOdd ? 1 : 0; x <= right; x += 2) {
        for (var y = random.nextInt(2); y <= bottom; y += 2) {
          final both = {
            (x, y),
            if (twin == _Twin.leftRight) (right - x, y),
            if (twin == _Twin.turned) (right - x, bottom - y),
          };
          final high = height(x * 2 / right - 1, y * 2 / bottom - 1);
          final all = [for (final at in both) ...under(at)];
          if (high + random.nextDouble() * 0.6 <= layer ||
              all.toSet().length < all.length ||
              all.any(cells.contains) ||
              (layer > 0 &&
                  both.any(
                    (at) => under(at).where(below.contains).length < 3,
                  ))) {
            continue;
          }
          cells.addAll(all);
          places.addAll([
            for (final (x, y) in both) (layer: layer, x: x, y: y),
          ]);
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

  /// Helps got on the way, over those a level gives.
  final int extraHelps;

  /// As it was before the last tile was taken; null if that cannot be undone.
  final RelicTiles? before;

  int get left => places.length - gone.length;
  bool get isDone => left == 0;
  bool get isLost => tray.length >= slots;
  bool get isOver => isDone || isLost;
  int get helpsLeft => helps + extraHelps - _helpsUsed;
  int get _helpsUsed => hints + undos + shuffles;

  /// Three without help, two with one or two, else one, as when it was lost
  /// on the way.
  int get stars => revived ? 1 : math.max(1, 3 - (_helpsUsed + 1) ~/ 2);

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
      extraHelps: extraHelps,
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
      extraHelps: extraHelps,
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
      extraHelps: extraHelps,
    );
  }

  /// One help more, got in the hint shop.
  RelicTiles oneMoreHelp() => RelicTiles._(
    places,
    kinds,
    tray,
    gone,
    shuffles: shuffles,
    undos: undos,
    hints: hints,
    revived: revived,
    extraHelps: extraHelps + 1,
    before: before,
  );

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
      extraHelps: extraHelps,
    );
  }
}

/// What lies opposite of each tile of a board.
enum _Twin { none, leftRight, turned }
