import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/mini_games/domain/missing_object.dart';
import 'package:hidden_world/features/mini_games/domain/picture_sudoku.dart';
import 'package:hidden_world/features/mini_games/domain/shadow_match.dart';
import 'package:hidden_world/features/mini_games/domain/treasure_hunt.dart';

List<String> _pictures(int count) => [for (var i = 0; i < count; i++) 'p$i'];

/// Whether [grid] has each picture once in every row, column and box.
bool _valid(List<int> grid) {
  bool allFour(Iterable<int> cells) =>
      cells.map((cell) => grid[cell]).toSet().length == 4;
  for (var i = 0; i < 4; i++) {
    if (!allFour([for (var c = 0; c < 4; c++) i * 4 + c])) return false;
    if (!allFour([for (var r = 0; r < 4; r++) r * 4 + i])) return false;
    final top = i ~/ 2 * 2;
    final left = i % 2 * 2;
    if (!allFour([
      for (var r = top; r < top + 2; r++)
        for (var c = left; c < left + 2; c++) r * 4 + c,
    ])) {
      return false;
    }
  }
  return true;
}

/// Every way to fill [cells], counted.
int _fillings(List<int?> cells) {
  final empty = cells.indexOf(null);
  if (empty == -1) {
    return _valid([for (final c in cells) c!]) ? 1 : 0;
  }
  var count = 0;
  for (var p = 0; p < 4; p++) {
    final next = [...cells]..[empty] = p;
    count += _fillings(next);
  }
  return count;
}

void main() {
  group('picture sudoku', () {
    test('makes valid puzzles with one solution and six givens', () {
      for (var seed = 0; seed < 20; seed++) {
        final puzzle = PictureSudoku.generate(math.Random(seed));
        expect(_valid(puzzle.solution), isTrue, reason: 'seed $seed');
        expect(puzzle.given, hasLength(6));
        for (final cell in puzzle.given) {
          expect(puzzle.cells[cell], puzzle.solution[cell]);
        }
        expect(_fillings(puzzle.cells), 1, reason: 'seed $seed');
      }
    });

    test('keeps right pictures and counts wrong ones', () {
      var puzzle = PictureSudoku.generate(math.Random(1));
      final cell = puzzle.cells.indexOf(null);
      final right = puzzle.solution[cell];
      final wrong = (right + 1) % 4;

      final miss = puzzle.place(cell, wrong);
      expect(miss.right, isFalse);
      expect(miss.next.mistakes, 1);
      expect(miss.next.cells[cell], isNull);

      final hit = miss.next.place(cell, right);
      expect(hit.right, isTrue);
      expect(hit.next.cells[cell], right);
      expect(hit.next.stars, 2);

      puzzle = hit.next;
      for (var i = 0; i < 2; i++) {
        puzzle = puzzle.place(puzzle.cells.indexOf(null), 9).next;
      }
      expect(puzzle.isLost, isTrue);
    });

    test('a hint fills an empty cell rightly, and hints can solve it', () {
      var puzzle = PictureSudoku.generate(math.Random(3));
      final random = math.Random(0);
      while (!puzzle.isSolved) {
        final hint = puzzle.hint(random)!;
        expect(hint.next.cells[hint.cell], puzzle.solution[hint.cell]);
        puzzle = hint.next;
      }
      expect(puzzle.hint(random), isNull);
      expect(puzzle.stars, 3);
      expect(PictureSudoku.prizeFor(3).gold, 180);
      expect(PictureSudoku.prizeFor(1).gold, 90);
    });
  });

  group('missing object', () {
    test('shows more pictures for less time, up to a limit', () {
      expect(MissingObject.countAt(0), 3);
      expect(MissingObject.countAt(4), 7);
      expect(MissingObject.countAt(20), MissingObject.mostCount);
      expect(MissingObject.lookAt(0), const Duration(milliseconds: 3500));
      expect(MissingObject.lookAt(20), const Duration(milliseconds: 1500));
    });

    test('a question hides one shown picture among new ones', () {
      final random = math.Random(9);
      for (var level = 0; level < 8; level++) {
        final question = MissingObject.question(_pictures(14), level, random);
        expect(question.shown, hasLength(MissingObject.countAt(level)));
        expect(question.shown, contains(question.missing));
        expect(question.rest, hasLength(question.shown.length - 1));
        expect(question.rest, isNot(contains(question.missing)));
        expect(question.choices.toSet(), hasLength(4));
        expect(question.choices, contains(question.missing));
        for (final choice in question.choices) {
          if (choice == question.missing) continue;
          expect(question.shown, isNot(contains(choice)));
        }
      }
    });

    test('pays more for more right answers', () {
      expect(MissingObject.prizeFor(0).gold, 45);
      expect(MissingObject.prizeFor(2).gold, 75);
      expect(MissingObject.prizeFor(MissingObject.best).gold, 150);
      expect(MissingObject.starsFor(1), 1);
      expect(MissingObject.starsFor(3), 2);
      expect(MissingObject.starsFor(6), 3);
    });
  });

  group('treasure hunt', () {
    test('tells how near a tap is', () {
      expect(TreasureHunt.heatAt(0.05), Heat.found);
      expect(TreasureHunt.heatAt(0.1), Heat.hot);
      expect(TreasureHunt.heatAt(0.2), Heat.warm);
      expect(TreasureHunt.heatAt(0.35), Heat.mild);
      expect(TreasureHunt.heatAt(0.6), Heat.cold);
    });

    test('counts height by the scene shape', () {
      final tall = TreasureHunt.at(0.5, 0.5, aspect: 2);
      expect(tall.distanceTo(0.5, 0.6), closeTo(0.2, 1e-9));
      expect(tall.distanceTo(0.6, 0.5), closeTo(0.1, 1e-9));
    });

    test('ends on a find or when the taps run out', () {
      var hunt = TreasureHunt.at(0.5, 0.5);
      hunt = hunt.tap(0.9, 0.9);
      expect(hunt.taps.single.heat, Heat.cold);
      expect(hunt.isOver, isFalse);
      hunt = hunt.tap(0.52, 0.5);
      expect(hunt.found, isTrue);
      expect(hunt.isOver, isTrue);
      expect(hunt.tap(0.1, 0.1).taps, hasLength(2));

      var lost = TreasureHunt.at(0.8, 0.8);
      for (var i = 0; i < TreasureHunt.tapsAllowed; i++) {
        lost = lost.tap(0.1, 0.1);
      }
      expect(lost.isOver, isTrue);
      expect(lost.found, isFalse);
    });

    test('hides the treasure away from the edges', () {
      final random = math.Random(4);
      for (var i = 0; i < 50; i++) {
        final hunt = TreasureHunt.hide(random, aspect: 1.5);
        expect(hunt.spotX, inInclusiveRange(0.15, 0.85));
        expect(hunt.spotY, inInclusiveRange(0.15, 0.85));
      }
    });

    test('pays more for fewer taps', () {
      expect(TreasureHunt.prizeFor(found: true, taps: 1).gold, 180);
      expect(TreasureHunt.prizeFor(found: true, taps: 2).gold, 165);
      expect(TreasureHunt.prizeFor(found: true, taps: 10).gold, 60);
      expect(TreasureHunt.prizeFor(found: false, taps: 10).gold, 15);
      expect(TreasureHunt.starsFor(found: true, taps: 3), 3);
      expect(TreasureHunt.starsFor(found: true, taps: 6), 2);
      expect(TreasureHunt.starsFor(found: false, taps: 10), 1);
    });
  });

  group('shadow match', () {
    test('deals rounds with decoy shadows, no picture twice', () {
      final game = ShadowMatch.deal(_pictures(20), math.Random(2));
      expect(game.rounds.map((r) => r.length), [3, 4, 5]);
      expect(game.decoys.map((r) => r.length), [1, 2, 3]);
      final all = [...game.rounds, ...game.decoys].expand((r) => r).toList();
      expect(all.toSet(), hasLength(18));
      expect(ShadowMatch.picturesNeeded, 18);
      expect(game.shadows, hasLength(4));
      for (final decoy in game.decoys.first) {
        expect(game.pictures, isNot(contains(decoy)));
      }
    });

    test('shadows are plain at first, then mirrored and turned', () {
      final game = ShadowMatch.deal(_pictures(20), math.Random(7));
      for (final shadow in [...game.rounds[0], ...game.decoys[0]]) {
        expect(game.lookOf(shadow), (flip: false, turn: 0.0));
      }
      for (final shadow in [...game.rounds[1], ...game.decoys[1]]) {
        expect(game.lookOf(shadow).turn, 0);
      }
      for (final shadow in [...game.rounds[2], ...game.decoys[2]]) {
        final degrees = game.lookOf(shadow).turn.abs() * 180 / math.pi;
        expect(degrees, inInclusiveRange(15, 35));
      }
      final flips = [
        for (var round = 1; round < 3; round++)
          for (final s in [...game.rounds[round], ...game.decoys[round]])
            game.lookOf(s).flip,
      ];
      expect(flips, contains(true));
    });

    test('a picture fits only its own shadow, round after round', () {
      var game = ShadowMatch.deal(_pictures(18), math.Random(5));
      final first = game.pictures;
      final decoy = game.decoys.first.single;
      final wrong = game.drop(first[0], decoy);
      expect(wrong.right, isFalse);
      expect(wrong.next.mistakes, 1);
      game = wrong.next;
      for (final picture in first) {
        final drop = game.drop(picture, picture);
        expect(drop.right, isTrue);
        game = drop.next;
      }
      expect(game.roundDone, isTrue);
      expect(game.isDone, isFalse);
      expect(game.drop(first[0], first[0]).right, isFalse);

      while (!game.isDone) {
        game = game.nextRound();
        for (final picture in game.pictures) {
          game = game.drop(picture, picture).next;
        }
      }
      expect(game.round, 2);
      expect(game.stars, 2);
      expect(identical(game.nextRound(), game), isTrue);
    });

    test('three mistakes end the play', () {
      var game = ShadowMatch.deal(_pictures(18), math.Random(1));
      final picture = game.pictures.first;
      final other = game.shadows.firstWhere((s) => s != picture);
      for (var i = 0; i < ShadowMatch.lives; i++) {
        game = game.drop(picture, other).next;
      }
      expect(game.isLost, isTrue);
      expect(game.drop(picture, picture).right, isFalse);
    });

    test('pays less for each mistake', () {
      expect(ShadowMatch.prizeFor(0).gold, 150);
      expect(ShadowMatch.prizeFor(1).gold, 120);
      expect(ShadowMatch.prizeFor(2).gold, 90);
    });
  });
}
