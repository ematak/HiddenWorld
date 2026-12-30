import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/router/main_shell.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/event_button.dart';
import '../../../core/widgets/game_ui.dart';
import '../../city_packs/application/city_pack_providers.dart';
import '../../city_packs/presentation/ask_for_city.dart';
import '../../daily_cards/presentation/daily_cards_screen.dart';
import '../../economy/domain/gifts.dart';
import '../../gameplay/presentation/widgets/game_overlay_card.dart';
import '../../journey/application/journey_providers.dart';
import '../../journey/domain/journey.dart';
import '../../journey/presentation/city_map.dart';
import '../../journey/presentation/country_map.dart';
import '../../journey/presentation/map_plate.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level_catalog.dart';
import '../../level/domain/level_difficulty.dart';
import '../../level/presentation/difficulty_badge.dart';
import '../../mini_games/presentation/mini_games_screen.dart';
import '../../notifications/presentation/reminder_prompt.dart';
import '../../progress/application/progress_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../../treasure_road/presentation/treasure_road_button.dart';
import '../../treasures/application/treasure_providers.dart';
import '../../update/app_update.dart';

/// A test build can open one level again: built with
/// `--dart-define=REPLAY_LEVEL=s01_r2`, "Oyna" opens that level, whatever
/// has been played. Empty, and so without effect, in a normal build.
const _replayLevel = String.fromEnvironment('REPLAY_LEVEL');

/// The level "Oyna" opens: the first not finished, or in a test build the
/// replay level.
({int number, LevelEntry level})? _nextToPlay(
  LevelCatalog catalog,
  Set<String> finished,
) {
  if (_replayLevel.isEmpty) return catalog.nextToPlay(finished);
  final skipped = finished.toSet()..remove(_replayLevel);
  var next = catalog.nextToPlay(skipped);
  while (next != null && next.level.id != _replayLevel) {
    skipped.add(next.level.id);
    next = catalog.nextToPlay(skipped);
  }
  return next ?? catalog.nextToPlay(finished);
}

/// [id] with its place in the whole game; null if it is not in [catalog].
({int number, LevelEntry level})? _entryOf(LevelCatalog catalog, String? id) {
  final level = id == null ? null : catalog.levelById(id);
  return level == null ? null : (number: catalog.numberOf(id!)!, level: level);
}

/// The game's front page: the city the player is in, as a living map, with
/// the way on at the foot. The game goes on from where it was left.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  /// The button that opens the next level.
  static const Key playKey = Key('home-play');

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  /// How long the map celebrates a finished level before anything is asked.
  static const Duration _celebration = Duration(seconds: 5);

  bool _remindersChecked = false;

  /// The next city is being offered.
  bool _asking = false;
  Timer? _reminders;

  /// The opening card is up, or it is not known yet whether it has to be.
  bool _held = true;

  /// The country's map is up instead of the city's.
  late bool _country =
      ref.read(settingsStreamProvider).value?.journeyWelcomed == false;

  /// The city being gone down to on the country's map.
  JourneyPlace? _entering;

  /// The city picked there; null for the one the game goes on in.
  JourneyPlace? _city;

  /// Clouds that close over one map and open over the other.
  late final AnimationController _clouds = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  bool _changing = false;

  /// Changes to the map of [city], or to the country's when null.
  Future<void> _goTo(JourneyPlace? city) async {
    if (_changing || (city == null && _country)) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() {
        _country = city == null;
        _city = city ?? _city;
      });
      return;
    }
    _changing = true;
    if (city != null) {
      setState(() => _entering = city);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
    }
    await _clouds.forward();
    if (!mounted) return;
    setState(() {
      _country = city == null;
      _city = city ?? _city;
      _entering = null;
    });
    await _artOf(city);
    if (!mounted) return;
    _changing = false;
    await _clouds.reverse();
  }

  /// Until the map to be shown is ready to draw, behind the clouds.
  Future<void> _artOf(JourneyPlace? city) async {
    final map = city == null ? ref.read(journeyProvider).value?.map : city.map;
    if (map == null) return;
    // Kept until the map itself is there to hold it.
    final hold = ref.listenManual(mapArtProvider(map), (_, _) {});
    try {
      await ref.read(mapArtProvider(map).future);
      await WidgetsBinding.instance.endOfFrame;
    } on Object {
      // The game goes on without the picture.
    } finally {
      if (mounted) hold.close();
    }
  }

  /// What lies over the map, which keeps the sign of the next place clear
  /// of it.
  final GlobalKey _header = GlobalKey();
  final GlobalKey _events = GlobalKey();
  final GlobalKey _ways = GlobalKey();
  final GlobalKey _onward = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_open()));
  }

  @override
  void dispose() {
    _reminders?.cancel();
    _clouds.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (!mounted) return;
    await _welcome();
    if (!mounted) return;
    setState(() => _held = false);
    // Paid once per player; later visits find it already claimed.
    await _claim(const Gift.welcome(), 'Hoş geldin!');
    if (mounted) await offerUpdateOnce(context, ref);
  }

  /// Once per player: what the journey is about, over the country; from
  /// there it goes down to the first city.
  Future<void> _welcome() async {
    final AppSettings settings;
    try {
      settings = await ref.read(settingsStreamProvider.future);
    } on Object {
      return;
    }
    if (settings.journeyWelcomed || !mounted) return;
    setState(() => _country = true);
    await showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (context) => Material(
        type: MaterialType.transparency,
        child: GameOverlayCard(
          title: settings.returning
              ? 'Yeni macera başladı!'
              : 'Zaman Yolculuğu',
          primaryLabel: 'Yola Çık',
          onPrimary: () => Navigator.of(context).pop(),
          children: [
            Text(
              settings.returning
                  ? 'Gizli Dünya artık Kayıp Eser! Yeni adıyla oyun gerçek '
                        'tarihi yerlerde geçiyor: yeni bir harita, '
                        'yepyeni bölümler ve nesneler seni bekliyor.\n\n'
                        'Altınların, ipuçların ve satın aldıkların seninle. '
                        'Harita ise en baştan açılıyor!'
                  : 'Eski bir harita buldun. Bu toprakların yüzyıllardır '
                        'sakladığı hikâyeler sisin altında bekliyor.\n\n'
                        'Yolu aşağıdan yukarı izle, gizli nesneleri bul, '
                        'sisi dağıt!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
    await ref
        .read(settingsRepositoryProvider)
        .setFlag(SettingKeys.journeyWelcomed, enabled: true);
    if (!mounted) return;
    final city = ref.read(journeyProvider).value?.home;
    if (city != null) await _goTo(city);
  }

  /// After the first finished level, once: may the game send reminders?
  /// Not before the map has shown what the level opened.
  void _checkReminders(bool anyFinished) {
    if (_remindersChecked || !anyFinished) return;
    _remindersChecked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        unawaited(askForRemindersOnce(context, ref));
        return;
      }
      _reminders = Timer(_celebration, () {
        if (!mounted) return;
        final inFront =
            (ModalRoute.of(context)?.isCurrent ?? true) &&
            TickerMode.valuesOf(context).enabled;
        if (inFront) {
          unawaited(askForRemindersOnce(context, ref));
        } else {
          // Already playing again: the next time home.
          _remindersChecked = false;
        }
      });
    });
  }

  /// Near the end of the journey: looks for the next city, asks for it where
  /// it would cost mobile data, and takes it in once it is there. Only while
  /// the map is in front.
  void _checkCities(CityPacks packs, int left) {
    final near = left <= CityPacksNotifier.nearTheEnd;
    if (_held || _asking || !(near || packs.installed.isNotEmpty)) return;
    if (!TickerMode.valuesOf(context).enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _asking) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      final cities = ref.read(cityPacksProvider.notifier);
      if (packs.step == PackStep.ready) return cities.activate();
      if (packs.step == PackStep.none) return cities.look(near: near);
      if (!cities.shouldAsk) return;
      _asking = true;
      if (!await ref.read(freeNetworkProvider)() && mounted) {
        await askForCity(context, ref);
      }
      _asking = false;
    });
  }

  /// Opens [level]; the map stays with the city it is in.
  void _play(Journey? journey, String level) {
    if (_city != null) _city = journey?.homeFor(level);
    context.go(AppRoutes.level(level));
  }

  Future<void> _claim(Gift gift, String message) async {
    final paid = await ref
        .read(progressRepositoryProvider)
        .claimGift(gift, at: ref.read(clockProvider)());
    if (!paid || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$message +${gift.gold} altın kazandın.'),
          behavior: SnackBarBehavior.floating,
          margin: overTheWayOn,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Kept awake for [_welcome], which waits for the save to be read.
    ref.listen(settingsStreamProvider, (_, _) {});
    // The splash screen has already loaded the catalog.
    final catalog = ref.watch(levelCatalogProvider).value;
    // Levels are played in order, each once: the button opens the first one
    // not yet finished. Null while the saved progress loads.
    final progress = ref.watch(levelProgressProvider).value;
    final next = progress == null || catalog == null
        ? null
        : _nextToPlay(catalog, progress.keys.toSet());
    final allDone =
        progress != null &&
        next == null &&
        (catalog?.worlds.isNotEmpty ?? false);
    _checkReminders(progress?.isNotEmpty ?? false);
    final packs = ref.watch(cityPacksProvider);
    if (progress != null && catalog != null) {
      _checkCities(packs, catalog.leftAfter(progress.keys.toSet()));
    }

    final journey = ref.watch(journeyProvider).value;
    final city = _city ?? journey?.homeFor(next?.level.id);
    // The way on in the city that was picked; once that is finished, the
    // game's.
    final onward = _replayLevel.isEmpty && progress != null && catalog != null
        ? _entryOf(catalog, city?.nextLevel(progress.keys.toSet())) ?? next
        : next;
    final country = _country && journey?.map != null;

    return PopScope(
      // Back from the country's map leads to the city.
      canPop: !country,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && city != null && _entering == null) {
          unawaited(_goTo(city));
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF9DB4BC),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (country && progress != null)
              CountryMapView(
                journey: journey!,
                finished: progress.keys.toSet(),
                entering: _entering,
                onCity: (city) => unawaited(_goTo(city)),
              )
            else if (city != null && progress != null)
              CityMapView(
                key: ValueKey(city.title),
                city: city,
                progress: progress,
                nextLevel: onward?.level.id,
                held: _held,
                covers: [_header, _events, _ways, _onward],
              ),
            IgnorePointer(
              child: FadeTransition(opacity: _clouds, child: const _Clouds()),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (country)
                  _Header(
                    title: journey!.title,
                    line:
                        '${journey.places.where((place) => place.map != null).length}'
                        ' / ${journey.places.length} şehir açık',
                  )
                else
                  _Header(
                    key: _header,
                    title: city?.title,
                    line: city == null
                        ? ''
                        : '${city.doneCount(progress?.keys.toSet() ?? const {})}'
                              ' / ${city.landmarks.length} yer',
                  ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Off the map of the country: the cities lie there.
                      if (!country) _Events(key: _events),
                      const Spacer(),
                      if (!country)
                        Column(
                          key: _ways,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (journey?.map != null)
                              _CountryButton(
                                title: journey!.title,
                                onPressed: () => unawaited(_goTo(null)),
                              ),
                            const _MuseumButton(),
                          ],
                        ),
                    ],
                  ),
                ),
                Center(
                  child: _NextButton(
                    key: _onward,
                    next: onward,
                    place: journey
                        ?.homeFor(onward?.level.id)
                        ?.landmarkOf(onward?.level.id)
                        ?.title,
                    onPlay: () => _play(journey, onward!.level.id),
                    allDone: allDone,
                    packs: packs,
                    onCity: () => unawaited(askForCity(context, ref)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The player's counters and the city's name, over the sky of the map.
class _Header extends ConsumerWidget {
  const _Header({super.key, required this.title, required this.line});

  final String? title;
  final String line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        // Dark behind the words, fading into the map; it lets drags by.
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xE62A1A10),
                    Color(0xB32A1A10),
                    Color(0x002A1A10),
                  ],
                  stops: [0, 0.6, 1],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    StatChip(
                      icon: GameArt.star,
                      value: ref.watch(totalStarsProvider),
                      label: 'Yıldız',
                    ),
                    // The gold opens the store.
                    StatChip(
                      icon: GameArt.coin,
                      value: ref.watch(goldBalanceProvider).value ?? 0,
                      label: 'Altın',
                      onTap: () => context.go(AppRoutes.store),
                    ),
                  ],
                ),
                if (title case final title?)
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          spacing: 10,
                          children: [
                            Text(title, style: gameLettering(28)),
                            Text(
                              line,
                              style: gameLettering(16, color: GameArt.gold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The way out to the country's map.
class _CountryButton extends StatelessWidget {
  const _CountryButton({required this.title, required this.onPressed});

  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: EventButton(
      label: 'Şehirler',
      caption: title,
      onPressed: onPressed,
      picture: ClipOval(
        child: Image.asset(
          'assets/images/maps/turkiye.jpg',
          cacheWidth: 360,
          fit: BoxFit.cover,
          alignment: const Alignment(0, 0.06),
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

/// The way to the museum, with how many of its treasures are whole.
class _MuseumButton extends ConsumerWidget {
  const _MuseumButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treasures = ref.watch(treasuresProvider).value;
    if (treasures == null) return const SizedBox.shrink();
    final finished =
        ref.watch(levelProgressProvider).value?.keys.toSet() ??
        const <String>{};
    final whole = treasures.countComplete(finished);
    return Padding(
      padding: const EdgeInsets.only(top: 6, right: 8),
      child: EventButton(
        label: 'Müze',
        caption: 'Müze $whole/${treasures.all.length}',
        onPressed: () => context.go(AppRoutes.museum),
        picture: Image.asset(
          treasures.stories.first.medallion.picture,
          cacheWidth: 180,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// What is seen while going down through the clouds.
class _Clouds extends StatelessWidget {
  const _Clouds();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        radius: 1.1,
        colors: [Color(0xFFFFFFFF), Color(0xFFE3EAEE), Color(0xFFC9D6DD)],
      ),
    ),
  );
}

/// The events, down the left side over the map.
class _Events extends ConsumerWidget {
  const _Events({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 232),
        child: FittedBox(
          alignment: Alignment.topLeft,
          fit: BoxFit.scaleDown,
          child: Column(
            spacing: 10,
            children: [
              const TreasureRoadButton(),
              _DailyGiftButton(
                claimed: ref.watch(dailyGiftClaimedProvider).value ?? true,
              ),
              const MiniGamesButton(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The way on: one button at the foot of the map, with the level it opens on
/// a small tag. Small, to leave the city in sight.
class _NextButton extends StatelessWidget {
  const _NextButton({
    super.key,
    required this.next,
    required this.place,
    required this.allDone,
    required this.packs,
    required this.onCity,
    required this.onPlay,
  });

  final ({int number, LevelEntry level})? next;

  /// Where the level is played.
  final String? place;
  final bool allDone;

  /// The next city, for when every level is done.
  final CityPacks packs;

  /// Offers that city.
  final VoidCallback onCity;

  /// Opens [next].
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final next = this.next;
    final canDownload =
        allDone &&
        switch (packs.step) {
          PackStep.offered || PackStep.failed || PackStep.noRoom => true,
          PackStep.none || PackStep.downloading || PackStep.ready => false,
        };
    final difficulty = next == null
        ? null
        : LevelDifficulty.forNumber(next.number);
    // A harder next level colours the button.
    final harder =
        difficulty != null && DifficultyBadge.colorOf(difficulty) != null;
    return Padding(
      // Clear of the lit tile that stands over the bar.
      padding: const EdgeInsets.only(bottom: MainTabBar.rise + 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (allDone || next != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xD93A2416),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 3,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (place case final place?)
                      Text(place, style: gameLettering(15)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 7,
                      children: [
                        if (next == null)
                          Text(
                            packs.step == PackStep.none
                                ? 'Yeni yerler yakında'
                                : '${packs.offer!.title}: ${cityLine(packs)}',
                            style: gameLettering(14, color: GameArt.gold),
                          )
                        else ...[
                          Text(
                            'Bölüm ${next.number}',
                            style: gameLettering(14, color: GameArt.gold),
                          ),
                          if (harder)
                            GameIcon(
                              difficulty == LevelDifficulty.hard
                                  ? GameArt.flame
                                  : GameArt.bolt,
                              size: 16,
                            ),
                          Text(next.level.kind.label, style: gameLettering(14)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 3),
          ArtButton(
            key: HomeScreen.playKey,
            label: canDownload
                ? 'Şehri İndir'
                : allDone
                ? 'Oyunlar'
                : 'Oyna',
            height: 52,
            minWidth: 150,
            color: harder ? ArtButtonColor.orange : ArtButtonColor.green,
            onPressed: canDownload
                ? onCity
                : allDone
                ? () => context.go(AppRoutes.games)
                : next == null
                ? null
                : onPlay,
          ),
        ],
      ),
    );
  }
}

/// The daily gift on the home screen: "Al!" while today's gift waits,
/// after that the time until tomorrow's.
class _DailyGiftButton extends ConsumerStatefulWidget {
  const _DailyGiftButton({required this.claimed});

  /// Today's free card was picked.
  final bool claimed;

  @override
  ConsumerState<_DailyGiftButton> createState() => _DailyGiftButtonState();
}

class _DailyGiftButtonState extends ConsumerState<_DailyGiftButton> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // The countdown moves by the minute; at midnight the gift is back.
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      if (widget.claimed && _left() <= Duration.zero) {
        ref.invalidate(dailyGiftClaimedProvider);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Duration _left() {
    final now = ref.read(clockProvider)();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow.difference(now);
  }

  @override
  Widget build(BuildContext context) {
    final left = _left();
    final minutes = math.max(0, (left.inSeconds / 60).ceil());
    return EventButton(
      label: 'Günlük ödül',
      caption: widget.claimed ? '${minutes ~/ 60}s ${minutes % 60}d' : 'Al!',
      waiting: !widget.claimed,
      onPressed: () => showDailyCards(context),
      picture: const FittedBox(child: GameIcon(GameArt.gift, size: 60)),
    );
  }
}

/// A counter with an icon; changes count up or down instead of jumping, so
/// the player sees what they earned or spent.
class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  /// Picture of what is counted.
  final String icon;
  final int value;
  final String label;

  /// Gets more (shown with a "+"); null for a plain counter.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      button: onTap != null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ArtCounter(
          icon: icon,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value.toDouble()),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            builder: (context, shown, _) => Text(
              onTap == null ? '${shown.round()}' : '${shown.round()}  +',
            ),
          ),
        ),
      ),
    );
  }
}
