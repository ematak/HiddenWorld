import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

/// One difference: the part [area] of the scene, normalized to it, looks
/// otherwise in one of the pictures, the upper one when [onTop].
typedef Difference = ({Rect area, bool onTop});

/// Two pictures of a place that are not quite the same.
///
/// Pure Dart and immutable, so every rule is unit-testable.
class DifferencesGame {
  const DifferencesGame({
    required this.differences,
    this.found = const {},
    this.misses = 0,
    this.extraLives = 0,
  });

  /// A difference in each of [areas]; which picture has the changed part
  /// is drawn by lot, so that a second play is not the same.
  factory DifferencesGame.deal(List<Rect> areas, math.Random random) =>
      DifferencesGame(
        differences: List.unmodifiable([
          for (final area in [...areas]..shuffle(random))
            (area: area, onTop: random.nextBool()),
        ]),
      );

  static const int lives = 5;

  final List<Difference> differences;

  /// Indices of the differences found.
  final Set<int> found;
  final int misses;

  /// Won back after the last one was lost.
  final int extraLives;

  int get livesLeft => math.max(0, lives + extraLives - misses);
  bool get isDone => found.length == differences.length;
  bool get isLost => livesLeft == 0 && !isDone;

  /// A tap at [point], in either picture.
  ({DifferencesGame next, int? hit}) tap(Offset point) {
    if (isDone || isLost) return (next: this, hit: null);
    int? nearest;
    var best = double.infinity;
    var onFound = false;
    for (final (i, difference) in differences.indexed) {
      final area = difference.area;
      // Some room round it, for fingers.
      if (!area.inflate(0.015).contains(point)) continue;
      if (found.contains(i)) {
        onFound = true;
        continue;
      }
      final distance = (area.center - point).distanceSquared;
      if (distance < best) {
        best = distance;
        nearest = i;
      }
    }
    if (nearest != null) {
      return (next: _with(found: {...found, nearest}), hit: nearest);
    }
    // A second tap on what is found already is no mistake.
    if (onFound) return (next: this, hit: null);
    return (next: _with(misses: misses + 1), hit: null);
  }

  /// Nothing found for too long: it costs a life, like a wrong tap.
  DifferencesGame lapse() =>
      isDone || isLost ? this : _with(misses: misses + 1);

  /// Goes on with one more life.
  DifferencesGame revive() => isLost ? _with(extraLives: extraLives + 1) : this;

  /// One not found yet, for a hint.
  int? get unfound {
    for (var i = 0; i < differences.length; i++) {
      if (!found.contains(i)) return i;
    }
    return null;
  }

  int get stars => misses == 0
      ? 3
      : misses <= 2
      ? 2
      : 1;

  DifferencesGame _with({Set<int>? found, int? misses, int? extraLives}) =>
      DifferencesGame(
        differences: differences,
        found: found ?? this.found,
        misses: misses ?? this.misses,
        extraLives: extraLives ?? this.extraLives,
      );
}
