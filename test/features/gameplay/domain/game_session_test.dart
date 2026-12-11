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

  (GameSession, TapOutcome) tap(GameSession s, ScenePoint p) =>
      s.tap(p, tolerance: 1);

  test('a new session has nothing found', () {
    final session = GameSession.start(testLevel());
    expect(session.foundCount, 0);
    expect(session.misses, 0);
    expect(session.isComplete, isFalse);
  });

  test('tapping an object finds it', () {
    final (session, outcome) = tap(GameSession.start(testLevel()), onCup);

    expect(outcome, isA<ObjectFound>());
    expect((outcome as ObjectFound).object.id, 'cup');
    expect(outcome.completesLevel, isFalse);
    expect(session.foundIds, {'cup'});
  });

  test('tapping a found object again is neither a find nor a miss', () {
    final (found, _) = tap(GameSession.start(testLevel()), onCup);
    final (again, outcome) = tap(found, onCup);

    expect(outcome, isA<AlreadyFound>());
    expect(again.foundCount, 1);
    expect(again.misses, 0);
  });

  test('tapping empty space counts a miss', () {
    final (session, outcome) = tap(GameSession.start(testLevel()), onNothing);

    expect(outcome, isA<Miss>());
    expect(session.misses, 1);
    expect(session.foundCount, 0);
  });

  test('finding every object completes the level', () {
    final (s1, _) = tap(GameSession.start(testLevel()), onCup);
    final (s2, outcome) = tap(s1, onKey);

    expect((outcome as ObjectFound).completesLevel, isTrue);
    expect(s2.isComplete, isTrue);
  });

  test('taps after completion are ignored', () {
    final (s1, _) = tap(GameSession.start(testLevel()), onCup);
    final (s2, _) = tap(s1, onKey);
    final (s3, outcome) = tap(s2, onNothing);

    expect(outcome, isA<SessionOver>());
    expect(s3.misses, 0);
  });

  test('sessions are immutable', () {
    final start = GameSession.start(testLevel());
    tap(start, onCup);
    expect(start.foundCount, 0);
    expect(
      () => tap(start, onCup).$1.foundIds.add('x'),
      throwsUnsupportedError,
    );
  });
}
