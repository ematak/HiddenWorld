import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/plays/domain/differences.dart';
import 'package:hidden_world/features/plays/domain/relic_tiles.dart';
import 'package:hidden_world/features/plays/domain/swap_puzzle.dart';

void main() {
  group('differences', () {
    final areas = [
      for (var i = 0; i < 10; i++)
        Rect.fromLTWH(0.1 + 0.45 * (i % 2), 0.05 + 0.19 * (i ~/ 2), 0.2, 0.08),
    ];
    DifferencesGame deal([int seed = 1]) =>
        DifferencesGame.deal(areas, math.Random(seed));

    test('one in each area, changed in either picture', () {
      final game = deal();
      expect({for (final d in game.differences) d.area}, areas.toSet());
      expect({for (final d in game.differences) d.onTop}, {true, false});
      expect([
        for (final d in deal(2).differences) d.onTop,
      ], isNot([for (final d in deal(5).differences) d.onTop]));
    });

    test('found by taps; five wrong ones end it', () {
      var game = deal();
      for (final (i, d) in [...game.differences].indexed) {
        final result = game.tap(d.area.center);
        expect(result.hit, i);
        // Again on the same: no mistake.
        game = result.next;
        if (!game.isDone) expect(game.tap(d.area.center).next.misses, 0);
      }
      expect(game.isDone, isTrue);
      expect(game.unfound, isNull);
      expect(game.stars, 3);

      game = deal();
      for (var i = 0; i < 5; i++) {
        game = game.tap(const Offset(0.02, 0.5)).next;
      }
      expect(game.isLost, isTrue);
      expect(game.lapse(), same(game));
    });

    test('too long without a find costs a life', () {
      final game = deal().lapse();
      expect(game.livesLeft, DifferencesGame.lives - 1);
      expect(game.found, isEmpty);
      expect(game.stars, 2);
    });
  });

  group('swap puzzle', () {
    test('no piece starts at home, and it can be solved within par', () {
      for (var seed = 0; seed < 50; seed++) {
        var puzzle = SwapPuzzle.deal(math.Random(seed));
        expect(puzzle.homeCount, 0);
        // Nor does any lie joined to another.
        for (var place = 0; place < puzzle.pieces.length; place++) {
          expect(puzzle.groupOf(place), {place});
        }
        // The largest groups first would be fewer moves; this is the
        // plain way, from the first place to the last.
        while (!puzzle.isDone) {
          final before = puzzle.homeCount;
          for (var place = 0; place < puzzle.pieces.length; place++) {
            puzzle = puzzle.swap(puzzle.pieces.indexOf(place), place);
          }
          expect(puzzle.homeCount, greaterThan(before));
        }
        expect(puzzle.moves, lessThanOrEqualTo(puzzle.par));
        expect(puzzle.stars, 3);
        expect({...puzzle.pieces}, hasLength(20));
      }
    });

    test('neighbours stick together and move as one', () {
      var puzzle = SwapPuzzle.deal(math.Random(1));
      // Pieces 0 and 1 side by side, but one row down.
      while (puzzle.pieces[4] != 0) {
        puzzle = puzzle.swap(puzzle.pieces.indexOf(0), 4);
      }
      // Its neighbour may have to move out of a group first.
      puzzle = puzzle.swap(puzzle.pieces.indexOf(1), 5);
      if (puzzle.pieces[4] == 0 && puzzle.pieces[5] == 1) {
        expect(puzzle.groupOf(4), containsAll([4, 5]));
        final moved = puzzle.swap(4, 0);
        expect(moved.pieces.take(2), [0, 1]);
        expect({...moved.pieces}, hasLength(20));
      } else {
        fail('the seed no longer sets this up');
      }
    });

    test('a piece at home stays; a hint brings one home for no move', () {
      final puzzle = SwapPuzzle.deal(math.Random(3)).hint();
      expect(puzzle.homeCount, greaterThanOrEqualTo(1));
      expect(puzzle.moves, 0);
      expect(puzzle.isHome(0), isTrue);
      expect(puzzle.swap(0, 5), same(puzzle));
    });
  });

  group('relic tiles', () {
    final kinds = [for (var i = 0; i < 32; i++) 'kind $i'];
    RelicTiles deal(int seed) =>
        RelicTiles.hard(kinds, seed, math.Random(seed));

    test('the boards: tiles apart, on the table, each upper one lies on '
        'others', () {
      for (final places in RelicTiles.boards) {
        expect(places.length, inInclusiveRange(100, 145));
        expect(places.length.isEven, isTrue);
        expect(places.map((p) => p.layer).reduce(math.max), greaterThan(3));
        for (final (i, a) in places.indexed) {
          expect(a.x, inInclusiveRange(0, 2 * RelicTiles.columns - 2));
          expect(a.y, inInclusiveRange(0, 2 * RelicTiles.rows - 2));
          bool over(TilePlace b) =>
              (a.x - b.x).abs() < 2 && (a.y - b.y).abs() < 2;
          for (final b in places.skip(i + 1)) {
            expect(a.layer == b.layer && over(b), isFalse);
          }
          if (a.layer > 0) {
            expect(
              places.any((b) => b.layer == a.layer - 1 && over(b)),
              isTrue,
            );
          }
        }
      }
    });

    test('the small boards: a third of the tiles, each seen in pairs', () {
      for (final (i, places) in RelicTiles.miniBoards.indexed) {
        expect(places.length, inInclusiveRange(34, 60), reason: 'board $i');
        expect(places.length.isEven, isTrue);
        expect(places.map((p) => p.layer).reduce(math.max), greaterThan(0));
        final game = RelicTiles.mini(kinds, i, math.Random(i));
        for (final kind in game.kinds.toSet()) {
          expect(game.kinds.where((k) => k == kind).length.isEven, isTrue);
        }
      }
    });

    test('two of a kind hardly ever touch, mixed or not', () {
      var touching = 0;
      for (var seed = 0; seed < 40; seed++) {
        final game = deal(seed);
        for (final on in [game, game.shuffle(math.Random(seed))]) {
          final now = RelicTiles.crowded(on.places, on.kinds, reach: 3);
          expect(now, lessThan(15));
          touching += now;
        }
      }
      expect(touching / 80, lessThan(6));
    });

    test('no two boards are the same', () {
      expect(RelicTiles.boards.toSet(), hasLength(8));
      for (final (i, a) in RelicTiles.boards.indexed) {
        for (final b in RelicTiles.boards.skip(i + 1)) {
          expect(a.toSet().intersection(b.toSet()).length, lessThan(100));
        }
      }
    });

    // Takes what a player in a hurry would: a match for the tray, else a
    // pair in sight, else whatever comes.
    int hurried(RelicTiles game, math.Random random) {
      final free = [
        for (var i = 0; i < game.places.length; i++)
          if (game.isFree(i)) i,
      ]..shuffle(random);
      for (final tile in free) {
        if (game.partnerOf(tile) != null) return tile;
      }
      final seen = <String>{};
      for (final tile in free) {
        if (!seen.add(game.kinds[tile])) return tile;
      }
      return free.first;
    }

    test('every kind comes in pairs', () {
      for (var seed = 0; seed < 40; seed++) {
        final game = deal(seed);
        for (final kind in kinds) {
          final count = game.kinds.where((k) => k == kind).length;
          expect(count, greaterThan(0));
          expect(count.isEven, isTrue);
        }
      }
    });

    test('drawn from below, and before the neighbours right and under', () {
      for (var seed = 0; seed < 20; seed++) {
        final game = deal(seed);
        final order = game.fromBelow;
        expect(order.toSet(), hasLength(game.places.length));
        for (final (i, tile) in order.indexed) {
          final p = game.places[tile];
          for (final later in order.skip(i + 1)) {
            final q = game.places[later];
            expect(q.layer, greaterThanOrEqualTo(p.layer));
            if (q.layer != p.layer) continue;
            final leftOf = p.x - q.x == 2 && (p.y - q.y).abs() < 2;
            final above = p.y - q.y == 2 && (p.x - q.x).abs() < 2;
            expect(leftOf || above, isFalse);
          }
        }
      }
    });

    test('a tile goes to the tray and leaves with its like', () {
      var game = deal(1);
      for (var i = 0; i < game.places.length; i++) {
        expect(game.isFree(i), game.blockers(i).isEmpty);
      }
      final blocked = [
        for (var i = 0; i < game.places.length; i++)
          if (!game.isFree(i)) i,
      ].first;
      expect(game.take(blocked), same(game));
      final random = math.Random(1);
      while (!game.isOver) {
        final tile = hurried(game, random);
        final partner = game.partnerOf(tile);
        final next = game.take(tile);
        expect(next.isFree(tile), isFalse);
        if (partner == null) {
          expect(next.tray, [...game.tray, tile]);
        } else {
          expect(next.tray, isNot(contains(partner)));
          expect(next.gone, containsAll([tile, partner]));
        }
        game = next;
      }
      expect(game.isDone || game.tray.length == RelicTiles.slots, isTrue);
    });

    test('four different ones in the tray and it is lost', () {
      var game = deal(3);
      while (!game.isOver) {
        final tile = [
          for (var i = 0; i < game.places.length; i++)
            if (game.isFree(i) && game.partnerOf(i) == null) i,
        ].first;
        game = game.take(tile);
      }
      expect(game.isLost, isTrue);
      expect(game.canUndo, isFalse);
      expect(game.hint, isNull);
    });

    test('four helps, for whatever the player likes', () {
      final start = deal(4);
      expect(start.undo(), same(start));
      final random = math.Random(4);
      var game = start;
      for (var i = 1; i <= RelicTiles.helps; i++) {
        final before = game;
        game = game.take(hurried(game, random)).undo();
        expect(game.tray, before.tray);
        expect(game.gone, before.gone);
        expect(game.helpsLeft, RelicTiles.helps - i);
      }
      expect(game.stars, 1);
      final after = game.take(hurried(game, random));
      expect(after.undo(), same(after));
      expect(after.shuffle(random), same(after));
      expect(after.useHint(), same(after));

      game = start;
      expect(game.stars, 3);
      for (var i = 0; i < RelicTiles.helps; i++) {
        game = game.shuffle(random);
      }
      expect(game.helpsLeft, 0);
      expect(game.shuffle(random), same(game));

      final mixed = start.useHint().shuffle(random);
      expect(mixed.helpsLeft, 2);
      expect(mixed.stars, 2);
    });

    test('goes on after a full tray, all tiles back and mixed', () {
      final random = math.Random(8);
      var game = deal(6);
      expect(game.revive(random), same(game));
      while (!game.isLost) {
        final seen = {for (final i in game.tray) game.kinds[i]};
        game = game.take(
          [
            for (var i = 0; i < game.places.length; i++)
              if (game.isFree(i)) i,
          ].firstWhere((i) => !seen.contains(game.kinds[i])),
        );
      }
      final on = game.revive(random);
      expect(on.isOver, isFalse);
      expect(on.tray, isEmpty);
      expect(on.gone, game.gone);
      expect(on.helpsLeft, game.helpsLeft);
      expect(on.stars, 1);
      expect(on.canUndo, isFalse);
      expect([...on.kinds]..sort(), [...game.kinds]..sort());
    });

    test('a help got on the way is one more', () {
      var game = deal(3);
      while (game.helpsLeft > 0) {
        game = game.useHint();
      }
      expect(game.hint, isNull);
      final more = game.oneMoreHelp();
      expect(more.helpsLeft, 1);
      expect(more.useHint().left, game.left - 2);
      expect(more.useHint().stars, 1);
    });

    test('hints take a pair away, first for the tray', () {
      var game = deal(5);
      final first = [
        for (var i = 0; i < game.places.length; i++)
          if (game.isFree(i)) i,
      ].first;
      game = game.take(first);
      final (a, b) = game.hint!;
      expect([a, b], contains(first));
      for (var i = 0; i < RelicTiles.helps; i++) {
        final left = game.left;
        game = game.useHint();
        expect(game.left, left - 2);
      }
      expect(game.hint, isNull);
    });

    test('mixing keeps what is there', () {
      for (var seed = 0; seed < 30; seed++) {
        final random = math.Random(seed);
        var game = deal(seed);
        for (var i = 0; i < 9 + seed % 20; i++) {
          final next = game.take(hurried(game, random));
          if (next.isOver) break;
          game = next;
        }
        List<String> rest(RelicTiles game) => [
          for (final (i, kind) in game.kinds.indexed)
            if (game.onBoard(i)) kind,
        ]..sort();
        final mixed = game.shuffle(random);
        expect(rest(mixed), rest(game));
        expect(mixed.tray, game.tray);
        for (final tile in game.tray) {
          expect(mixed.kinds[tile], game.kinds[tile]);
        }
      }
    });

    test('hurrying seldom clears it', () {
      var hurriedWins = 0;
      for (var seed = 0; seed < 80; seed++) {
        final random = math.Random(seed);
        var game = deal(seed);
        while (!game.isOver) {
          game = game.take(hurried(game, random));
        }
        if (game.isDone) hurriedWins++;
      }
      expect(hurriedWins, lessThan(8));
    });
  });
}
