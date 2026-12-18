import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/features/mini_games/domain/mini_games.dart';
import 'package:hidden_world/features/mini_games/presentation/mini_game_ui.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_monetization.dart';
import '../../helpers/gameplay_harness.dart';

void main() {
  test('the first play of a round is free, the 2nd and 3rd need an ad', () {
    expect(MiniGame.memory.needsAdFor(1), isFalse);
    expect(MiniGame.memory.needsAdFor(2), isTrue);
    expect(MiniGame.memory.needsAdFor(3), isTrue);
    expect(MiniGame.memory.needsAdFor(4), isFalse, reason: 'a play for fun');
    expect(MiniGame.dailyPuzzle.needsAdFor(1), isFalse);
    expect(MiniGame.dailyPuzzle.needsAdFor(2), isFalse);
  });

  group('opening a play', () {
    late FakeAdService ads;
    late List<bool> results;

    setUp(() {
      ads = FakeAdService();
      results = [];
    });

    /// A button that asks to open the [play]th play of the memory game.
    Future<void> pumpAsker(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adServiceProvider.overrideWithValue(ads),
            clockProvider.overrideWithValue(ManualClock().call),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => Column(
                  children: [
                    for (final play in [1, 2, 3, 4])
                      TextButton(
                        onPressed: () async => results.add(
                          await unlockPlay(context, ref, MiniGame.memory, play),
                        ),
                        child: Text('play $play'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    Future<void> ask(WidgetTester tester, int play) async {
      await tester.tap(find.text('play $play'));
      await pumpFrames(tester);
    }

    testWidgets('the first and a play for fun start at once', (tester) async {
      await pumpAsker(tester);
      await ask(tester, 1);
      await ask(tester, 4);
      expect(results, [true, true]);
      expect(ads.rewardedShown, 0);
    });

    testWidgets('the second asks for an ad, and turning it down stays', (
      tester,
    ) async {
      await pumpAsker(tester);
      await ask(tester, 2);
      expect(find.text('2. Bölüm'), findsOneWidget);

      await tester.tap(find.text('Vazgeç'));
      await pumpFrames(tester);
      expect(results, [false]);
      expect(ads.rewardedShown, 0);
    });

    testWidgets('a watched ad opens it, and only once per play', (
      tester,
    ) async {
      await pumpAsker(tester);
      await ask(tester, 2);
      await tester.tap(find.text('Reklam İzle ve Oyna'));
      await pumpFrames(tester);
      expect(results, [true]);
      expect(ads.rewardedShown, 1);

      // Coming back to the same play: no second ad.
      await ask(tester, 2);
      expect(results, [true, true]);
      expect(ads.rewardedShown, 1);

      // The third is another one.
      await ask(tester, 3);
      expect(find.text('3. Bölüm'), findsOneWidget);
    });

    testWidgets('no ad, no play', (tester) async {
      ads.rewards = false;
      await pumpAsker(tester);
      await ask(tester, 2);
      await tester.tap(find.text('Reklam İzle ve Oyna'));
      await pumpFrames(tester);
      expect(results, isEmpty);
      expect(find.text('2. Bölüm'), findsOneWidget);
    });
  });
}
