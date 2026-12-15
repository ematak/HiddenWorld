import 'dart:math' as math;

import 'mini_games.dart';

/// How a shadow is drawn: mirrored, turned, or both. The shape has to be
/// known by its outline, not by how the picture stands.
typedef ShadowLook = ({bool flip, double turn});

/// Pictures matched to their shadows, round after round. Each round has
/// one picture more, shadows of pictures that are not there, and from the
/// second round shadows mirrored and turned. Three mistakes end the play.
///
/// Pure Dart and immutable, so every rule is unit-testable.
class ShadowMatch {
  const ShadowMatch._(
    this.rounds,
    this.decoys,
    this.looks,
    this.round,
    this.placed,
    this.mistakes,
  );

  /// The rounds from [pool], no picture twice in a game.
  factory ShadowMatch.deal(List<String> pool, math.Random random) {
    final pictures = [...pool]..shuffle(random);
    var next = 0;
    List<String> take(int count) {
      final taken = List<String>.unmodifiable(pictures.skip(next).take(count));
      next += count;
      return taken;
    }

    final rounds = <List<String>>[];
    final decoys = <List<String>>[];
    final looks = <String, ShadowLook>{};
    for (var round = 0; round < roundSizes.length; round++) {
      rounds.add(take(roundSizes[round]));
      decoys.add(take(decoysPerRound[round]));
      for (final shadow in [...rounds.last, ...decoys.last]) {
        looks[shadow] = _lookFor(round, random);
      }
    }
    return ShadowMatch._(
      List.unmodifiable(rounds),
      List.unmodifiable(decoys),
      Map.unmodifiable(looks),
      0,
      const {},
      0,
    );
  }

  static const List<int> roundSizes = [3, 4, 5];

  /// Shadows of no picture of the round, so the last one is no giveaway.
  static const List<int> decoysPerRound = [1, 2, 3];

  /// Mistakes that end the play.
  static const int lives = 3;

  /// Pictures needed for a game.
  static int get picturesNeeded =>
      [...roundSizes, ...decoysPerRound].reduce((a, b) => a + b);

  /// Plain in the first round; then half mirrored; in the last, also
  /// turned by 15 to 35 degrees either way.
  static ShadowLook _lookFor(int round, math.Random random) {
    if (round == 0) return (flip: false, turn: 0);
    final flip = random.nextBool();
    if (round == 1) return (flip: flip, turn: 0);
    final degrees = 15 + random.nextDouble() * 20;
    final sign = random.nextBool() ? 1 : -1;
    return (flip: flip, turn: sign * degrees * math.pi / 180);
  }

  final List<List<String>> rounds;
  final List<List<String>> decoys;
  final Map<String, ShadowLook> looks;
  final int round;

  /// Pictures of this round already on their shadows.
  final Set<String> placed;
  final int mistakes;

  List<String> get pictures => rounds[round];

  /// Every shadow of this round: the pictures' and the decoys'.
  List<String> get shadows => [...rounds[round], ...decoys[round]];

  ShadowLook lookOf(String shadow) => looks[shadow] ?? (flip: false, turn: 0);

  bool get roundDone => placed.length == pictures.length;
  bool get isDone => round == rounds.length - 1 && roundDone;
  bool get isLost => mistakes >= lives;

  /// [picture] dropped on the shadow of [shadow].
  ({ShadowMatch next, bool right}) drop(String picture, String shadow) {
    if (placed.contains(picture) || roundDone || isLost) {
      return (next: this, right: false);
    }
    if (picture != shadow) {
      return (next: _with(mistakes: mistakes + 1), right: false);
    }
    return (next: _with(placed: {...placed, picture}), right: true);
  }

  /// The next round, once this one is done.
  ShadowMatch nextRound() =>
      roundDone && !isDone ? _with(round: round + 1, placed: const {}) : this;

  ShadowMatch _with({int? round, Set<String>? placed, int? mistakes}) =>
      ShadowMatch._(
        rounds,
        decoys,
        looks,
        round ?? this.round,
        placed ?? this.placed,
        mistakes ?? this.mistakes,
      );

  int get stars => math.max(1, 3 - mistakes);

  static Prize prizeFor(int mistakes) =>
      Prize(gold: math.max(60, 100 - 20 * mistakes));
}
