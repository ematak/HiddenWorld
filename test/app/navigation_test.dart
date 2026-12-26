import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/app/app.dart';
import 'package:hidden_world/core/widgets/game_ui.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/daily_cards/domain/daily_cards.dart';
import 'package:hidden_world/features/economy/domain/gifts.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/gameplay/application/scene_image_provider.dart';
import 'package:hidden_world/features/home/presentation/home_screen.dart';
import 'package:hidden_world/features/journey/application/journey_providers.dart';
import 'package:hidden_world/features/journey/domain/journey.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/monetization/presentation/rewarded_ad_button.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';
import 'package:hidden_world/features/splash/presentation/splash_screen.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:hidden_world/features/treasure_road/domain/treasure_road.dart';
import 'package:hidden_world/features/update/app_update.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_audio_and_settings.dart';
import '../helpers/fake_monetization.dart';
import '../helpers/fake_progress_repository.dart';
import '../helpers/fake_treasure_road_repository.dart';
import '../helpers/level_fixtures.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  LevelRepository repository, {
  FakeProgressRepository? progress,
  FakeAudioPlayer? audio,
  FakeSettingsRepository? settings,
  FakeAdService? ads,
  FakeTreasureRoadRepository? road,
  AppUpdates? updates,
}) async {
  // The menus' endless motions (the map, the hopping sign)
  // rest when animations are turned down, as here, so screens can settle.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        levelRepositoryProvider.overrideWithValue(repository),
        progressRepositoryProvider.overrideWithValue(
          progress ?? FakeProgressRepository(),
        ),
        treasureRoadRepositoryProvider.overrideWithValue(
          road ?? FakeTreasureRoadRepository(),
        ),
        sceneImageProvider.overrideWith((ref, asset) => testSceneImage()),
        audioPlayerProvider.overrideWithValue(audio ?? FakeAudioPlayer()),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(_welcomed),
        ),
        journeyProvider.overrideWith(
          (ref) async => const Journey([
            JourneyPlace(
              title: 'Şehir',
              map: CityMap(picture: 'p', depth: 'd'),
            ),
          ]),
        ),
        mapArtProvider.overrideWith(
          (ref, map) => MapArt(
            picture: testSceneImage(),
            depth: testSceneImage(),
            nearness: null,
          ),
        ),
        if (ads != null) adServiceProvider.overrideWithValue(ads),
        if (updates != null) appUpdatesProvider.overrideWithValue(updates),
        // Pictures never finish decoding in widget tests.
        imagePreloaderProvider.overrideWithValue((_, _) async {}),
      ],
      child: const HiddenWorldApp(),
    ),
  );
  await tester.pumpAndSettle();
  // The home screen reads the save before it greets.
  await tester.pumpAndSettle();
}

/// The card that opens the journey has been read.
const _welcomed = {SettingKeys.journeyWelcomed: 'true'};

/// The home screen's button that opens the next level.
final _play = find.byKey(HomeScreen.playKey);

Future<void> _back(WidgetTester tester) async {
  // The system back button: the tabs have none on screen.
  await tester.binding.handlePopRoute();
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

const _twoLevels = LevelCatalog(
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

void main() {
  testWidgets('splash loads content and opens the home screen', (tester) async {
    await _pumpApp(tester, FakeLevelRepository());

    expect(_play, findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);
  });

  group('treasure road', () {
    testWidgets('home shows how far along the road the player is', (
      tester,
    ) async {
      final road = FakeTreasureRoadRepository(state: const RoadState(step: 2));
      await _pumpApp(tester, FakeLevelRepository(), road: road);

      expect(find.bySemanticsLabel('Hazine Yolu: 2/10'), findsOneWidget);

      // The button opens the road up the tree.
      await tester.tap(find.bySemanticsLabel('Hazine Yolu: 2/10'));
      await tester.pumpAndSettle();
      expect(find.text('Hazine Yolu'), findsOneWidget);
      expect(find.text('2 / 10'), findsOneWidget);
      expect(find.text('40 altın'), findsOneWidget);

      await tester.tap(find.byTooltip('Kurallar'));
      await tester.pumpAndSettle();
      expect(find.text('Anladım'), findsOneWidget);
    });

    testWidgets('a chest reached opens on the home screen and pays', (
      tester,
    ) async {
      final wallet = FakeProgressRepository();
      final road = FakeTreasureRoadRepository(
        state: const RoadState(step: 3),
        wallet: wallet,
      );
      await _pumpApp(
        tester,
        FakeLevelRepository(),
        progress: wallet,
        road: road,
      );

      expect(find.text('Tahta Sandık'), findsOneWidget);
      await tester.tap(find.text('Sandığı Aç'));
      await tester.pumpAndSettle();

      expect(find.text('+40 altın'), findsOneWidget);
      // With the welcome gift of the first visit.
      expect(wallet.gold, 100 + 40);
      expect(road.state.ready, isEmpty);

      await tester.tap(find.text('Topla'));
      await tester.pumpAndSettle();
      expect(find.text('Tahta Sandık'), findsNothing);
      // Opened on the road, which the chest brought up by itself.
      expect(find.text('Açıldı'), findsOneWidget);
      await _back(tester);
      expect(_play, findsOneWidget);
      // Once: the road does not come up again.
      expect(find.text('Açıldı'), findsNothing);
    });

    testWidgets('a chest reached during a level waits for the home screen', (
      tester,
    ) async {
      final road = FakeTreasureRoadRepository(state: const RoadState(step: 2));
      await _pumpApp(tester, FakeLevelRepository(), road: road);

      await tester.tap(_play);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      // The step a finished level gives, while its screen is still up.
      await road.advance();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Tahta Sandık'), findsNothing);

      await tester.tap(find.byTooltip('Duraklat'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Haritaya Dön'));
      await tester.pumpAndSettle();
      expect(find.text('Tahta Sandık'), findsOneWidget);
    });

    testWidgets('the big chest gives free hints and a new round', (
      tester,
    ) async {
      final wallet = FakeProgressRepository();
      final road = FakeTreasureRoadRepository(
        state: const RoadState(step: 10, opened: {0, 1}),
        wallet: wallet,
      );
      await _pumpApp(
        tester,
        FakeLevelRepository(),
        progress: wallet,
        road: road,
      );

      expect(find.text('Büyük Hazine Sandığı'), findsOneWidget);
      await tester.tap(find.text('Sandığı Aç'));
      await tester.pumpAndSettle();

      expect(find.text('+3 ücretsiz ipucu'), findsOneWidget);
      expect(wallet.hints, 3);
      expect(road.state, const RoadState(round: 1));
    });
  });

  testWidgets(
    'the play button opens the first level and the pause menu leads home',
    (tester) async {
      await _pumpApp(tester, FakeLevelRepository());
      expect(find.text('Bölüm 1'), findsOneWidget);
      expect(find.text('Test Level'), findsOneWidget);

      await tester.tap(_play);
      // The game loop never settles: pump frames instead.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('0 / 2'), findsOneWidget);
      expect(find.text('Fincan'), findsOneWidget);

      // The way out is the pause menu: the strip under the scene has no back
      // button.
      await tester.tap(find.byTooltip('Duraklat'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Haritaya Dön'));
      await tester.pumpAndSettle();
      expect(_play, findsOneWidget);
    },
  );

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

  group('update', () {
    testWidgets('a newer version is offered once and installed', (
      tester,
    ) async {
      resetUpdateCheck();
      final updates = _FakeUpdates(hasUpdate: true);
      await _pumpApp(tester, FakeLevelRepository(), updates: updates);

      expect(find.text('Yeni sürüm hazır!'), findsOneWidget);
      await tester.tap(find.text('Güncelle'));
      await tester.pumpAndSettle();
      expect(updates.installs, 1);
    });

    testWidgets('later closes the offer without installing', (tester) async {
      resetUpdateCheck();
      final updates = _FakeUpdates(hasUpdate: true);
      await _pumpApp(tester, FakeLevelRepository(), updates: updates);

      await tester.tap(find.text('Sonra'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni sürüm hazır!'), findsNothing);
      expect(updates.installs, 0);
    });
  });

  group('games corner', () {
    testWidgets('opens from home with its games and the streak', (
      tester,
    ) async {
      await _pumpApp(tester, FakeLevelRepository());
      await tester.tap(find.bySemanticsLabel('Oyunlar: Oyna!'));
      await tester.pumpAndSettle();
      expect(find.text('Günün Bulmacası'), findsOneWidget);
      expect(find.textContaining('nesneyi 2 dakikada bul.'), findsOneWidget);
      expect(find.text('Hafıza Kartları'), findsOneWidget);
      expect(find.text('Kelime Tahmini'), findsOneWidget);
      expect(find.textContaining('Seri başlat'), findsOneWidget);
      await _back(tester);
      expect(_play, findsOneWidget);
    });
  });

  group('daily cards', () {
    Finder closed() => find.bySemanticsLabel('Kapalı kart');

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 600));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('the free card of the day is picked once', (tester) async {
      final progress = FakeProgressRepository()
        ..gifts.add('${LedgerReason.welcomeBonus}/welcome');
      await _pumpApp(tester, FakeLevelRepository(), progress: progress);

      await tester.tap(find.bySemanticsLabel('Günlük ödül: Al!'));
      await tester.pumpAndSettle();
      expect(find.text('Günlük Ödüller'), findsOneWidget);
      expect(closed(), findsNWidgets(DailyCards.rewards.length));

      await tester.tap(closed().first);
      await settle(tester);

      // One card's worth, and all cards shown face up.
      final won = DailyCards.rewards.where(
        (r) => r.gold == progress.gold && r.hints == progress.hints,
      );
      expect(won, hasLength(1));
      expect(closed(), findsNothing);
      expect(find.text('Karıştır'), findsOneWidget);

      await _back(tester);
      // Now the time until tomorrow's card.
      expect(find.text('Al!'), findsNothing);
      await tester.tap(find.bySemanticsLabel(RegExp('^Günlük ödül')));
      await tester.pumpAndSettle();
      // Open again: no free pick, the shuffle instead.
      expect(closed(), findsNothing);
      expect(find.text('Karıştır'), findsOneWidget);
    });

    testWidgets('a shuffle after an ad gives two more cards', (tester) async {
      final ads = FakeAdService();
      final progress = FakeProgressRepository()
        ..gifts.addAll([
          '${LedgerReason.welcomeBonus}/welcome',
          '${LedgerReason.dailyReward}/${Gift.dayKey(DateTime.now())}',
        ]);
      await _pumpApp(
        tester,
        FakeLevelRepository(),
        progress: progress,
        ads: ads,
      );

      await tester.tap(find.bySemanticsLabel(RegExp('^Günlük ödül')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Karıştır'));
      await settle(tester);

      expect(ads.rewardedShown, 1);
      expect(closed(), findsNWidgets(DailyCards.rewards.length));
      expect(
        find.textContaining('Kart Seç', findRichText: true),
        findsOneWidget,
      );

      await tester.tap(closed().first);
      await settle(tester);
      expect(closed(), findsNWidgets(DailyCards.rewards.length - 1));
      await tester.tap(closed().first);
      await settle(tester);

      expect(
        progress.gifts.where((g) => g.startsWith(LedgerReason.dailyCards)),
        hasLength(2),
      );
      expect(progress.gold + progress.hints, greaterThan(0));
      expect(closed(), findsNothing);
      expect(find.text('Karıştır'), findsOneWidget);
    });

    testWidgets('an ad closed early shuffles nothing', (tester) async {
      final ads = FakeAdService(rewards: false);
      final progress = FakeProgressRepository()
        ..gifts.addAll([
          '${LedgerReason.welcomeBonus}/welcome',
          '${LedgerReason.dailyReward}/${Gift.dayKey(DateTime.now())}',
        ]);
      await _pumpApp(
        tester,
        FakeLevelRepository(),
        progress: progress,
        ads: ads,
      );

      await tester.tap(find.bySemanticsLabel(RegExp('^Günlük ödül')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Karıştır'));
      await settle(tester);

      expect(ads.rewardedShown, 1);
      expect(closed(), findsNothing);
      expect(find.text(adUnavailableMessage), findsOneWidget);
    });
  });

  testWidgets('settings switch the music and are saved', (tester) async {
    final audio = FakeAudioPlayer();
    final settings = FakeSettingsRepository(_welcomed);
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

    expect(settings.stored, {..._welcomed, SettingKeys.music: 'false'});
    expect(audio.musicPlaying, isFalse);
    final musicSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Müzik'),
    );
    expect(musicSwitch.value, isFalse);
  });

  testWidgets('the gold opens the store', (tester) async {
    await _pumpApp(
      tester,
      FakeLevelRepository(),
      progress: _withGiftsClaimed(FakeProgressRepository(gold: 40)),
    );

    await tester.tap(find.bySemanticsLabel('Altın: 40'));
    await tester.pumpAndSettle();
    // The page's title; the bar under it names the store too.
    expect(find.widgetWithText(ArtRibbon, 'Mağaza'), findsOneWidget);
    // No store in tests: it says so instead of showing empty shelves.
    expect(find.text('Satın alma şu an kullanılamıyor'), findsOneWidget);

    await _back(tester);
    expect(_play, findsOneWidget);
  });

  testWidgets('privacy choices are offered only where needed', (tester) async {
    final ads = FakeAdService(privacyRequired: true);
    await _pumpApp(tester, FakeLevelRepository(), ads: ads);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Gizlilik seçenekleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gizlilik seçenekleri'));
    await tester.pumpAndSettle();
    expect(ads.privacyFormsShown, 1);
  });

  testWidgets('no privacy button where it is not needed', (tester) async {
    await _pumpApp(tester, FakeLevelRepository(), ads: FakeAdService());
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    expect(find.text('Gizlilik seçenekleri'), findsNothing);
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

  testWidgets('a finished level is skipped; the next one is offered', (
    tester,
  ) async {
    final progress = FakeProgressRepository();
    await _pumpApp(
      tester,
      FakeLevelRepository(catalog: _twoLevels),
      progress: progress,
    );
    expect(find.text('First'), findsOneWidget);

    await progress.recordCompletion(
      level: testLevel(),
      misses: 0,
      elapsed: const Duration(seconds: 30),
      completedAt: DateTime(2026),
    );
    await tester.pumpAndSettle();

    expect(find.text('First'), findsNothing);
    expect(find.text('Bölüm 2'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('with every level done the small games are left to play', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      FakeLevelRepository(),
      progress: _withGiftsClaimed(
        FakeProgressRepository(
          progress: {
            testLevelId: const LevelProgress(
              levelId: testLevelId,
              bestStars: 3,
              completions: 1,
            ),
          },
        ),
      ),
    );

    expect(
      find.text('Tüm bölümleri bitirdin. Yenileri yakında!'),
      findsOneWidget,
    );
    final play = tester.widget<ArtButton>(_play);
    expect(find.text('Yeni yerler yakında'), findsOneWidget);
    expect(play.label, 'Oyunlar');
    await tester.tap(_play);
    await tester.pumpAndSettle();
    expect(find.text('Günün Bulmacası'), findsOneWidget);
  });

  testWidgets('the bar stays under the tabs; back leads home', (tester) async {
    await _pumpApp(
      tester,
      FakeLevelRepository(),
      progress: _withGiftsClaimed(FakeProgressRepository()),
    );

    await tester.tap(find.text('Mağaza'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ArtRibbon, 'Mağaza'), findsOneWidget);
    expect(find.text('Harita'), findsOneWidget);

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Ses efektleri'), findsOneWidget);
    expect(find.text('Harita'), findsOneWidget);

    await _back(tester);
    expect(_play, findsOneWidget);
  });

  testWidgets('a chest waits while another tab is shown', (tester) async {
    final road = FakeTreasureRoadRepository(state: const RoadState(step: 2));
    await _pumpApp(tester, FakeLevelRepository(), road: road);

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await road.advance();
    await tester.pumpAndSettle();
    expect(find.text('Tahta Sandık'), findsNothing);

    await tester.tap(find.text('Harita'));
    await tester.pumpAndSettle();
    expect(find.text('Tahta Sandık'), findsOneWidget);
  });

  testWidgets('home -> settings and back', (tester) async {
    await _pumpApp(tester, FakeLevelRepository());

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Ses efektleri'), findsOneWidget);

    await _back(tester);
    expect(_play, findsOneWidget);
  });

  testWidgets('splash shows an error and recovers on retry', (tester) async {
    await _pumpApp(tester, _FlakyRepository());

    expect(find.text('Bir şeyler ters gitti.'), findsOneWidget);

    await tester.tap(find.text('Tekrar Dene'));
    await tester.pumpAndSettle();
    expect(_play, findsOneWidget);
  });

  testWidgets('a level missing from the content shows an error', (
    tester,
  ) async {
    await _pumpApp(tester, FakeLevelRepository(levels: []));

    await tester.tap(_play);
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

class _FakeUpdates implements AppUpdates {
  _FakeUpdates({required this.hasUpdate});

  final bool hasUpdate;
  int installs = 0;

  @override
  Future<bool> available() async => hasUpdate;

  @override
  Future<void> install() async => installs++;
}
