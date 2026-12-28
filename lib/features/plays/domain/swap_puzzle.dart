import 'dart:math' as math;

/// A picture cut into tiles that have changed places: they are swapped
/// until each is where it belongs. A tile in its place stays; tiles that
/// belong side by side and lie so stick together and move as one.
///
/// Pure Dart and immutable, so every rule is unit-testable.
class SwapPuzzle {
  const SwapPuzzle._(
    this.columns,
    this.rows,
    this.pieces,
    this.moves,
    this.par,
  );

  /// A shuffled puzzle with no piece in its place and none joined to another.
  factory SwapPuzzle.deal(math.Random random, {int columns = 4, int rows = 5}) {
    // About every fourth shuffle has no two that belong together side by side.
    while (true) {
      final puzzle = SwapPuzzle._shuffled(random, columns, rows);
      if (!puzzle._anyJoined) return puzzle;
    }
  }

  factory SwapPuzzle._shuffled(math.Random random, int columns, int rows) {
    final pieces = List.generate(columns * rows, (i) => i);
    // One long ring of pieces (Sattolo's shuffle): none stays at home.
    for (var i = pieces.length - 1; i > 0; i--) {
      final j = random.nextInt(i);
      final piece = pieces[i];
      pieces[i] = pieces[j];
      pieces[j] = piece;
    }
    // Such a ring takes one swap less than it has pieces.
    return SwapPuzzle._(
      columns,
      rows,
      List.unmodifiable(pieces),
      0,
      pieces.length - 1,
    );
  }

  final int columns;
  final int rows;

  /// The piece in each place, row by row; piece n belongs in place n.
  final List<int> pieces;
  final int moves;

  /// The fewest swaps that solve it.
  final int par;

  bool isHome(int place) => pieces[place] == place;

  int get homeCount => [
    for (var place = 0; place < pieces.length; place++)
      if (isHome(place)) place,
  ].length;

  bool get isDone => homeCount == pieces.length;

  /// The places whose pieces move together with the one in [place]: those
  /// joined to it, neighbours in the picture that lie side by side.
  Set<int> groupOf(int place) {
    final group = {place};
    final open = [place];
    while (open.isNotEmpty) {
      final at = open.removeLast();
      for (final next in _neighbours(at)) {
        if (!group.contains(next) && joined(at, next)) {
          group.add(next);
          open.add(next);
        }
      }
    }
    return group;
  }

  /// Whether the pieces in the neighbouring places [a] and [b] are
  /// neighbours in the picture the same way round.
  bool joined(int a, int b) {
    final p = pieces[a];
    final q = pieces[b];
    return p ~/ columns - q ~/ columns == a ~/ columns - b ~/ columns &&
        p % columns - q % columns == a % columns - b % columns;
  }

  bool get _anyJoined => [
    for (var place = 0; place < pieces.length; place++)
      for (final next in _neighbours(place)) joined(place, next),
  ].contains(true);

  Iterable<int> _neighbours(int place) => [
    if (place % columns > 0) place - 1,
    if (place % columns < columns - 1) place + 1,
    if (place >= columns) place - columns,
    if (place < pieces.length - columns) place + columns,
  ];

  /// Moves the piece in place [a], with all that sticks to it, so that it
  /// comes to place [b]; the pieces there take the places left free.
  /// Nothing happens when it would leave the board or cover a piece at
  /// home.
  SwapPuzzle swap(int a, int b) {
    if (a == b || isHome(a)) return this;
    final group = groupOf(a);
    final down = b ~/ columns - a ~/ columns;
    final right = b % columns - a % columns;
    final to = <int, int>{};
    for (final from in group) {
      final row = from ~/ columns + down;
      final column = from % columns + right;
      if (row < 0 || row >= rows || column < 0 || column >= columns) {
        return this;
      }
      final place = row * columns + column;
      if (isHome(place)) return this;
      to[from] = place;
    }
    final next = [...pieces];
    final freed = group.difference(to.values.toSet()).toList()..sort();
    final pushed = to.values.toSet().difference(group).toList()..sort();
    for (var i = 0; i < freed.length; i++) {
      next[freed[i]] = pieces[pushed[i]];
    }
    to.forEach((from, place) => next[place] = pieces[from]);
    return SwapPuzzle._(columns, rows, List.unmodifiable(next), moves + 1, par);
  }

  /// Puts one piece where it belongs, for a hint; it counts no move.
  SwapPuzzle hint() {
    for (var place = 0; place < pieces.length; place++) {
      if (!isHome(place)) return _swapped(place, pieces.indexOf(place), moves);
    }
    return this;
  }

  /// A swap astray now and then still earns all the stars.
  int get stars => moves <= par + 6
      ? 3
      : moves <= par + 20
      ? 2
      : 1;

  SwapPuzzle _swapped(int a, int b, int moves) {
    final next = [...pieces];
    next[a] = pieces[b];
    next[b] = pieces[a];
    return SwapPuzzle._(columns, rows, List.unmodifiable(next), moves, par);
  }
}
