import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/app/app.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/economy/domain/gifts.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/gameplay/application/scene_image_provider.dart';
import 'package:hidden_world/features/gameplay/domain/game_mode.dart';
import 'package:hidden_world/features/gameplay/presentation/gameplay_screen.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/hud_controls.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_audio_and_settings.dart';
import '../helpers/fake_progress_repository.dart';
import '../helpers/level_fixtures.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  LevelRepository repository, {
  FakeProgressRepository? progress,
  FakeAudioPlayer? audio,
  FakeSettingsRepository? settings,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        levelRepositoryProvider.overrideWithValue(repository),
        progressRepositoryProvider.overrideWithValue(
          progress ?? FakeProgressRepository(),
        ),
        sceneImageProvider.overrideWith((ref, asset) => testSceneImage()),
        audioPlayerProvider.overrideWithValue(audio ?? FakeAudioPlayer()),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
      ],
      child: const HiddenWorldApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

/// Fails the first catalog load, then succeeds.
class _FlakyRepository extends FakeLevelRepository {
  bool failNext = true;

  @override
  Future<LevelCatalog> loadCatalog() async {
    if (failNext) {
      failNext = false;
      throw Exception('disk error');
    }
    return super.loadCatalog();
  }
}

/// A returning player: no gift pops up and changes the numbers under test.
FakeProgressRepository _withGiftsClaimed(FakeProgressRepository progress) =>
    progress
      ..gifts.addAll([
        '${LedgerReason.welcomeBonus}/welcome',
        '${LedgerReason.dailyReward}/${Gift.dayKey(DateTime.now())}',
      ]);

void main() {
  testWidgets('splash loads content and opens the home screen', (tester) async {
    await _pumpApp(tester, FakeLevelRepository());

    expect(find.text('Oyna'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);
  });

  testWidgets('home -> level select -> level and back again', (tester) async {
    await _pumpApp(tester, FakeLevelRepository());

    await tester.tap(find.text('Oyna'));
    await tester.pumpAndSettle();
    expect(find.text('Test World'), findsOneWidget);

    await tester.tap(find.text('Test Level'));
    // The game loop never settles: pump frames instead.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text('Fincan'), findsOneWidget);

    await _back(tester);
    expect(find.text('Test World'), findsOneWidget);

    await _back(tester);
    expect(find.text('Oyna'), findsOneWidget);
  });

  testWidgets('the chosen mode is the one the level opens in', (tester) async {
    await _pumpApp(tester, FakeLevelRepository());
    await tester.tap(find.text('Oyna'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(GameMode.timed.label));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test Level'));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    final screen = tester.widget<GameplayScreen>(find.byType(GameplayScreen));
    expect(screen.mode, GameMode.timed);
    expect(find.byType(CountdownBadge), findsOneWidget);
  });

  testWidgets('a new player gets the welcome gift once', (tester) async {
    final progress = FakeProgressRepository();
    await _pumpApp(tester, FakeLevelRepository(), progress: progress);

    expect(find.text('Hoş geldin! +100 altın kazandın.'), findsOneWidget);
    expect(find.bySemanticsLabel('Altın: 100'), findsOneWidget);

    // Coming back to the home screen pays nothing more.
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await _back(tester);
    expect(progress.gold, 100);
  });

  testWidgets('the daily gift is collected once', (tester) async {
    final progress = FakeProgressRepository()
      ..gifts.add('${LedgerReason.welcomeBonus}/welcome');
    await _pumpApp(tester, FakeLevelRepository(), progress: progress);

    await tester.tap(find.text('Günlük ödül'));
    await tester.pumpAndSettle();

    expect(progress.gold, 25);
    expect(find.text('Günlük ödül'), findsNothing);
  });

  testWidgets('settings switch the music and are saved', (tester) async {
    final audio = FakeAudioPlayer();
    final settings = FakeSettingsRepository();
    await _pumpApp(
      tester,
      FakeLevelRepository(),
      audio: audio,
      settings: settings,
    );
    expect(audio.musicPlaying, isTrue);
    expect(audio.preloads, 1);

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Müzik'));
    await tester.pumpAndSettle();

    expect(settings.stored, {SettingKeys.music: 'false'});
    expect(audio.musicPlaying, isFalse);
    final musicSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Müzik'),
    );
    expect(musicSwitch.value, isFalse);
  });

  testWidgets('home shows saved gold and total stars', (tester) async {
    await _pumpApp(
      tester,
      FakeLevelRepository(),
      progress: _withGiftsClaimed(
        FakeProgressRepository(
          gold: 120,
          progress: {
            testLevelId: const LevelProgress(
              levelId: testLevelId,
              bestStars: 2,
              completions: 1,
            ),
          },
        ),
      ),
    );

    expect(find.bySemanticsLabel('Altın: 120'), findsOneWidget);
    expect(find.bySemanticsLabel('Yıldız: 2'), findsOneWidget);
  });

  testWidgets('later levels stay locked until the previous one is done', (
    tester,
  ) async {
    const twoLevels = LevelCatalog(
      worlds: [
        WorldEntry(
          id: testWorldId,
          title: 'Test World',
          levels: [
            LevelEntry(id: testLevelId, title: 'First', asset: 'a.json'),
            LevelEntry(id: 'lvl_two', title: 'Second', asset: 'b.json'),
          ],
        ),
      ],
    );
    final progress = FakeProgressRepository();
    await _pumpApp(
      tester,
      FakeLevelRepository(catalog: twoLevels),
      progress: progress,
    );
    await tester.tap(find.text('Oyna'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.lock), findsOneWidget);

    // Finishing the first level unlocks the second, live.
    await progress.recordCompletion(
      level: testLevel(),
      misses: 0,
      elapsed: const Duration(seconds: 30),
      completedAt: DateTime(2026),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.lock), findsNothing);
  });

  testWidgets('home -> settings and back', (tester) async {
    await _pumpApp(tester, FakeLevelRepository());

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Ses efektleri'), findsOneWidget);

    await _back(tester);
    expect(find.text('Oyna'), findsOneWidget);
  });

  testWidgets('splash shows an error and recovers on retry', (tester) async {
    await _pumpApp(tester, _FlakyRepository());

    expect(find.text('Bir şeyler ters gitti.'), findsOneWidget);

    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Oyna'), findsOneWidget);
  });

  testWidgets('a level missing from the content shows an error', (
    tester,
  ) async {
    await _pumpApp(tester, FakeLevelRepository(levels: []));

    await tester.tap(find.text('Oyna'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test Level'));
    await tester.pumpAndSettle();

    expect(find.text('Bir şeyler ters gitti.'), findsOneWidget);
  });

  testWidgets('an unknown route shows the not-found screen', (tester) async {
    await _pumpApp(tester, FakeLevelRepository());

    await tester.binding.handlePushRoute('/nowhere');
    await tester.pumpAndSettle();

    expect(find.text('Sayfa bulunamadı'), findsOneWidget);
  });
}
