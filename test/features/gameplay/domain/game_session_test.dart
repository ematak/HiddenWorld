import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/game_session.dart';
import 'package:hidden_world/features/gameplay/domain/mode_rules.dart';
import 'package:hidden_world/features/gameplay/domain/scene_hit_tester.dart';

import '../../../helpers/level_fixtures.dart';

void main() {
  // Test level (100 x 50 px): cup covers x 40..60, y 20..30;
  // key covers x 20..30, y 20..25.
  const onCup = (x: 50.0, y: 25.0);
  const onKey = (x: 25.0, y: 22.0);
  const onNothing = (x: 90.0, y: 5.0);

  final t0 = DateTime(2026, 1, 1, 12);
  GameSession start() => GameSession.start(testLevel(), startedAt: t0);

  // Every tap happens 10 seconds after the previous one.
  (GameSession, TapOutcome) tap(GameSession s, ScenePoint p) => s.tap(
    p,
    tolerance: 1,
    at: t0.add(Duration(seconds: 10 * (s.foundCount + s.misses + 1))),
  );

  test('a new session has nothing found', () {
    final session = start();
    expect(session.foundCount, 0);
    expect(session.misses, 0);
    expect(session.isComplete, isFalse);
  });

  test('tapping an object finds it', () {
    final (session, outcome) = tap(start(), onCup);

    expect(outcome, isA<ObjectFound>());
    expect((outcome as ObjectFound).object.id, 'cup');
    expect(outcome.completesLevel, isFalse);
    expect(session.foundIds, {'cup'});
  });

  test('tapping a found object again is neither a find nor a miss', () {
    final (found, _) = tap(start(), onCup);
    final (again, outcome) = tap(found, onCup);

    expect(outcome, isA<AlreadyFound>());
    expect(again.foundCount, 1);
    expect(again.misses, 0);
  });

  test('tapping empty space counts a miss', () {
    final (session, outcome) = tap(start(), onNothing);

    expect(outcome, isA<Miss>());
    expect(session.misses, 1);
    expect(session.foundCount, 0);
  });

  group('lives', () {
    GameSession withLives() =>
        GameSession.start(testLevel(), startedAt: t0, lives: 3);

    test('each miss costs a life; the last one ends the play', () {
      var session = withLives();
      expect(session.livesLeft, 3);
      for (var i = 0; i < 2; i++) {
        (session, _) = tap(session, onNothing);
      }
      expect(session.livesLeft, 1);
      expect(session.isOver, isFalse);

      (session, _) = tap(session, onNothing);

      expect(session.livesLeft, 0);
      expect(session.isOutOfLives, isTrue);
      expect(session.isOver, isTrue);
      expect(session.isComplete, isFalse);
      expect(session.hintTarget, isNull);
      // Nothing counts any more.
      final (after, outcome) = tap(session, onCup);
      expect(outcome, isA<SessionOver>());
      expect(after.foundCount, 0);
    });

    test('an extra life lets the play go on', () {
      var session = withLives();
      for (var i = 0; i < 3; i++) {
        (session, _) = tap(session, onNothing);
      }
      final outAt = t0.add(const Duration(seconds: 30));
      final revived = session.withExtraLife(
        outAt.add(const Duration(minutes: 5)),
      );

      expect(revived.isOver, isFalse);
      expect(revived.livesLeft, 1);
      // The time spent out of lives is not play time.
      expect(
        revived.activeTimeAt(outAt.add(const Duration(minutes: 5))),
        const Duration(seconds: 30),
      );
      final (found, outcome) = tap(revived, onCup);
      expect(outcome, isA<ObjectFound>());
      expect(found.foundCount, 1);
    });

    test('a play without lives never runs out', () {
      var session = start();
      for (var i = 0; i < 10; i++) {
        (session, _) = tap(session, onNothing);
      }
      expect(session.livesLeft, isNull);
      expect(session.isOver, isFalse);
    });
  });

  test('finding every object completes the level', () {
    final (s1, _) = tap(start(), onCup);
    final (s2, outcome) = tap(s1, onKey);

    expect((outcome as ObjectFound).completesLevel, isTrue);
    expect(s2.isComplete, isTrue);
  });

  test('elapsed time runs from start to the last find', () {
    final (s1, _) = tap(start(), onNothing); // t0 + 10 s
    final (s2, _) = tap(s1, onCup); // t0 + 20 s
    expect(s2.elapsed, isNull);

    final (s3, _) = tap(s2, onKey); // t0 + 30 s
    expect(s3.completedAt, t0.add(const Duration(seconds: 30)));
    expect(s3.elapsed, const Duration(seconds: 30));
  });

  test('taps after completion are ignored', () {
    final (s1, _) = tap(start(), onCup);
    final (s2, _) = tap(s1, onKey);
    final (s3, outcome) = tap(s2, onNothing);

    expect(outcome, isA<SessionOver>());
    expect(s3.misses, 0);
  });

  test('sessions are immutable', () {
    final initial = start();
    tap(initial, onCup);
    expect(initial.foundCount, 0);
    expect(
      () => tap(initial, onCup).$1.foundIds.add('x'),
      throwsUnsupportedError,
    );
  });

  group('timed mode', () {
    GameSession timed() => GameSession.start(
      testLevel(),
      startedAt: t0,
      timeLimit: const Duration(seconds: 30),
      missPenalty: const Duration(seconds: 5),
    );
    DateTime after(int seconds) => t0.add(Duration(seconds: seconds));

    test('the clock runs down from the limit', () {
      expect(timed().timeLeftAt(after(12)), const Duration(seconds: 18));
      expect(timed().timeLeftAt(after(99)), Duration.zero);
      expect(start().timeLeftAt(after(12)), isNull);
    });

    test('each miss takes the penalty off the clock', () {
      final (session, _) = timed().tap(onNothing, tolerance: 1, at: after(1));
      expect(session.timeLeftAt(after(1)), const Duration(seconds: 24));
    });

    test('the level ends when time is up', () {
      final session = timed();
      expect(identical(session.expireIfDue(after(29)), session), isTrue);

      final over = session.expireIfDue(after(30));
      expect(over.isTimeUp, isTrue);
      expect(over.isOver, isTrue);
      expect(over.isComplete, isFalse);
      expect(over.completedAt, isNull);
    });

    test('a tap after the deadline is ignored and ends the level', () {
      final (session, outcome) = timed().tap(
        onCup,
        tolerance: 1,
        at: after(31),
      );
      expect(outcome, isA<SessionOver>());
      expect(session.isTimeUp, isTrue);
      expect(session.foundCount, 0);
    });

    test('a miss can use up the last seconds', () {
      final (session, outcome) = timed().tap(
        onNothing,
        tolerance: 1,
        at: after(27),
      );
      expect(outcome, isA<Miss>());
      expect(session.isTimeUp, isTrue);
    });

    test('finding everything in time completes the level', () {
      final (one, _) = timed().tap(onCup, tolerance: 1, at: after(5));
      final (done, _) = one.tap(onKey, tolerance: 1, at: after(20));
      expect(done.isComplete, isTrue);
      expect(done.timeLeftAt(after(25)), const Duration(seconds: 10));
      expect(done.expireIfDue(after(99)).isTimeUp, isFalse);
    });
  });

  group('pause', () {
    DateTime after(int seconds) => t0.add(Duration(seconds: seconds));

    test('paused time is not play time', () {
      final session = start()
          .pause(after(10))
          .resume(after(70))
          .pause(after(75))
          .resume(after(100));
      expect(session.activeTimeAt(after(110)), const Duration(seconds: 25));
    });

    test('the clock stands still while paused', () {
      final paused = start().pause(after(10));
      expect(paused.isPaused, isTrue);
      expect(paused.activeTimeAt(after(500)), const Duration(seconds: 10));
    });

    test('taps are ignored while paused', () {
      final (session, outcome) = start()
          .pause(after(1))
          .tap(onCup, tolerance: 1, at: after(2));
      expect(outcome, isA<SessionOver>());
      expect(session.foundCount, 0);
    });

    test('a session can start paused', () {
      final session = GameSession.start(
        testLevel(),
        startedAt: t0,
        paused: true,
      ).resume(after(40));
      expect(session.activeTimeAt(after(45)), const Duration(seconds: 5));
    });

    test('a timed level cannot be paused after time ran out', () {
      final session = GameSession.start(
        testLevel(),
        startedAt: t0,
        timeLimit: const Duration(seconds: 10),
      ).pause(after(11));
      expect(session.isTimeUp, isTrue);
      expect(session.isPaused, isFalse);
    });
  });

  group('time to find something', () {
    DateTime after(int seconds) => t0.add(Duration(seconds: seconds));

    GameSession timed({int lives = 3}) => GameSession.start(
      testLevel(),
      startedAt: t0,
      lives: lives,
      searchLimit: const Duration(seconds: 30),
    );

    test('costs a life when it runs out, and starts again', () {
      expect(timed().expireIfDue(after(29)).livesLeft, 3);
      final lapsed = timed().expireIfDue(after(30));
      expect(lapsed.livesLeft, 2);
      expect(lapsed.lapses, 1);
      expect(lapsed.isOver, isFalse);
      expect(lapsed.searchLeftAt(after(30)), const Duration(seconds: 30));
    });

    test('starts again with a find, but not with a miss', () {
      final (found, _) = timed().tap(onCup, tolerance: 0, at: after(20));
      expect(found.searchLeftAt(after(20)), const Duration(seconds: 30));
      final (missed, _) = timed().tap(onNothing, tolerance: 0, at: after(20));
      expect(missed.searchLeftAt(after(20)), const Duration(seconds: 10));
    });

    test('stands still while paused', () {
      final resumed = timed().pause(after(10)).resume(after(100));
      expect(resumed.searchLeftAt(after(100)), const Duration(seconds: 20));
    });

    test('a tap after it ran out keeps the lost life', () {
      final (missed, _) = timed().tap(onNothing, tolerance: 0, at: after(31));
      expect(missed.livesLeft, 1);
      expect(missed.lapses, 1);
    });

    test('ends the play with the last life; a new life gets it whole', () {
      final over = timed(lives: 1).expireIfDue(after(30));
      expect(over.isOutOfLives, isTrue);
      final revived = over.withExtraLife(after(90));
      expect(revived.isOver, isFalse);
      expect(revived.searchLeftAt(after(90)), const Duration(seconds: 30));
    });
  });

  group('hints', () {
    test('point at the first object not yet found', () {
      expect(start().hintTarget?.id, 'cup');
      final (found, _) = tap(start(), onCup);
      expect(found.hintTarget?.id, 'key');
    });

    test('are not offered when paused or over', () {
      expect(start().pause(t0).hintTarget, isNull);
      final (one, _) = tap(start(), onCup);
      final (done, _) = tap(one, onKey);
      expect(done.hintTarget, isNull);
    });

    test('are counted', () {
      expect(start().withHintUsed().withHintUsed().hintsUsed, 2);
    });
  });

  group('combo', () {
    // A third object, so a combo can continue without ending the level.
    const onPen = (x: 85.0, y: 45.0);
    final level = testLevel(
      objects: [
        ...testLevel().objects,
        testObject('pen', left: 0.8, top: 0.8, size: 0.15),
      ],
    );
    GameSession fresh({Duration? timeLimit}) =>
        GameSession.start(level, startedAt: t0, timeLimit: timeLimit);
    DateTime after(int seconds) => t0.add(Duration(seconds: seconds));
    (GameSession, ObjectFound) find(GameSession s, ScenePoint p, int second) {
      final (next, outcome) = s.tap(p, tolerance: 1, at: after(second));
      return (next, outcome as ObjectFound);
    }

    test('a find on its own scores the base points', () {
      final (session, found) = find(fresh(), onCup, 10);
      expect(found.combo, 1);
      expect(found.points, 100);
      expect(session.score, 100);
    });

    test('quick finds chain into a combo that scores more', () {
      final (s1, _) = find(fresh(), onCup, 10);
      final (s2, second) = find(s1, onKey, 13);
      final (s3, third) = find(s2, onPen, 16);
      expect(second.combo, 2);
      expect(second.points, 200);
      expect(third.combo, 3);
      expect(third.points, 300);
      expect(s3.score, 600);
      expect(s3.bestCombo, 3);
    });

    test('a slow find starts over', () {
      final (s1, _) = find(fresh(), onCup, 10);
      final (_, slow) = find(s1, onKey, 15);
      expect(slow.combo, 1);
    });

    test('a miss breaks the combo, but not the best one', () {
      final (s1, _) = find(fresh(), onCup, 10);
      final (s2, _) = find(s1, onKey, 11);
      final (s3, _) = s2.tap(onNothing, tolerance: 1, at: after(12));
      final (s4, next) = find(s3, onPen, 13);
      expect(s3.combo, 0);
      expect(next.combo, 1);
      expect(s4.bestCombo, 2);
    });

    test('paused time does not break a combo', () {
      final (s1, _) = find(fresh(), onCup, 10);
      final paused = s1.pause(after(11)).resume(after(60));
      final (_, next) = find(paused, onKey, 62);
      expect(next.combo, 2);
    });

    test('the multiplier stops growing at its cap', () {
      final rules = const ComboRules(maxMultiplier: 2);
      final session = GameSession.start(
        level,
        startedAt: t0,
        comboRules: rules,
      );
      final (s1, _) = find(session, onCup, 10);
      final (s2, _) = find(s1, onKey, 11);
      final (_, third) = find(s2, onPen, 12);
      expect(third.combo, 3);
      expect(third.points, 200);
    });

    test('with a clock, a combo adds time', () {
      final timed = fresh(timeLimit: const Duration(seconds: 30));
      final (s1, first) = find(timed, onCup, 10);
      final (s2, second) = find(s1, onKey, 12);
      expect(first.timeBonus, Duration.zero);
      expect(second.timeBonus, const Duration(seconds: 2));
      expect(s2.timeLeftAt(after(12)), const Duration(seconds: 20));
    });

    test('without a clock, a combo adds no time', () {
      final (s1, _) = find(fresh(), onCup, 10);
      final (_, second) = find(s1, onKey, 12);
      expect(second.timeBonus, Duration.zero);
    });
  });
}
