import 'dart:math' as math;

import 'mini_games.dart';

/// One word of the word game: the name of a pictured object, put together
/// from its own letters, shuffled.
///
/// Pure Dart and immutable, so every rule is unit-testable.
class WordPuzzle {
  WordPuzzle._(this.answer, this.tiles, this.slots, this.revealed);

  /// [name] to guess, in capitals; its letters are shuffled by [random]
  /// into tiles. Spaces are no letters: they split the words.
  factory WordPuzzle.of(String name, math.Random random) {
    final answer = turkishUpper(name.trim());
    final letters = [
      for (final char in answer.split(''))
        if (char != ' ') char,
    ];
    final tiles = [...letters];
    // Never handed out already in order, when it can be helped.
    for (var tries = 0; tries < 6; tries++) {
      tiles.shuffle(random);
      if (tiles.join() != letters.join()) break;
    }
    return WordPuzzle._(
      answer,
      List.unmodifiable(tiles),
      List.filled(letters.length, null),
      const {},
    );
  }

  /// The name, in capitals, with its spaces.
  final String answer;

  /// The letters to place, shuffled.
  final List<String> tiles;

  /// For each letter of the answer, the tile placed there.
  final List<int?> slots;

  /// Places given away by a hint: right, and fixed.
  final Set<int> revealed;

  /// The answer's letters, without spaces.
  List<String> get letters => [
    for (final char in answer.split(''))
      if (char != ' ') char,
  ];

  /// Letters in each word of the answer, for the boxes.
  List<int> get wordLengths => [
    for (final word in answer.split(' '))
      if (word.isNotEmpty) word.length,
  ];

  bool isUsed(int tile) => slots.contains(tile);

  bool get isFull => !slots.contains(null);

  bool get isRight =>
      isFull &&
      [for (final tile in slots) tiles[tile!]].join() == letters.join();

  /// The letter shown in [slot], or null while it is empty.
  String? letterAt(int slot) => switch (slots[slot]) {
    final tile? => tiles[tile],
    null => null,
  };

  /// Puts [tile] in the first empty place.
  WordPuzzle place(int tile) {
    final free = slots.indexOf(null);
    if (free == -1 || isUsed(tile)) return this;
    return _with(free, tile);
  }

  /// Takes the letter in [slot] back, unless a hint put it there.
  WordPuzzle takeBack(int slot) {
    if (revealed.contains(slot) || slots[slot] == null) return this;
    return _with(slot, null);
  }

  /// Takes back every letter not put there by a hint: a wrong answer.
  WordPuzzle clearWrong() {
    final next = [...slots];
    for (var slot = 0; slot < next.length; slot++) {
      if (!revealed.contains(slot)) next[slot] = null;
    }
    return WordPuzzle._(answer, tiles, List.unmodifiable(next), revealed);
  }

  /// Puts the right letter in the first place that does not have it; null
  /// when every place is right already.
  WordPuzzle? reveal() {
    final letters = this.letters;
    for (var slot = 0; slot < letters.length; slot++) {
      if (letterAt(slot) == letters[slot]) continue;
      // A free tile with that letter, else one in a wrong place, else
      // one in a right place not fixed by a hint.
      final want = letters[slot];
      int? pick(bool Function(int at) movable) {
        for (var t = 0; t < tiles.length; t++) {
          if (tiles[t] != want) continue;
          final at = slots.indexOf(t);
          if (at == -1) return t;
          if (at != slot && !revealed.contains(at) && movable(at)) return t;
        }
        return null;
      }

      final tile =
          pick((_) => false) ??
          pick((at) => letterAt(at) != letters[at]) ??
          pick((_) => true);
      if (tile == null) return null;
      final next = [...slots];
      final from = next.indexOf(tile);
      if (from != -1) next[from] = null;
      next[slot] = tile;
      return WordPuzzle._(answer, tiles, List.unmodifiable(next), {
        ...revealed,
        slot,
      });
    }
    return null;
  }

  WordPuzzle _with(int slot, int? tile) {
    final next = [...slots]..[slot] = tile;
    return WordPuzzle._(answer, tiles, List.unmodifiable(next), revealed);
  }

  /// Words a round asks for.
  static const int perRound = 5;

  /// Names short enough to fit the boxes on a phone.
  static bool fits(String name) {
    final words = name.trim().split(' ');
    return words.length <= 2 &&
        words.every((word) => word.isNotEmpty && word.length <= 9) &&
        name.replaceAll(' ', '').length >= 3;
  }

  /// The reward for [right] words of a round.
  static Prize prizeFor(int right) => Prize(gold: 30 + 10 * right);
}
