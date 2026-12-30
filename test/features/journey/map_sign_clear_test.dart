import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/widgets/event_button.dart';
import 'package:hidden_world/core/widgets/game_ui.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/home/presentation/home_screen.dart';
import 'package:hidden_world/features/journey/application/journey_providers.dart';
import 'package:hidden_world/features/journey/domain/journey.dart';
import 'package:hidden_world/features/journey/presentation/map_plate.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:hidden_world/features/treasures/application/treasure_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';

/// Where to write pictures of the maps; empty writes none.
const _shots = String.fromEnvironment('SHOTS');

/// The real map with each place in turn as the next: its sign must not lie
/// under a button.
void main() {
  setUp(rootBundle.clear);
  final page = GlobalKey();

  Future<void> check(
    WidgetTester tester,
    Size size, {
    required bool still,
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: still);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late Journey journey;
    final loader = ProviderContainer();
    addTearDown(loader.dispose);
    await tester.runAsync(() async {
      await (FontLoader(
        'Nunito',
      )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
      journey = await loader.read(journeyProvider.future);
    });
    final places = journey.places.first.landmarks;
    expect(places, hasLength(11));

    final hidden = <String>[];
    for (final (i, place) in places.indexed) {
      rootBundle.clear();
      final container = ProviderContainer(
        overrides: [
          progressRepositoryProvider.overrideWithValue(
            FakeProgressRepository(
              progress: {
                for (final id in [
                  for (final before in places.take(i)) ...before.levels,
                  ...place.levels.take(2),
                ])
                  id: LevelProgress(levelId: id, bestStars: 3, completions: 1),
              },
            )..gifts.add('${LedgerReason.welcomeBonus}/welcome'),
          ),
          treasureRoadRepositoryProvider.overrideWithValue(
            FakeTreasureRoadRepository(),
          ),
          audioPlayerProvider.overrideWithValue(FakeAudioPlayer()),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository({
              SettingKeys.remindersAsked: 'true',
              SettingKeys.journeyWelcomed: 'true',
            }),
          ),
        ],
      );
      await tester.runAsync(() => container.read(treasuresProvider.future));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: ValueKey(i),
          container: container,
          child: RepaintBoundary(
            key: page,
            child: MaterialApp(
              theme: ThemeData(fontFamily: 'Nunito'),
              home: const HomeScreen(),
            ),
          ),
        ),
      );
      for (var n = 0; n < 60 && find.byType(MapPlate).evaluate().isEmpty; n++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      for (var n = 0; n < 70; n++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      if (_shots.isNotEmpty) {
        await tester.runAsync(() async {
          final image =
              await (page.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$_shots/${size.width.round()}_${i + 10}.png')
              .writeAsBytesSync(data!.buffer.asUint8List());
        });
      }
      final plate = find.byWidgetPredicate(
        (widget) => widget is MapPlate && widget.state == LandmarkState.next,
      );
      expect(tester.widget<MapPlate>(plate).title, place.title);
      final sign = tester.getRect(plate).deflate(8);
      final over = [
        for (final type in [EventButton, ArtButton])
          for (final button in find.byType(type).evaluate())
            tester.getRect(find.byWidget(button.widget)),
      ];
      expect(over.length, greaterThanOrEqualTo(5));
      if (over.any(sign.overlaps) ||
          !(Offset.zero & size).contains(sign.topLeft) ||
          !(Offset.zero & size).contains(sign.bottomRight)) {
        hidden.add('${place.title} $sign');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    }
    expect(tester.takeException(), isNull);
    expect(hidden, isEmpty);
  }

  for (final size in const [Size(393, 775), Size(360, 580), Size(820, 1100)]) {
    testWidgets(
      'the next place is in the clear on ${size.width} x ${size.height}',
      (tester) => check(tester, size, still: false),
    );
  }

  testWidgets('also on a still map', (tester) async {
    await check(tester, const Size(393, 775), still: true);
  });
}
