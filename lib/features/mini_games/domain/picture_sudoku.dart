import 'dart:math' as math;

import 'mini_games.dart';

/// A 4 x 4 sudoku with pictures for numbers: each picture once in every
/// row, column and 2 x 2 box. Pictures are numbered 0 to 3.
///
/// Pure Dart and immutable, so every rule is unit-testable.
class PictureSudoku {
  PictureSudoku._(this.solution, this.given, this.cells, this.mistakes);

  /// A new puzzle with a single solution and [givens] cells shown.
  factory PictureSudoku.generate(math.Random random, {int givens = 6}) {
    final solution = _solved(random);
    // Cells are taken away while the puzzle keeps one solution.
    final shown = List<int?>.of(solution);
    final order = List.generate(size * size, (i) => i)..shuffle(random);
    var left = size * size;
    for (final cell in order) {
      if (left <= givens) break;
      final kept = shown[cell];
      shown[cell] = null;
      if (_solutions(shown, 2) == 1) {
        left--;
      } else {
        shown[cell] = kept;
      }
    }
    return PictureSudoku._(
      List.unmodifiable(solution),
      {
        for (var cell = 0; cell < shown.length; cell++)
          if (shown[cell] != null) cell,
      },
      List.unmodifiable(shown),
      0,
    );
  }

  static const int size = 4;

  /// Mistakes that end the play.
  static const int lives = 3;

  /// The picture of each cell, row by row, when solved.
  final List<int> solution;

  /// Cells shown from the start.
  final Set<int> given;

  /// The pictures placed so far; null for an empty cell.
  final List<int?> cells;
  final int mistakes;

  bool get isSolved => !cells.contains(null);
  bool get isLost => mistakes >= lives;

  /// Puts [picture] in [cell]: kept if right, counted as a mistake if not.
  ({PictureSudoku next, bool right}) place(int cell, int picture) {
    if (cells[cell] != null || isLost || isSolved) {
      return (next: this, right: false);
    }
    if (solution[cell] != picture) {
      return (
        next: PictureSudoku._(solution, given, cells, mistakes + 1),
        right: false,
      );
    }
    final next = [...cells]..[cell] = picture;
    return (
      next: PictureSudoku._(solution, given, List.unmodifiable(next), mistakes),
      right: true,
    );
  }

  /// An empty cell filled in for a hint; null when none is left.
  ({PictureSudoku next, int cell})? hint(math.Random random) {
    final empty = [
      for (var cell = 0; cell < cells.length; cell++)
        if (cells[cell] == null) cell,
    ];
    if (empty.isEmpty) return null;
    final cell = empty[random.nextInt(empty.length)];
    return (next: place(cell, solution[cell]).next, cell: cell);
  }

  /// Stars for a finish: one less for each mistake.
  int get stars => math.max(1, 3 - mistakes);

  static Prize prizeFor(int stars) => Prize(
    gold: switch (stars) {
      3 => 180,
      2 => 135,
      _ => 90,
    },
  );

  /// A full grid: a known one with its pictures, rows and columns shuffled
  /// in ways that keep it valid.
  static List<int> _solved(math.Random random) {
    const base = [
      [0, 1, 2, 3],
      [2, 3, 0, 1],
      [1, 0, 3, 2],
      [3, 2, 1, 0],
    ];
    final symbols = [0, 1, 2, 3]..shuffle(random);
    List<int> order() {
      final bands = [0, 1]..shuffle(random);
      return [
        for (final band in bands)
          ...([0, 1]..shuffle(random)).map((i) => band * 2 + i),
      ];
    }

    final rows = order();
    final columns = order();
    final flip = random.nextBool();
    return [
      for (final r in rows)
        for (final c in columns) symbols[flip ? base[c][r] : base[r][c]],
    ];
  }

  /// Solutions of [grid], counted up to [limit].
  static int _solutions(List<int?> grid, int limit) {
    final empty = grid.indexOf(null);
    if (empty == -1) return 1;
    var found = 0;
    for (var picture = 0; picture < size; picture++) {
      if (!_fits(grid, empty, picture)) continue;
      grid[empty] = picture;
      found += _solutions(grid, limit - found);
      grid[empty] = null;
      if (found >= limit) break;
    }
    return found;
  }

  static bool _fits(List<int?> grid, int cell, int picture) {
    final row = cell ~/ size;
    final column = cell % size;
    for (var i = 0; i < size; i++) {
      if (grid[row * size + i] == picture) return false;
      if (grid[i * size + column] == picture) return false;
    }
    final top = row ~/ 2 * 2;
    final left = column ~/ 2 * 2;
    for (var r = top; r < top + 2; r++) {
      for (var c = left; c < left + 2; c++) {
        if (grid[r * size + c] == picture) return false;
      }
    }
    return true;
  }
}
