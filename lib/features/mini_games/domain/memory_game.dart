import 'dart:math' as math;

import 'mini_games.dart';

/// One round of the memory cards: pairs of pictures face down; two are
/// turned at a time, and a pair that matches stays face up.
///
/// Pure Dart and immutable, so every rule is unit-testable.
class MemoryGame {
  MemoryGame._(this.cards, this.open, this.matched, this.moves);

  /// A shuffled deck of [pictures], each twice.
  factory MemoryGame.deal(List<String> pictures, math.Random random) {
    final cards = [...pictures, ...pictures]..shuffle(random);
    return MemoryGame._(List.unmodifiable(cards), const [], const {}, 0);
  }

  /// The picture of each place.
  final List<String> cards;

  /// Places turned up and not matched yet: none, one or two.
  final List<int> open;

  /// Places of the pairs found.
  final Set<int> matched;

  /// Pairs of cards turned so far.
  final int moves;

  int get pairs => cards.length ~/ 2;

  bool get isDone => matched.length == cards.length;

  /// Two cards that do not match are up: they must be turned back first.
  bool get mustHide => open.length == 2;

  bool isUp(int place) => open.contains(place) || matched.contains(place);

  /// Turns the card at [place] up; a second card counts a move, and keeps
  /// both up if they match.
  MemoryGame turn(int place) {
    if (isDone || mustHide || isUp(place)) return this;
    if (open.isEmpty) return MemoryGame._(cards, [place], matched, moves);
    final first = open.single;
    if (cards[first] == cards[place]) {
      return MemoryGame._(cards, const [], {
        ...matched,
        first,
        place,
      }, moves + 1);
    }
    return MemoryGame._(cards, [first, place], matched, moves + 1);
  }

  /// Turns two cards that did not match back down.
  MemoryGame hide() =>
      mustHide ? MemoryGame._(cards, const [], matched, moves) : this;

  /// Stars for a finish: few moves earn more.
  int get stars => moves <= pairs + 4
      ? 3
      : moves <= pairs * 2 + 2
      ? 2
      : 1;

  /// The reward for a finish with [stars].
  static Prize prizeFor(int stars) => Prize(
    gold: switch (stars) {
      3 => 150,
      2 => 110,
      _ => 75,
    },
  );
}
