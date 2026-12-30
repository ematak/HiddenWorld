/// Makes the store screenshots from the real screens of the game, with a
/// line of text over each:
///
///   HW_STORE=build/store flutter test tool/store/screenshots_test.dart
///
/// Nothing is written without HW_STORE. The player on them is made up: some
/// places are finished, there is some gold.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hidden_world/app/theme/app_theme.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/core/widgets/game_ui.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/gameplay/presentation/gameplay_screen.dart';
import 'package:hidden_world/features/home/presentation/home_screen.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/mini_games/presentation/mini_games_screen.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/plays/presentation/differences_screen.dart';
import 'package:hidden_world/features/plays/presentation/relic_tiles_screen.dart';
import 'package:hidden_world/features/plays/presentation/swap_puzzle_screen.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:hidden_world/features/treasures/presentation/museum_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/helpers/fake_audio_and_settings.dart';
import '../../test/helpers/fake_monetization.dart';
import '../../test/helpers/fake_progress_repository.dart';
import '../../test/helpers/fake_treasure_road_repository.dart';

final String _out = Platform.environment['HW_STORE'] ?? '';

/// Where they go, how large they are, and the logical width of the screen
/// inside.
const _devices = [
  (folder: 'play', size: Size(1080, 2160), width: 412.0),
  (folder: 'app_store/iphone_6.9', size: Size(1320, 2868), width: 440.0),
  (folder: 'app_store/iphone_6.3', size: Size(1206, 2622), width: 402.0),
  (folder: 'app_store/ipad_13', size: Size(2064, 2752), width: 820.0),
];

/// How much of the height the text takes.
const _captionShare = 0.15;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(rootBundle.clear);
  final page = GlobalKey();

  Future<ui.Image> grab(WidgetTester tester, double ratio) async =>
      (await tester.runAsync(
        () =>
            (page.currentContext!.findRenderObject()! as RenderRepaintBoundary)
                .toImage(pixelRatio: ratio),
      ))!;

  Future<void> pass(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> loadFonts() async {
    final nunito = FontLoader('Nunito')
      ..addFont(rootBundle.load('assets/fonts/Nunito.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await nunito.load();
    await icons.load();
  }

  Future<void> make(
    WidgetTester tester,
    String name,
    String caption,
    Widget screen, {
    Future<void> Function(WidgetTester tester)? then,
  }) async {
    if (_out.isEmpty) return;
    addTearDown(tester.view.reset);
    await tester.runAsync(loadFonts);
    final catalog = (await tester.runAsync(
      AssetLevelRepository(bundle: rootBundle).loadCatalog,
    ))!;
    // Two and a half places of the eleven are done.
    final finished = catalog.worlds.first.levels.take(15).map((l) => l.id);

    for (final device in _devices) {
      final ratio = device.size.width / device.width;
      final frame = device.size / ratio;
      final inner = Size(frame.width * 0.86, 0);
      final shown = Size(
        inner.width,
        frame.height * (1 - _captionShare) - frame.width * 0.05,
      );
      // The screen is laid out as on a real device of that width.
      final scale = shown.width / frame.width;
      final laidOut = shown / scale;

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = laidOut;
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            progressRepositoryProvider.overrideWithValue(
              FakeProgressRepository(
                gold: 1240,
                hints: 3,
                progress: {
                  for (final (i, id) in finished.indexed)
                    id: LevelProgress(
                      levelId: id,
                      bestStars: i % 4 == 2 ? 2 : 3,
                      completions: 1,
                    ),
                },
              )..gifts.add('${LedgerReason.welcomeBonus}/welcome'),
            ),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 29, 10)),
            treasureRoadRepositoryProvider.overrideWithValue(
              FakeTreasureRoadRepository(),
            ),
            audioPlayerProvider.overrideWithValue(FakeAudioPlayer()),
            adServiceProvider.overrideWithValue(FakeAdService()),
            settingsRepositoryProvider.overrideWithValue(
              FakeSettingsRepository({
                SettingKeys.remindersAsked: 'true',
                SettingKeys.journeyWelcomed: 'true',
              }),
            ),
          ],
          child: RepaintBoundary(
            key: page,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark(),
              routerConfig: GoRouter(
                initialLocation: '/home',
                routes: [GoRoute(path: '/home', builder: (_, _) => screen)],
              ),
            ),
          ),
        ),
      );
      await pass(tester, 40);
      if (find.text('Başla').evaluate().isNotEmpty && then == null) {
        await tester.tap(find.text('Başla'));
        await pass(tester, 40);
      }
      await then?.call(tester);
      final picture = await grab(tester, ratio * scale);

      tester.view.physicalSize = frame;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(
          key: page,
          child: _Poster(caption: caption, picture: picture, shown: shown),
        ),
      );
      final poster = await grab(tester, ratio);
      expect(poster.width, device.size.width.round());
      expect(poster.height, device.size.height.round());
      await tester.runAsync(() async {
        final data = await poster.toByteData(format: ui.ImageByteFormat.png);
        final file = File('$_out/${device.folder}/$name.png');
        file.parent.createSync(recursive: true);
        file.writeAsBytesSync(data!.buffer.asUint8List());
      });
      picture.dispose();
      poster.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
  }

  testWidgets('map', (tester) async {
    await make(
      tester,
      '01_harita',
      'İstanbul’un kayıp\ntarihini keşfet',
      const HomeScreen(),
    );
  });

  testWidgets('Hagia Sophia', (tester) async {
    await make(
      tester,
      '02_ayasofya',
      'Tarihi yerlerde\ngizli nesneleri bul',
      const GameplayScreen(levelId: 't06b'),
    );
  });

  testWidgets('museum', (tester) async {
    await make(
      tester,
      '03_muze',
      'Çalınan eserleri\nparça parça birleştir',
      const MuseumScreen(),
    );
  });

  testWidgets('the treasury', (tester) async {
    await make(
      tester,
      '04_topkapi',
      'Topkapı Sarayı’nın\nodalarına gir',
      const GameplayScreen(levelId: 't08b'),
    );
  });

  testWidgets('differences', (tester) async {
    final catalog = (await tester.runAsync(
      AssetLevelRepository(bundle: rootBundle).loadCatalog,
    ))!;
    await make(
      tester,
      '05_farki_bul',
      'İki resim arasındaki\n10 farkı bul',
      DifferencesScreen(
        levelId: 't04a_differences',
        pictures: catalog.levelById('t04a_differences')!.differences!,
      ),
    );
  });

  testWidgets('tiles', (tester) async {
    await make(
      tester,
      '06_mahjong',
      'Tarihi eşyalarla\nmahjong oyna',
      RelicTilesScreen(levelId: 't04b_tiles', random: math.Random(4)),
    );
  });

  testWidgets('puzzle', (tester) async {
    await make(
      tester,
      '07_yapboz',
      'İstanbul’u\nparça parça kur',
      SwapPuzzleScreen(levelId: 't05a_puzzle', random: math.Random(4)),
    );
  });

  testWidgets('daily games', (tester) async {
    await make(
      tester,
      '08_gunluk_oyunlar',
      'Her gün\nbaşka bulmacalar',
      const MiniGamesScreen(),
    );
  });

  testWidgets('feature graphic', (tester) async {
    if (_out.isEmpty) return;
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 500);
    await tester.pumpWidget(
      RepaintBoundary(key: page, child: const _FeatureGraphic()),
    );
    await tester.runAsync(() async {
      for (final image in find.byType(Image).evaluate()) {
        await precacheImage((image.widget as Image).image, image);
      }
    });
    await tester.pump();
    final picture = await grab(tester, 1);
    await tester.runAsync(() async {
      final data = await picture.toByteData(format: ui.ImageByteFormat.png);
      File(
        '$_out/feature_1024x500.png',
      ).writeAsBytesSync(data!.buffer.asUint8List());
    });
    picture.dispose();
  });
}

/// The banner at the top of the Play listing: Hagia Sophia, the name, and
/// some of the things to find.
class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic();

  static const _things = [
    ('t08b_golden_apple', 640.0, 285.0, 130.0),
    ('t06b_brass_astrolabe', 760.0, 60.0, 150.0),
    ('t01a_owl', 850.0, 220.0, 170.0),
    ('t01a_iron_key', 610.0, 90.0, 120.0),
  ];

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/scenes/history/level_14.webp',
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.62),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xCC1E1209), Color(0x661E1209)],
              ),
            ),
          ),
        ),
        for (final (name, left, top, size) in _things)
          Positioned(
            left: left,
            top: top,
            width: size,
            height: size,
            child: Image.asset('assets/images/objects/$name.webp'),
          ),
        Positioned(
          left: 50,
          top: 40,
          width: 520,
          height: 420,
          child: Image.asset(GameArt.logo),
        ),
      ],
    ),
  );
}

class _Poster extends StatelessWidget {
  const _Poster({
    required this.caption,
    required this.picture,
    required this.shown,
  });

  final String caption;
  final ui.Image picture;
  final Size shown;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6B4526), Color(0xFF2B1A0E)],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: shown.width * 0.07),
              child: Center(
                child: Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    color: const Color(0xFFFFE9B8),
                    fontSize: shown.width * 0.082,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(
                        color: Color(0x99000000),
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(shown.width * 0.065),
              border: Border.all(color: const Color(0xFFD9A441), width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0xAA000000), blurRadius: 18),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(shown.width * 0.06),
              child: SizedBox.fromSize(
                size: shown,
                child: RawImage(
                  image: picture,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
          SizedBox(height: shown.width * 0.05),
        ],
      ),
    ),
  );
}
