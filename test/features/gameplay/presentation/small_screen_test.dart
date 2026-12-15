import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/level_complete_overlay.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/out_of_lives_overlay.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/play_state_overlays.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_monetization.dart';

/// The game's windows on small phones: they fit, with room to spare,
/// instead of filling the screen or overflowing it.
void main() {
  const screens = {
    'small phone': Size(320, 568),
    'common phone': Size(360, 640),
    'large text': Size(360, 640),
  };

  Future<void> pumpOn(
    WidgetTester tester,
    Size size,
    Widget window, {
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [adServiceProvider.overrideWithValue(FakeAdService())],
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: Scaffold(body: window),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  /// The drawn panel of the window on screen.
  Rect panelRect(WidgetTester tester) =>
      tester.getRect(find.byType(FittedBox).first);

  final windows = <String, Widget Function()>{
    'out of lives': () => OutOfLivesOverlay(
      onRetry: () {},
      onExit: () {},
      onExtraLife: () async => true,
    ),
    'pause': () => PauseOverlay(onResume: () {}, onExit: () {}),
    'level complete': () => LevelCompleteOverlay(
      misses: 1,
      elapsed: const Duration(minutes: 1, seconds: 10),
      score: 7200,
      bestCombo: 16,
      reward: Future.value(
        const LevelReward(
          stars: 3,
          gold: 50,
          isFirstClear: true,
          isNewBest: true,
          score: 7200,
        ),
      ),
      onExit: () {},
      onNext: () {},
      onDoubleGold: (_) async => true,
    ),
  };

  for (final MapEntry(key: screen, value: size) in screens.entries) {
    for (final MapEntry(key: name, value: build) in windows.entries) {
      testWidgets('$name fits a $screen', (tester) async {
        await pumpOn(
          tester,
          size,
          build(),
          textScale: screen == 'large text' ? 1.3 : 1,
        );

        expect(tester.takeException(), isNull);
        final panel = panelRect(tester);
        // Some of the screen is always left around the window.
        expect(panel.width, lessThanOrEqualTo(size.width * 0.92 + 0.5));
        expect(panel.height, lessThanOrEqualTo(size.height * 0.86 + 0.5));
      });
    }
  }
}
