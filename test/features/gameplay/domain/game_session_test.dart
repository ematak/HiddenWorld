import 'package:flutter_test/flutter_test.dart';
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
}
