import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/game_mode.dart';
import 'package:hidden_world/features/gameplay/domain/game_session.dart';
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
      mode: GameMode.timed,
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
}
