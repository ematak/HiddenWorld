import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hidden_world/features/city_packs/application/city_pack_providers.dart';
import 'package:hidden_world/features/city_packs/domain/pack_offer.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/home/presentation/home_screen.dart';
import 'package:hidden_world/features/journey/application/journey_providers.dart';
import 'package:hidden_world/features/journey/domain/journey.dart';
import 'package:hidden_world/features/journey/presentation/map_plate.dart';
import 'package:hidden_world/features/journey/presentation/place_card.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';
import '../../helpers/level_fixtures.dart';

class _Levels implements LevelRepository {
  @override
  Future<LevelCatalog> loadCatalog() async => LevelCatalog(
    worlds: [
      WorldEntry(
        id: testWorldId,
        title: 'Dünya',
        levels: [
          for (final id in ['a', 'b', 'c'])
            LevelEntry(id: id, title: 'Yer $id', asset: '$id.json'),
        ],
      ),
    ],
  );

  @override
  Future<Level> loadLevel(String id) async => testLevel(id: id).copyWith(
    title: 'Yer $id',
    story: LevelStory(
      intro: 'Giriş $id',
      outro: 'Bilgi $id',
      era: 'Yıl $id',
      builder: 'Yapan $id',
      teaser: 'Soru $id',
      more: 'Az bilinen $id',
    ),
  );
}

/// The next city as it stands, without a phone or the internet.
class _Cities extends CityPacksNotifier {
  _Cities(this.step, {this.ask = false});

  final PackStep step;
  bool ask;
  int downloads = 0;

  @override
  CityPacks build() => CityPacks(
    installed: const [],
    step: step,
    received: 1024 * 1024,
    offer: PackOffer(
      id: 'efes',
      title: 'Efes',
      version: 1,
      url: Uri.parse('https://a.b/c'),
      bytes: 4 * 1024 * 1024,
      sha256: '',
    ),
  );

  @override
  bool get shouldAsk => ask;

  @override
  Future<void> setAsked() async => ask = false;

  @override
  Future<void> download() async {
    downloads++;
    state = state.to(PackStep.downloading);
  }
}

void main() {
  Landmark landmark(String title, List<String> levels) => Landmark(
    title: title,
    era: 'Yıl $title',
    marker: Offset(0.5, 0.3 + 0.15 * (title.codeUnitAt(0) - 65)),
    middle: Offset(0.5, 0.35 + 0.15 * (title.codeUnitAt(0) - 65)),
    road: const [Offset(0.4, 0.6), Offset(0.6, 0.7)],
    levels: levels,
  );

  test('a landmark is done, next, locked or coming', () {
    LandmarkState of(List<String> levels) =>
        landmarkState(landmark('A', levels), finished: {'a'}, nextLevel: 'b');
    expect(of(['a']), LandmarkState.done);
    expect(of(['b']), LandmarkState.next);
    expect(of(['a', 'b']), LandmarkState.next);
    expect(of(['c']), LandmarkState.locked);
    expect(of([]), LandmarkState.coming);
    // One of its two levels is done, the other comes later on.
    expect(of(['a', 'c']), LandmarkState.visited);
  });

  test('each city goes on by itself', () {
    const map = CityMap(picture: 'p', depth: 'd');
    final journey = Journey([
      JourneyPlace(
        title: 'X',
        map: map,
        landmarks: [
          landmark('A', ['a']),
        ],
      ),
      JourneyPlace(
        title: 'Y',
        map: map,
        landmarks: [
          landmark('B', ['b']),
        ],
      ),
      const JourneyPlace(title: 'Z'),
    ]);
    expect(journey.statesFor({}), [
      LandmarkState.next,
      LandmarkState.next,
      LandmarkState.coming,
    ]);
    expect(journey.places[0].nextLevel({}), 'a');
    expect(journey.places[1].nextLevel({}), 'b');
    expect(journey.places[1].nextLevel({'b'}), null);
    expect(journey.statesFor({'a'}), [
      LandmarkState.done,
      LandmarkState.next,
      LandmarkState.coming,
    ]);
  });

  Future<FakeProgressRepository> pump(
    WidgetTester tester, {
    bool still = true,
    bool welcomed = true,
    FakeSettingsRepository? settings,
    List<Landmark>? landmarks,
    _Cities? cities,
    List<String> finished = const ['a'],
    JourneyPlace? second,
  }) async {
    final progress = FakeProgressRepository(
      progress: {
        for (final id in finished)
          id: LevelProgress(levelId: id, bestStars: 2, completions: 1),
      },
    )..gifts.add('${LedgerReason.welcomeBonus}/welcome');
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: still);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(393, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          levelRepositoryProvider.overrideWithValue(_Levels()),
          freeNetworkProvider.overrideWithValue(() async => false),
          if (cities != null) cityPacksProvider.overrideWith(() => cities),
          progressRepositoryProvider.overrideWithValue(progress),
          treasureRoadRepositoryProvider.overrideWithValue(
            FakeTreasureRoadRepository(),
          ),
          settingsRepositoryProvider.overrideWithValue(
            settings ??
                FakeSettingsRepository({
                  SettingKeys.remindersAsked: 'true',
                  if (welcomed) SettingKeys.journeyWelcomed: 'true',
                }),
          ),
          journeyProvider.overrideWith(
            (ref) async => Journey(
              [
                JourneyPlace(
                  title: 'Şehir',
                  map: const CityMap(picture: 'p', depth: 'd'),
                  sign: const MapSpot(
                    marker: Offset(0.5, 0.4),
                    middle: Offset(0.5, 0.45),
                  ),
                  landmarks:
                      landmarks ??
                      [
                        landmark('A', ['a']),
                        landmark('B', ['b']),
                        landmark('C', ['c']),
                        landmark('D', []),
                      ],
                ),
                second ??
                    const JourneyPlace(
                      title: 'Efes',
                      sign: MapSpot(
                        marker: Offset(0.5, 0.6),
                        middle: Offset(0.5, 0.65),
                      ),
                    ),
              ],
              title: 'Ülke',
              map: const CityMap(picture: 'c', depth: 'e'),
            ),
          ),
          mapArtProvider.overrideWith(
            (ref, map) => MapArt(
              picture: testSceneImage(),
              depth: testSceneImage(),
              nearness: null,
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/home',
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
              GoRoute(
                path: '/home/play/:id',
                builder: (_, state) =>
                    Text('Bölüm ${state.pathParameters['id']}'),
              ),
            ],
          ),
        ),
      ),
    );
    if (still) {
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
    return progress;
  }

  testWidgets('shows what is done and keeps the rest a surprise', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('1 / 4 yer'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    // The way on, small under the map.
    expect(find.text('Nesne Bul'), findsOneWidget);
    // Its place by name, on the sign and over the button.
    expect(find.text('B'), findsNWidgets(2));
    expect(find.byType(LevelDots), findsOneWidget);
    expect(find.text('Yıl B'), findsNothing);
    expect(find.text('Yıl C'), findsOneWidget);
    expect(find.text('C'), findsNothing);
  });

  testWidgets('near the end the next city is offered once', (tester) async {
    final cities = _Cities(PackStep.offered, ask: true);
    await pump(tester, cities: cities);
    expect(find.text('Yeni şehir: Efes'), findsOneWidget);
    expect(find.textContaining('4 MB'), findsOneWidget);
    expect(find.textContaining('mobil veri'), findsOneWidget);
    await tester.tap(find.text('Sonra'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni şehir: Efes'), findsNothing);
    expect(cities.downloads, 0);
  });

  testWidgets('after the last level the next city can be downloaded', (
    tester,
  ) async {
    final cities = _Cities(PackStep.offered);
    await pump(tester, cities: cities, finished: ['a', 'b', 'c']);
    expect(find.text('Efes: İndir · 4 MB'), findsOneWidget);
    await tester.tap(find.text('Şehri İndir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İndir'));
    await tester.pumpAndSettle();
    expect(cities.downloads, 1);
    expect(find.text('Efes: İniyor %25'), findsOneWidget);
    expect(find.text('Oyunlar'), findsOneWidget);
  });

  testWidgets('the country shows how far the next city is', (tester) async {
    final cities = _Cities(PackStep.failed);
    await pump(tester, cities: cities);
    await tester.tap(find.text('Ülke'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam et · %25'));
    await tester.pumpAndSettle();
    expect(find.textContaining('kaldığı yerden'), findsOneWidget);
    await tester.tap(find.text('Yeniden Dene'));
    await tester.pumpAndSettle();
    expect(find.text('İniyor %25'), findsOneWidget);
  });

  testWidgets('a done place tells its story again', (tester) async {
    await pump(tester);
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('Bilgi a'), findsOneWidget);
    expect(find.text('Yapan a'), findsOneWidget);
    expect(find.text('Az bilinen a'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text('Bilgi a'), findsNothing);
  });

  testWidgets('a finished level can be played again', (tester) async {
    await pump(tester);
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm 1'), findsOneWidget);
    await tester.tap(find.byTooltip('Yeniden Oyna'));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm a'), findsOneWidget);
  });

  testWidgets('a place finished in part lists all its levels', (tester) async {
    final half = [
      landmark('A', ['a', 'b', 'c']),
    ];
    await pump(tester, landmarks: half);
    await tester.tap(find.text('A').first);
    await tester.pumpAndSettle();
    expect(find.text('Sıradaki'), findsOneWidget);
    expect(find.byTooltip('Oyna'), findsOneWidget);
    // The one after the next is there too, but cannot be started.
    expect(find.text('Bölüm 3'), findsOneWidget);
    expect(find.text('Kilitli'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    // Only what is finished tells its story and can be repeated.
    expect(find.text('Bilgi a'), findsOneWidget);
    expect(find.text('Bilgi b'), findsNothing);
    expect(find.byTooltip('Yeniden Oyna'), findsOneWidget);
    await tester.tap(find.text('Sıradaki Bölüm'));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm b'), findsOneWidget);
  });

  testWidgets('many levels stay readable on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PlaceCard(
          title: 'Yer',
          era: 'Yıl',
          nextLevel: 'l8',
          levels: [
            for (var i = 1; i <= 9; i++)
              (
                level: testLevel(id: 'l$i').copyWith(
                  story: LevelStory(
                    intro: '',
                    outro: 'Bilgi $i',
                    more: 'Fazlası $i',
                  ),
                ),
                number: i,
                kind: 'Tarihi Mahjong',
                stars: i < 8 ? 3 : null,
                tiles: i.isEven ? ['a', 'b', 'c', 'd'] : null,
              ),
          ],
        ),
      ),
    );
    await tester.pump();
    // As large as it was written, and the way on in sight.
    expect(find.text('Bölüm 8').hitTestable(), findsOneWidget);
    final name = tester.getRect(find.text('Bölüm 1'));
    expect(name.height, greaterThan(16));
    expect(tester.getRect(find.text('Sıradaki Bölüm')).bottom, lessThan(568));
    // Only the story that was asked for is open.
    expect(find.textContaining('Bilgi '), findsNothing);
    await tester.ensureVisible(find.text('Bölüm 5'));
    await tester.tap(find.text('Bölüm 5'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bilgi '), findsOneWidget);
    expect(find.text('Fazlası 5').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Bölüm 5'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bilgi '), findsNothing);
  });

  testWidgets('a locked place says so, the next one opens its level', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Yıl C'));
    await tester.pumpAndSettle();
    expect(find.textContaining('önce sıradaki yeri'), findsOneWidget);
    await tester.tap(find.text('B').first);
    await tester.pumpAndSettle();
    expect(find.text('Bölüm b'), findsOneWidget);
  });

  testWidgets('a finished place is ticked and the next one opens', (
    tester,
  ) async {
    final progress = await pump(tester);
    expect(find.text('Bölüm 2'), findsOneWidget);
    await progress.recordCompletion(
      level: testLevel(id: 'b'),
      misses: 0,
      elapsed: const Duration(seconds: 30),
      completedAt: DateTime(2026),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 / 4 yer'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('Bölüm 3'), findsOneWidget);
  });

  testWidgets('the opening card is shown once, before the first level', (
    tester,
  ) async {
    final settings = FakeSettingsRepository({
      SettingKeys.remindersAsked: 'true',
    });
    await pump(tester, settings: settings);
    // Over the country; from there it goes down to the first city.
    expect(find.text('Zaman Yolculuğu'), findsOneWidget);
    expect(find.text('1 / 2 şehir açık'), findsOneWidget);
    await tester.tap(find.text('Yola Çık'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 4 yer'), findsOneWidget);
    expect(find.text('Zaman Yolculuğu'), findsNothing);
    expect(settings.stored[SettingKeys.journeyWelcomed], 'true');

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, settings: settings);
    expect(find.text('Zaman Yolculuğu'), findsNothing);
  });

  testWidgets('a player of the old levels is told the map is new', (
    tester,
  ) async {
    final settings = FakeSettingsRepository({
      SettingKeys.remindersAsked: 'true',
      SettingKeys.returning: 'true',
    });
    await pump(tester, settings: settings);
    expect(find.text('Yeni macera başladı!'), findsOneWidget);
    expect(find.textContaining('ipuçların'), findsOneWidget);
    await tester.tap(find.text('Yola Çık'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, settings: settings);
    expect(find.text('Yeni macera başladı!'), findsNothing);
  });

  testWidgets('cities are chosen on the map of the country', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Şehirler: Ülke'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 şehir açık'), findsOneWidget);
    // The way on stays at hand.
    expect(find.text('Oyna'), findsOneWidget);

    await tester.tap(find.text('Efes'));
    await tester.pumpAndSettle();
    expect(find.text('Efes yakında açılacak.'), findsOneWidget);

    await tester.tap(find.text('Şehir'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 4 yer'), findsOneWidget);

    // The back button leads down to the city as well.
    await tester.tap(find.bySemanticsLabel('Şehirler: Ülke'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 / 4 yer'), findsOneWidget);
  });

  testWidgets('the button goes on in the city that was picked', (tester) async {
    await pump(
      tester,
      landmarks: [
        landmark('A', ['a', 'b']),
      ],
      second: JourneyPlace(
        title: 'Efes',
        map: const CityMap(picture: 'p', depth: 'd'),
        sign: const MapSpot(
          marker: Offset(0.5, 0.6),
          middle: Offset(0.5, 0.65),
        ),
        landmarks: [
          landmark('B', ['c']),
        ],
      ),
    );
    expect(find.text('Bölüm 2'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Şehirler: Ülke'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Efes'));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm 3'), findsOneWidget);

    // It stays so on the map of the country.
    await tester.tap(find.bySemanticsLabel('Şehirler: Ülke'));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm 3'), findsOneWidget);
    await tester.tap(find.text('Şehir'));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm 2'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Şehirler: Ülke'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Efes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeScreen.playKey));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm c'), findsOneWidget);
  });

  testWidgets('the clouds close and open between the two maps', (tester) async {
    Future<void> run() async {
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    await pump(tester, still: false);
    await run();
    await tester.tap(find.bySemanticsLabel('Şehirler: Ülke'));
    await run();
    expect(find.text('1 / 2 şehir açık'), findsOneWidget);
    await tester.tap(find.text('Şehir'));
    // A second tap on the way changes nothing.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Şehir'), warnIfMissed: false);
    await run();
    expect(find.text('1 / 4 yer'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('dragging moves the map and its signs', (tester) async {
    await pump(tester);
    final before = tester.getCenter(find.text('A')).dy;
    await tester.dragFrom(const Offset(60, 600), const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('A')).dy, greaterThan(before + 10));
  });

  testWidgets('the living map flies in, and on after a finished level', (
    tester,
  ) async {
    Future<void> run() async {
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    final progress = await pump(tester, still: false);
    await run();
    final before = tester.getCenter(find.text('A')).dy;
    await progress.recordCompletion(
      level: testLevel(id: 'b'),
      misses: 0,
      elapsed: const Duration(seconds: 30),
      completedAt: DateTime(2026),
    );
    await run();
    expect(tester.takeException(), isNull);
    // The place after it lies lower on the map, so the map moved up.
    expect(tester.getCenter(find.text('A')).dy, lessThan(before - 20));
    expect(find.text('B'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
