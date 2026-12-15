import 'dart:math' as math;

import 'mini_games.dart';

/// How near a tap is to the treasure.
enum Heat {
  cold('Soğuk'),
  mild('Ilık'),
  warm('Sıcak!'),
  hot('Çok sıcak!'),
  found('Buldun!');

  const Heat(this.text);

  final String text;
}

/// A treasure hidden at one spot of a scene, found by taps that tell how
/// near they are. Places are normalized to the scene (0..1).
///
/// Pure Dart and immutable, so every rule is unit-testable.
class TreasureHunt {
  const TreasureHunt._(
    this.spotX,
    this.spotY,
    this.aspect,
    this.taps,
    this.found,
  );

  /// A treasure somewhere inside a scene [aspect] times as tall as wide,
  /// away from its edges.
  factory TreasureHunt.hide(math.Random random, {required double aspect}) =>
      TreasureHunt._(
        0.15 + random.nextDouble() * 0.7,
        0.15 + random.nextDouble() * 0.7,
        aspect,
        const [],
        false,
      );

  /// The treasure, for tests.
  factory TreasureHunt.at(double x, double y, {double aspect = 1}) =>
      TreasureHunt._(x, y, aspect, const [], false);

  final double spotX;
  final double spotY;

  /// The scene's height over its width.
  final double aspect;

  /// The taps so far, with how near each was.
  final List<({double x, double y, Heat heat})> taps;
  final bool found;

  static const int tapsAllowed = 10;

  int get tapsLeft => tapsAllowed - taps.length;
  bool get isOver => found || tapsLeft <= 0;

  /// Distance from the treasure, in scene widths.
  double distanceTo(double x, double y) {
    final dx = x - spotX;
    final dy = (y - spotY) * aspect;
    return math.sqrt(dx * dx + dy * dy);
  }

  static Heat heatAt(double distance) => distance < 0.08
      ? Heat.found
      : distance < 0.16
      ? Heat.hot
      : distance < 0.28
      ? Heat.warm
      : distance < 0.45
      ? Heat.mild
      : Heat.cold;

  /// A tap at ([x], [y]).
  TreasureHunt tap(double x, double y) {
    if (isOver) return this;
    final heat = heatAt(distanceTo(x, y));
    return TreasureHunt._(spotX, spotY, aspect, [
      ...taps,
      (x: x, y: y, heat: heat),
    ], heat == Heat.found);
  }

  /// Gold for a find in [taps] taps, a little for no find.
  static Prize prizeFor({required bool found, required int taps}) =>
      Prize(gold: found ? math.max(40, 120 - (taps - 1) * 10) : 10);

  static int starsFor({required bool found, required int taps}) => !found
      ? 1
      : taps <= 4
      ? 3
      : taps <= 7
      ? 2
      : 1;
}
