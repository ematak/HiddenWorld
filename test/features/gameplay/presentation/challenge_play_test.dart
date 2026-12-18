import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/hint_nudge.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';

import '../../../helpers/fake_monetization.dart';
import '../../../helpers/gameplay_harness.dart';
import '../../../helpers/level_fixtures.dart';

void main() {
  late ManualClock clock;

  setUp(() => clock = ManualClock());

  /// A catalog where the test level is the fifth of the game: a Zorlu one.
  LevelCatalog asFifth() => LevelCatalog(
    worlds: [
      WorldEntry(
        id: testWorldId,
        title: 'Test World',
        levels: [
          for (var i = 1; i < 5; i++)
            LevelEntry(id: 'lvl_$i', title: 'L$i', asset: '$i.json'),
          const LevelEntry(id: testLevelId, title: 'Test', asset: 't.json'),
        ],
      ),
    ],
  );

  /// Lets [seconds] of play go by, a second at a time.
  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      clock.advance(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
    await pumpFrames(tester);
  }

  group('a Zorlu level on the clock', () {
    testWidgets('says how long there is before the clock starts', (
      tester,
    ) async {
      await pumpGameplay(
        tester,
        level: testLevel().copyWith(timeLimitSeconds: 30),
        clock: clock.call,
        catalog: asFifth(),
      );

      expect(find.text('Zorlu Bölüm'), findsOneWidget);
      expect(find.textContaining('Süren 0:30.'), findsOneWidget);
      await wait(tester, 40);
      expect(find.text('Süre Doldu'), findsNothing);

      await tester.tap(find.text('Başla'));
      await pumpFrames(tester);
      expect(find.text('Zorlu Bölüm'), findsNothing);
      await wait(tester, 31);
      expect(find.text('Süre Doldu'), findsOneWidget);
    });

    testWidgets('an ad buys 60 more seconds, once', (tester) async {
      final ads = FakeAdService();
      await pumpGameplay(
        tester,
        level: testLevel().copyWith(timeLimitSeconds: 30),
        clock: clock.call,
        catalog: asFifth(),
        ads: ads,
      );
      await tester.tap(find.text('Başla'));
      await pumpFrames(tester);
      await wait(tester, 31);

      await tester.tap(find.text('Reklam İzle: +60 sn'));
      await pumpFrames(tester);
      expect(ads.rewardedShown, 1);
      expect(find.text('Süre Doldu'), findsNothing);

      await wait(tester, 59);
      expect(find.text('Süre Doldu'), findsNothing);
      await wait(tester, 2);
      expect(find.text('Süre Doldu'), findsOneWidget);
      expect(find.text('Reklam İzle: +60 sn'), findsNothing);
      expect(find.text('Tekrar Dene'), findsOneWidget);
    });

    testWidgets('no ad, no more time', (tester) async {
      await pumpGameplay(
        tester,
        level: testLevel().copyWith(timeLimitSeconds: 30),
        clock: clock.call,
        catalog: asFifth(),
        ads: FakeAdService(rewards: false),
      );
      await tester.tap(find.text('Başla'));
      await pumpFrames(tester);
      await wait(tester, 31);

      await tester.tap(find.text('Reklam İzle: +60 sn'));
      await pumpFrames(tester);
      expect(find.text('Süre Doldu'), findsOneWidget);
    });
  });

  group('the hint offer', () {
    testWidgets('comes after a while without a find, and a find takes it '
        'down', (tester) async {
      await pumpGameplay(tester, level: testLevel(), clock: clock.call);
      await wait(tester, 9);
      expect(find.text(HintNudgeBubble.text), findsNothing);
      await wait(tester, 1);
      expect(find.text(HintNudgeBubble.text), findsOneWidget);

      await tapScene(tester, onCup.x, onCup.y);
      expect(find.text(HintNudgeBubble.text), findsNothing);
    });

    testWidgets('a tap on it asks for a hint', (tester) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        freeHints: 1,
      );
      await wait(tester, 10);

      await tester.tap(find.text(HintNudgeBubble.text));
      await pumpFrames(tester);
      expect(repository.hints, 0);
      expect(find.text(HintNudgeBubble.text), findsNothing);
    });
  });
}
