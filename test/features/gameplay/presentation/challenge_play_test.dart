import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/audio/domain/sound.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/hint_nudge.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';

import '../../../helpers/fake_audio_and_settings.dart';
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

  group('time to find something', () {
    Future<void> start(
      WidgetTester tester, {
      FakeAdService? ads,
      FakeAudioPlayer? audio,
    }) async {
      await pumpGameplay(
        tester,
        level: testLevel().copyWith(searchSeconds: 30),
        clock: clock.call,
        catalog: asFifth(),
        ads: ads ?? FakeAdService(),
        audio: audio,
      );
      await tester.tap(find.text('Başla'));
      await pumpFrames(tester);
    }

    Finder hearts(int left) => find.bySemanticsLabel('Can: $left / 3');

    testWidgets('a Zorlu level explains it first, and it waits', (
      tester,
    ) async {
      await pumpGameplay(
        tester,
        level: testLevel().copyWith(searchSeconds: 30),
        clock: clock.call,
        catalog: asFifth(),
      );
      expect(find.text('Zorlu Bölüm'), findsOneWidget);
      expect(find.textContaining('30 saniye boyunca'), findsOneWidget);
      await wait(tester, 40);
      expect(hearts(3), findsOneWidget);
    });

    testWidgets('a life goes when it runs out; a find starts it again', (
      tester,
    ) async {
      await start(tester);
      await wait(tester, 25);
      await tapScene(tester, onCup.x, onCup.y);
      await wait(tester, 25);
      expect(hearts(3), findsOneWidget);
      await wait(tester, 6);
      expect(hearts(2), findsOneWidget);
    });

    testWidgets('it warns once as time runs low, then ticks', (tester) async {
      final audio = FakeAudioPlayer();
      await start(tester, audio: audio);
      int heard(Sound sound) => audio.played.where((s) => s == sound).length;

      await wait(tester, 18);
      expect(heard(Sound.hurry), 0);
      await wait(tester, 4);
      expect(heard(Sound.hurry), 1);
      expect(heard(Sound.tick), 0);
      await wait(tester, 7);
      expect(heard(Sound.tick), 3);
      expect(heard(Sound.miss), 0);
      await wait(tester, 3);
      expect(heard(Sound.miss), 1);
      expect(heard(Sound.hurry), 1);
    });

    testWidgets('the last life can be won back with an ad', (tester) async {
      final ads = FakeAdService();
      await start(tester, ads: ads);
      await wait(tester, 93);
      expect(find.text('Canın Bitti!'), findsOneWidget);
      await tester.tap(find.text('Devam Et'));
      await pumpFrames(tester);
      expect(ads.rewardedShown, 1);
      await wait(tester, 20);
      expect(find.text('Canın Bitti!'), findsNothing);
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
