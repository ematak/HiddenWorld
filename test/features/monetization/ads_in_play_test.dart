import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/monetization/domain/interstitial_policy.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_monetization.dart';
import '../../helpers/gameplay_harness.dart';
import '../../helpers/level_fixtures.dart';

void main() {
  late ManualClock clock;

  setUp(() => clock = ManualClock());

  Future<void> finish(WidgetTester tester) async {
    await tapScene(tester, onCup.x, onCup.y);
    await tapScene(tester, onKey.x, onKey.y);
    expect(find.text('Harikasın!'), findsOneWidget);
  }

  /// A catalog where the test level is the [number]th of the game.
  LevelCatalog asLevel(int number) => LevelCatalog(
    worlds: [
      WorldEntry(
        id: testWorldId,
        title: 'Test World',
        levels: [
          for (var i = 1; i < number; i++)
            LevelEntry(id: 'lvl_$i', title: 'L$i', asset: '$i.json'),
          const LevelEntry(id: testLevelId, title: 'Test', asset: 't.json'),
        ],
      ),
    ],
  );

  group('double gold', () {
    testWidgets('a watched ad pays the level gold again', (tester) async {
      final ads = FakeAdService();
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        ads: ads,
      );
      await finish(tester);
      final earned = repository.recorded.single.gold;
      expect(earned, greaterThan(0));

      await tester.tap(find.textContaining('Reklam İzle: +'));
      await pumpFrames(tester);

      expect(ads.rewardedShown, 1);
      expect(repository.gold, earned * 2);
      expect(
        repository.gifts.single,
        startsWith('${LedgerReason.adReward}/double:$testLevelId@'),
      );
      expect(
        find.text('Altının ikiye katlandı: +$earned altın'),
        findsOneWidget,
      );
      expect(find.textContaining('Reklam İzle: +'), findsNothing);
    });

    testWidgets('no ad means no extra gold', (tester) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        ads: FakeAdService(rewards: false),
      );
      await finish(tester);
      final earned = repository.recorded.single.gold;

      await tester.tap(find.textContaining('Reklam İzle: +'));
      await pumpFrames(tester);

      expect(repository.gold, earned);
      expect(find.textContaining('Reklam İzle: +'), findsOneWidget);
    });
  });

  group('ads between levels', () {
    InterstitialPolicy twoPlayed() => InterstitialPolicy()
      ..recordFinished(6)
      ..recordFinished(7);

    testWidgets('the third level past the free ones shows one', (tester) async {
      final ads = FakeAdService();
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        ads: ads,
        catalog: asLevel(8),
        interstitials: twoPlayed(),
      );
      await finish(tester);
      expect(ads.interstitialsShown, 0);

      await tester.ensureVisible(find.text('Ana Menü'));
      await tester.tap(find.text('Ana Menü'));
      await pumpFrames(tester);

      expect(ads.interstitialsShown, 1);
      expect(find.text('Ana ekran'), findsOneWidget);
    });

    testWidgets('a free level shows none', (tester) async {
      final ads = FakeAdService();
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        ads: ads,
        catalog: asLevel(5),
        interstitials: twoPlayed(),
      );
      await finish(tester);
      await tester.ensureVisible(find.text('Ana Menü'));
      await tester.tap(find.text('Ana Menü'));
      await pumpFrames(tester);

      expect(ads.interstitialsShown, 0);
      expect(find.text('Ana ekran'), findsOneWidget);
    });

    testWidgets('none after "remove ads" was bought', (tester) async {
      final ads = FakeAdService();
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        ads: ads,
        catalog: asLevel(8),
        interstitials: twoPlayed(),
        settings: FakeSettingsRepository({SettingKeys.adsRemoved: 'true'}),
      );
      await finish(tester);
      await tester.ensureVisible(find.text('Ana Menü'));
      await tester.tap(find.text('Ana Menü'));
      await pumpFrames(tester);

      expect(ads.interstitialsShown, 0);
      expect(find.text('Ana ekran'), findsOneWidget);
    });
  });
}
