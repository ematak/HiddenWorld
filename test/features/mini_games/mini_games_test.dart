import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/mini_games/domain/daily_program.dart';
import 'package:hidden_world/features/mini_games/domain/memory_game.dart';
import 'package:hidden_world/features/mini_games/domain/mini_games.dart';
import 'package:hidden_world/features/mini_games/domain/word_game.dart';

import '../../helpers/fake_progress_repository.dart';

void main() {
  final today = DateTime(2026, 12, 15, 10);
  DateTime daysAgo(int days) =>
      DateTime(today.year, today.month, today.day - days, 9);

  group('streak', () {
    test('counts the days in a row the daily puzzle was done', () async {
      final wallet = FakeProgressRepository();
      for (final days in [0, 1, 2, 4]) {
        await wallet.claimGift(
          MiniGame.dailyPuzzle.gift(daysAgo(days), 1),
          at: daysAgo(days),
        );
      }
      expect(await MiniGamesStatus.streakAt(wallet, today), 3);
    });

    test('a streak that ended yesterday still counts today', () async {
      final wallet = FakeProgressRepository();
      for (final days in [1, 2]) {
        await wallet.claimGift(
          MiniGame.dailyPuzzle.gift(daysAgo(days), 1),
          at: daysAgo(days),
        );
      }
      expect(await MiniGamesStatus.streakAt(wallet, today), 2);
    });

    test('a missed day starts it again', () async {
      final wallet = FakeProgressRepository();
      await wallet.claimGift(
        MiniGame.dailyPuzzle.gift(daysAgo(2), 1),
        at: daysAgo(2),
      );
      expect(await MiniGamesStatus.streakAt(wallet, today), 0);
    });

    test('the rewards come round every week', () {
      expect(Streak.prizeFor(1).gold, 25);
      expect(Streak.prizeFor(7).hints, 3);
      expect(Streak.prizeFor(8).gold, Streak.prizeFor(1).gold);
    });
  });

  group('daily limit', () {
    test('pays a game only so many times a day', () async {
      final wallet = FakeProgressRepository();
      for (var i = 0; i < MiniGame.memory.paidPlaysPerDay; i++) {
        expect(
          await payPlay(wallet, MiniGame.memory, today, gold: 50),
          isNotNull,
        );
      }
      expect(await payPlay(wallet, MiniGame.memory, today, gold: 50), isNull);
      expect(wallet.gold, 150);
      // Tomorrow it pays again.
      expect(
        await payPlay(wallet, MiniGame.memory, daysAgo(-1), gold: 50),
        isNotNull,
      );
    });

    test('the status tells what is left today', () async {
      final wallet = FakeProgressRepository();
      final game = DailyProgram.of(dayNumber(today)).games.first;
      await payPlay(wallet, game, today, gold: 30);
      await payPlay(wallet, MiniGame.dailyPuzzle, today, gold: 150);
      final status = await MiniGamesStatus.load(wallet, today);
      expect(status.paidLeft(game), 2);
      expect(status.dailyDone, isTrue);
      expect(status.streak, 1);
      expect(status.anythingLeft, isTrue);
    });
  });

  group('memory cards', () {
    test('a matching pair stays up, others turn back', () {
      var game = MemoryGame.deal(['a', 'b'], math.Random(1));
      final a = [
        for (var i = 0; i < 4; i++)
          if (game.cards[i] == 'a') i,
      ];
      final b = [
        for (var i = 0; i < 4; i++)
          if (game.cards[i] == 'b') i,
      ];
      game = game.turn(a[0]).turn(b[0]);
      expect(game.mustHide, isTrue);
      expect(game.turn(b[1]), same(game));
      game = game.hide().turn(a[0]).turn(a[1]);
      expect(game.matched, {a[0], a[1]});
      game = game.turn(b[0]).turn(b[1]);
      expect(game.isDone, isTrue);
      expect(game.moves, 3);
      expect(game.stars, 3);
    });

    test('stars and gold drop with more moves', () {
      expect(MemoryGame.prizeFor(3).gold, 150);
      expect(MemoryGame.prizeFor(1).gold, 75);
    });
  });

  group('word game', () {
    test('puts letters in order and knows a right answer', () {
      var puzzle = WordPuzzle.of('Çalar saat', math.Random(3));
      expect(puzzle.answer, 'ÇALAR SAAT');
      expect(puzzle.wordLengths, [5, 4]);
      for (final letter in puzzle.letters) {
        final tile = [
          for (var t = 0; t < puzzle.tiles.length; t++)
            if (puzzle.tiles[t] == letter && !puzzle.isUsed(t)) t,
        ].first;
        puzzle = puzzle.place(tile);
      }
      expect(puzzle.isRight, isTrue);
    });

    test('a wrong answer is cleared, but hinted letters stay', () {
      var puzzle = WordPuzzle.of('ip', math.Random(2));
      expect(puzzle.answer, 'İP');
      puzzle = puzzle.reveal()!;
      expect(puzzle.letterAt(0), 'İ');
      expect(puzzle.clearWrong().letterAt(0), 'İ');
      puzzle = puzzle.reveal()!;
      expect(puzzle.isRight, isTrue);
      expect(puzzle.reveal(), isNull);
    });

    test('hints fix wrongly placed letters', () {
      var puzzle = WordPuzzle.of('kedi', math.Random(5));
      for (var t = 0; t < puzzle.tiles.length; t++) {
        puzzle = puzzle.place(t);
      }
      for (var next = puzzle.reveal(); next != null; next = next.reveal()) {
        puzzle = next;
      }
      expect(puzzle.isRight, isTrue);
    });

    test('turkish capitals', () {
      expect(turkishUpper('ılık incir'), 'ILIK İNCİR');
    });

    test('long names are left out', () {
      expect(WordPuzzle.fits('Çalar saat'), isTrue);
      expect(WordPuzzle.fits('Yıldız kurabiye kalıbı'), isFalse);
      expect(WordPuzzle.fits('Kahve değirmenicikleri'), isFalse);
    });
  });
}
