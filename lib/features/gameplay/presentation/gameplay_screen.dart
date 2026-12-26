import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../audio/domain/sound.dart';
import '../../audio/presentation/play_music.dart';
import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../journey/application/journey_providers.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_difficulty.dart';
import '../../level/presentation/difficulty_badge.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../../treasure_road/application/treasure_road_providers.dart';
import '../../treasure_road/presentation/chest_opening.dart';
import '../application/game_session_notifier.dart';
import '../application/scene_image_provider.dart';
import '../domain/game_session.dart';
import '../domain/scene_hit_tester.dart';
import '../game/hidden_object_game.dart';
import 'widgets/flying_object.dart';
import 'widgets/hint_buying.dart';
import 'widgets/hint_nudge.dart';
import 'widgets/hint_spotlight.dart';
import 'widgets/hud_controls.dart';
import 'widgets/level_complete_overlay.dart';
import 'widgets/lives_hearts.dart';
import 'widgets/object_tray.dart';
import 'widgets/out_of_lives_overlay.dart';
import 'widgets/play_state_overlays.dart';
import 'widgets/scene_view.dart';
import 'widgets/search_ring.dart';

/// Loads a level and its scene image, then shows the game.
class GameplayScreen extends ConsumerWidget {
  const GameplayScreen({super.key, required this.levelId});

  final String levelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(levelProvider(levelId));

    return Scaffold(
      body: AsyncValueView<Level>(
        value: level,
        onRetry: () => ref.invalidate(levelProvider(levelId)),
        data: (level) {
          final asset = level.scene.asset;
          return AsyncValueView<ui.Image>(
            value: ref.watch(sceneImageProvider(asset)),
            onRetry: () => ref.invalidate(sceneImageProvider(asset)),
            data: (image) => AsyncValueView<Map<String, ui.Image>>(
              value: ref.watch(objectSpritesProvider(level)),
              onRetry: () => ref.invalidate(objectSpritesProvider(level)),
              data: (sprites) => GameplayView(
                level: level,
                sceneImage: image,
                objectSprites: sprites,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A play outside the levels of the game, such as the daily puzzle: it
/// pays its own reward, never moves the treasure road, and has no next
/// level.
class SpecialPlay {
  const SpecialPlay({
    required this.route,
    required this.finish,
    this.exitLabel = 'Haritaya Dön',
  });

  /// Where playing again starts.
  final String route;

  /// Pays the reward of a finish.
  final Future<LevelReward> Function(GameSession session) finish;

  /// The button that leaves.
  final String exitLabel;
}

/// The game itself: scene, HUD and overlays.
class GameplayView extends ConsumerStatefulWidget {
  const GameplayView({
    super.key,
    required this.level,
    required this.sceneImage,
    this.objectSprites = const {},
    this.special,
  });

  final Level level;
  final ui.Image sceneImage;

  /// Set for a play outside the game's levels.
  final SpecialPlay? special;

  /// Decoded object layers, by object id (see [HiddenObjectGame]).
  final Map<String, ui.Image> objectSprites;

  @override
  ConsumerState<GameplayView> createState() => _GameplayViewState();
}

class _GameplayViewState extends ConsumerState<GameplayView> {
  Level get _setup => widget.level;
  late final HiddenObjectGame _game = _createGame();
  late final AppLifecycleListener _lifecycle;

  /// Saving the result and paying the reward; set when the level ends.
  Future<LevelReward>? _reward;

  /// A hint purchase is in flight; blocks double taps on the button.
  bool _buyingHint = false;

  /// The object last paid for with a hint. Asking again while it is still
  /// hidden shows it again for free.
  String? _paidHintId;

  /// The magnifier over a hinted object, while it shows.
  ({Key key, String id, ScenePoint center, double reach})? _spotlight;

  /// Offers a hint to a player who has found nothing for a while.
  final HintNudgeRules _nudge = HintNudgeRules();
  Timer? _nudgeTimer;

  /// A second of play went by: the hint offer may come or go. Only time
  /// spent searching counts, not windows, the tour or a shown hint.
  void _nudgeTick() {
    final session = ref.read(gameSessionProvider(_setup));
    final searching =
        !session.isOver &&
        !session.isPaused &&
        !_introducing &&
        !_buyingHint &&
        _spotlight == null &&
        !_game.touring.value;
    if (searching && _nudge.tick() && mounted) setState(() {});
  }

  /// The finished level is being left (maybe after an ad).
  bool _leaving = false;

  /// Found objects flying to the list, in launch order.
  final List<({String id, ui.Image image, Rect from})> _flights = [];

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _sceneKey = GlobalKey();

  /// Wraps the live scene, so a still of it can be taken.
  final GlobalKey _sceneBoundaryKey = GlobalKey();

  /// A still of the scene, shown in its place once the level is complete:
  /// drawing the live scene under the celebration on every frame made it
  /// stutter.
  ui.Image? _sceneStill;
  Timer? _stillTimer;
  final GlobalKey _trayKey = GlobalKey();
  final ScrollController _trayScroll = ScrollController();
  late final Map<String, GlobalKey> _trayKeys = {
    for (final object in widget.level.objects) object.id: GlobalKey(),
  };

  /// How hard this level is, from its place in the game.
  LevelDifficulty get _difficulty =>
      ref.read(levelCatalogProvider).value?.difficultyOf(widget.level.id) ??
      LevelDifficulty.normal;

  /// The card telling about the place, or how a Zorlu or Usta level is
  /// played, is up; the game waits. These two are told by their shorter
  /// time, as the catalog may not be loaded yet.
  late bool _introducing = _story != null || _hurried;

  bool get _hurried =>
      (widget.level.searchSeconds ?? LevelDifficulty.normal.searchSeconds) <
      LevelDifficulty.normal.searchSeconds;

  /// What the level tells about its place; a special play has its own card.
  LevelStory? get _story => widget.special == null ? widget.level.story : null;

  Widget _buildIntro() {
    if (_story case final story?) {
      return StoryIntroOverlay(
        title: widget.level.title,
        intro: story.intro,
        era: story.era,
        builder: story.builder,
        rule: _hurried
            ? SearchIntroOverlay.ruleFor(widget.level.searchSeconds!)
            : null,
        onStart: _startPlay,
      );
    }
    return SearchIntroOverlay(
      difficulty: _difficulty,
      seconds: widget.level.searchSeconds!,
      onStart: _startPlay,
    );
  }

  /// Time left to find something before a life goes, for [SearchRing].
  late final ValueNotifier<Duration> _searchLeft = ValueNotifier(
    Duration(seconds: widget.level.searchSeconds ?? 0),
  );

  void _startPlay() {
    setState(() => _introducing = false);
    _notifier.resume();
  }

  /// Checks the clocks of a timed play, and redraws their seconds.
  Timer? _clock;

  /// Seconds last shown on the clock.
  int? _secondsShown;

  void _tick() {
    if (ref.read(gameSessionProvider(_setup)).isOver) return;
    _notifier.expire();
    final session = ref.read(gameSessionProvider(_setup));
    final now = ref.read(clockProvider)();
    if (session.searchLeftAt(now) case final left?) {
      _searchLeft.value = left;
      _warnOfSearchEnd((left.inMilliseconds / 1000).ceil());
    }
    final left = session.timeLeftAt(now);
    final seconds = left == null ? null : (left.inMilliseconds / 1000).ceil();
    if (seconds != _secondsShown && mounted) {
      setState(() => _secondsShown = seconds);
    }
  }

  int? _searchSecondsLeft;

  /// Heard and felt once as the ring turns red, then at each of the last
  /// three seconds; a find or a lost life starts it all again.
  void _warnOfSearchEnd(int seconds) {
    final before = _searchSecondsLeft;
    _searchSecondsLeft = seconds;
    if (before == null || seconds >= before || seconds == 0) return;
    final feedback = ref.read(gameFeedbackProvider);
    if (seconds <= 3) {
      feedback.lastSeconds();
    } else if (seconds <= SearchRing.warnFrom && before > SearchRing.warnFrom) {
      feedback.hurry();
    }
  }

  GameSessionNotifier get _notifier =>
      ref.read(gameSessionProvider(_setup).notifier);

  HiddenObjectGame _createGame() => HiddenObjectGame(
    level: widget.level,
    sceneImage: widget.sceneImage,
    objectSprites: widget.objectSprites,
    onObjectCollected: _launch,
    onSceneTap: (point, {required tolerance}) {
      final outcome = _notifier.tap(point, tolerance: tolerance);
      final feedback = ref.read(gameFeedbackProvider);
      // Finding the hinted object closes its magnifier.
      if (outcome case ObjectFound(:final object)
          when object.id == _spotlight?.id) {
        _closeSpotlight();
      }
      switch (outcome) {
        // The last find is celebrated by the level-complete sound instead.
        case ObjectFound(completesLevel: false):
          feedback.found();
        case Miss():
          feedback.missed();
        case ObjectFound() || AlreadyFound() || SessionOver():
          break;
      }
      return outcome;
    },
  );

  /// The rect of [key]'s box in the stack's coordinates, if laid out.
  Rect? _rectInStack(GlobalKey key, [Rect? local]) {
    final box = key.currentContext?.findRenderObject();
    final stack = _stackKey.currentContext?.findRenderObject();
    if (box is! RenderBox || stack is! RenderBox) return null;
    if (!box.attached || !box.hasSize) return null;
    final rect = local ?? Offset.zero & box.size;
    return Rect.fromPoints(
      stack.globalToLocal(box.localToGlobal(rect.topLeft)),
      stack.globalToLocal(box.localToGlobal(rect.bottomRight)),
    );
  }

  /// Sends a found object, lifted out of the scene, to its card.
  void _launch(String id, ui.Image image, Rect sceneRect) {
    final from = _rectInStack(_sceneKey, sceneRect);
    if (from == null) return;
    final card = _trayKeys[id]?.currentContext;
    if (card != null) {
      Scrollable.ensureVisible(
        card,
        alignment: 0.5,
        duration: const Duration(milliseconds: 300),
      );
    }
    setState(() => _flights.add((id: id, image: image, from: from)));
  }

  /// Ticks the card off; once nothing is in the air, the list goes back to
  /// its start, where the objects still to find are.
  void _landed(({String id, ui.Image image, Rect from}) flight) {
    setState(() => _flights.remove(flight));
    if (_flights.isEmpty && _trayScroll.hasClients) {
      _trayScroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  /// Where the object [id] lands: its card, kept within the visible list;
  /// the middle of the list if the card is not built.
  Rect _landingFor(String id) {
    final tray = _rectInStack(_trayKey) ?? Rect.zero;
    final card = _trayKeys[id];
    final rect = card == null ? null : _rectInStack(card);
    if (rect == null) {
      return Rect.fromCenter(
        center: tray.center,
        width: tray.height,
        height: tray.height,
      );
    }
    final dx = rect.center.dx.clamp(tray.left, tray.right) - rect.center.dx;
    return rect.shift(Offset(dx, 0));
  }

  @override
  void initState() {
    super.initState();
    // Leaving the app pauses the game, so the clock never runs unseen.
    _lifecycle = AppLifecycleListener(onHide: () => _notifier.pause());
    if (_introducing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _introducing) _notifier.pause();
      });
    }
    if (widget.special == null) {
      _nudgeTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _nudgeTick(),
      );
    }
    if (_setup.timeLimitSeconds != null || _setup.searchSeconds != null) {
      _clock = Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => _tick(),
      );
    }
  }

  @override
  void dispose() {
    _stillTimer?.cancel();
    _chestTimer?.cancel();
    _clock?.cancel();
    _nudgeTimer?.cancel();
    _searchLeft.dispose();
    _sceneStill?.dispose();
    _lifecycle.dispose();
    _trayScroll.dispose();
    super.dispose();
  }

  /// What the end of this level says about the one after it; null when that
  /// one tells no story, or is not loaded yet.
  NextStop? _nextStop() {
    if (widget.special != null) return null;
    final catalog = ref.watch(levelCatalogProvider).value;
    if (catalog?.numberOf(widget.level.id) == null) return null;
    final next = catalog!.levelAfter(widget.level.id);
    if (next == null) return _comingStop();
    final level = ref.watch(levelProvider(next.level.id)).value;
    final teaser = level?.story?.teaser;
    if (level == null || teaser == null) return null;
    return (era: level.story?.era, teaser: teaser, scene: level.scene.asset);
  }

  /// After the last level of the journey: what the game will bring next.
  NextStop? _comingStop() {
    if (_story == null) return null;
    final journey = ref.watch(journeyProvider).value;
    final map = journey?.homeFor(widget.level.id)?.map;
    if (journey?.coming == null || map == null) return null;
    return (era: 'Yakında', teaser: journey!.coming!, scene: map.picture);
  }

  /// Goes to the level after this one; null after the last level, and to or
  /// from a place on the map: the map then shows the way it has opened.
  VoidCallback? _nextLevelAction() {
    if (widget.special != null || _story != null || _nextStop() != null) {
      return null;
    }
    final next = ref
        .watch(levelCatalogProvider)
        .value
        ?.levelAfter(widget.level.id);
    if (next == null) return null;
    return () =>
        _leaveFinished(() => context.go(AppRoutes.level(next.level.id)));
  }

  /// The step along the treasure road this level's finish takes.
  Future<void>? _roadStep;

  /// The chest this finish reached, opened and collected; once.
  Future<void>? _chest;

  /// Opens that chest once the result has been seen.
  Timer? _chestTimer;

  /// How long the result window plays (stars, gold) before a chest the
  /// finish reached opens over it.
  static const Duration _chestDelay = Duration(milliseconds: 3200);

  Future<void> _openReachedChest() => _chest ??= _showReachedChest();

  Future<void> _showReachedChest() async {
    await _roadStep;
    final ready =
        (await ref.read(treasureRoadRepositoryProvider).watch().first).ready;
    if (ready.isEmpty || !mounted) return;
    await showChestOpening(context, chest: ready.first, autoOpen: true);
  }

  /// Leaves a finished level, after a full-screen ad when one is due, and
  /// after the chest the finish reached, if the player leaves before it
  /// opened.
  Future<void> _leaveFinished(VoidCallback go) async {
    if (_leaving) return;
    _leaving = true;
    if (widget.special == null) await _openReachedChest();
    final policy = ref.read(interstitialPolicyProvider);
    final now = ref.read(clockProvider)();
    if (!ref.read(adsRemovedProvider) && policy.shouldShow(now)) {
      if (await ref.read(adServiceProvider).showInterstitial()) {
        policy.recordShown(ref.read(clockProvider)());
      }
    }
    if (mounted) go();
  }

  /// Plays the level again from the start: a fresh screen and a fresh
  /// session (the session outlives a screen that is replaced by another
  /// one of the same level).
  void _retry() {
    _giveUp();
    ref.invalidate(gameSessionProvider(_setup));
    context.pushReplacement(
      widget.special?.route ?? AppRoutes.level(widget.level.id),
    );
  }

  /// Out of lives and not going on: back to the last chest on the road.
  void _giveUp() {
    if (widget.special != null) return;
    if (ref.read(gameSessionProvider(_setup)).isOutOfLives) {
      unawaited(ref.read(treasureRoadRepositoryProvider).fall());
    }
  }

  /// A life was already won back with an ad in this play: once is enough.
  bool _revived = false;

  /// Shows a rewarded ad; once watched, the play goes on with one more
  /// life. Completes with whether it did.
  Future<bool> _extraLife() async {
    if (!await ref.read(adServiceProvider).showRewarded()) return false;
    if (!mounted) return false;
    setState(() => _revived = true);
    _notifier.extraLife();
    return true;
  }

  /// Shows a rewarded ad; once watched, pays [gold] again for this play.
  Future<bool> _doubleGold(int gold) async {
    if (!await ref.read(adServiceProvider).showRewarded()) return false;
    final completedAt = ref.read(gameSessionProvider(_setup)).completedAt;
    await ref
        .read(progressRepositoryProvider)
        .claimGift(
          Gift(
            reason: LedgerReason.adReward,
            referenceId:
                'double:${widget.level.id}@'
                '${completedAt?.toIso8601String()}',
            gold: gold,
          ),
          at: ref.read(clockProvider)(),
        );
    return true;
  }

  /// Out of hints: the shop, with the play paused meanwhile.
  Future<bool> _getHint() async {
    _notifier.pause();
    try {
      return await getHintFromShop(context, ref, referenceId: widget.level.id);
    } finally {
      if (mounted) _notifier.resume();
    }
  }

  void _resume() => _notifier.resume();

  Future<void> _buyHint() async {
    final target = ref.read(gameSessionProvider(_setup)).hintTarget;
    if (target == null || _buyingHint) return;
    if (_nudge.progress()) setState(() {});
    // Already paid for and still hidden: shown again, free.
    if (target.id == _paidHintId) {
      _showHint(target);
      return;
    }
    setState(() => _buyingHint = true);
    try {
      final wallet = ref.read(progressRepositoryProvider);
      final now = ref.read(clockProvider)();
      // A hint held first; with none, the window offering more.
      final held = await wallet.trySpendFreeHint(
        referenceId: widget.level.id,
        at: now,
      );
      if (!mounted) return;
      if (!held && !await _getHint()) return;
      if (!mounted) return;
      _notifier.recordHint();
      _paidHintId = target.id;
      _showHint(target);
    } finally {
      if (mounted) setState(() => _buyingHint = false);
    }
  }

  /// Closes the magnifier; the camera goes back to the view before it.
  void _closeSpotlight() {
    setState(() => _spotlight = null);
    _game.endHint();
  }

  /// Takes the camera to [target] and opens the magnifier over it.
  void _showHint(HiddenObject target) {
    ref.read(gameFeedbackProvider).hint();
    // The ring comes as the magnifier fades.
    final spot = _game.showHint(
      target,
      ringDelay: HintSpotlight.defaultDuration.inMilliseconds / 1000 * 0.8,
    );
    setState(
      () => _spotlight = (
        key: UniqueKey(),
        id: target.id,
        center: spot.center,
        reach: spot.reach,
      ),
    );
  }

  void _onSessionChanged(GameSession? previous, GameSession next) {
    if (next.foundCount != (previous?.foundCount ?? 0) && _nudge.progress()) {
      setState(() {});
    }
    if (next.isOver && !(previous?.isOver ?? false)) {
      // The camera stops looking round; the play is over.
      _game.stopTour();
      if (_spotlight != null) _closeSpotlight();
    }
    // Under the pause and out-of-lives windows nothing in the scene needs
    // to move: the game loop rests, and starts again when play goes on.
    final held = next.isPaused || next.isOutOfLives;
    final wasHeld =
        (previous?.isPaused ?? false) || (previous?.isOutOfLives ?? false);
    if (held && !wasHeld) {
      _game.pauseEngine();
    } else if (!held && wasHeld && !next.isComplete) {
      _game.resumeEngine();
    }
    // A life went because nothing was found in time.
    if (next.lapses > (previous?.lapses ?? 0)) {
      ref.read(gameFeedbackProvider).missed();
    }
    if (next.isTimeUp && !(previous?.isTimeUp ?? false)) {
      ref.read(gameFeedbackProvider).timeUp();
    }
    final justCompleted = next.isComplete && !(previous?.isComplete ?? false);
    if (!justCompleted) return;
    // Once the last find's sparkle has mostly played, under the darkening
    // backdrop.
    _stillTimer = Timer(_stillDelay, _freezeScene);
    ref.read(gameFeedbackProvider).levelComplete();
    if (widget.special case final special?) {
      final reward = special.finish(next);
      setState(() {
        _reward = reward;
      });
      return;
    }
    final completedAt = next.completedAt!;
    final number = ref
        .read(levelCatalogProvider)
        .value
        ?.numberOf(widget.level.id);
    if (number != null) {
      ref.read(interstitialPolicyProvider).recordFinished(number);
    }
    // One step along the treasure road; a chest it reaches opens once the
    // result has been seen.
    _roadStep = ref.read(treasureRoadRepositoryProvider).advance();
    _chestTimer = Timer(_chestDelay, () {
      if (mounted && !_leaving) unawaited(_openReachedChest());
    });
    setState(() {
      _reward = ref
          .read(progressRepositoryProvider)
          .recordCompletion(
            level: widget.level,
            misses: next.misses,
            score: next.score,
            elapsed: next.elapsed!,
            completedAt: completedAt,
            difficulty: _difficulty,
          );
    });
  }

  /// How long after the last find the scene is swapped for a still.
  static const Duration _stillDelay = Duration(milliseconds: 400);

  /// Swaps the live scene for a still at half resolution and stops the
  /// game loop: nothing moves in it any more.
  void _freezeScene() {
    final boundary = _sceneBoundaryKey.currentContext?.findRenderObject();
    if (!mounted || boundary is! RenderRepaintBoundary) return;
    final ratio = MediaQuery.devicePixelRatioOf(context) / 2;
    final still = boundary.toImageSync(pixelRatio: ratio);
    _game.pauseEngine();
    setState(() => _sceneStill = still);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(gameSessionProvider(_setup));
    // Keeps settings loaded, so the first sound already honours them.
    ref.watch(gameFeedbackProvider);
    ref.listen(gameSessionProvider(_setup), _onSessionChanged);
    final playing = !session.isOver && !session.isPaused;

    return PlayMusic(
      music: Music.search,
      child: SafeArea(
        child: Stack(
          key: _stackKey,
          fit: StackFit.expand,
          children: [
            _buildPlayArea(context, session, playing),
            for (final flight in _flights)
              FlyingObject(
                key: ObjectKey(flight),
                image: flight.image,
                from: flight.from,
                to: () => _landingFor(flight.id),
                onLanded: () => _landed(flight),
              ),
          ],
        ),
      ),
    );
  }

  /// The bar over the scene: the pause button and how many are found on
  /// the left, the lives and the level's difficulty in the middle, the
  /// score on the right.
  Widget _buildTopBar(
    GameSession session,
    LevelDifficulty difficulty,
    Color? accent,
    bool playing,
  ) {
    return _WoodStrip(
      accent: accent,
      child: SizedBox(
        height: _topBar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          // Three parts that share the width; on a narrow screen each
          // shrinks within its share instead of running into the next.
          child: Row(
            spacing: 8,
            children: [
              HudIconButton(
                size: _topButton,
                icon: GameArt.pause,
                tooltip: 'Duraklat',
                onPressed: playing ? _notifier.pause : null,
              ),
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${session.foundCount} / ${session.targets.length}',
                    style: embossedLettering(20, edge: woodEdge),
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      if (session.livesLeft case final left?)
                        LivesHearts(left: left, total: session.lives!),
                      if (session.searchLimit case final limit?)
                        SearchRing(left: _searchLeft, limit: limit),
                      if (session.timeLimit != null)
                        _ClockPill(
                          seconds:
                              _secondsShown ?? session.timeLimit!.inSeconds,
                        )
                      else
                        DifficultyBadge(difficulty: difficulty),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: ScorePill(score: session.score),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayArea(
    BuildContext context,
    GameSession session,
    bool playing,
  ) {
    final difficulty =
        ref.watch(levelCatalogProvider).value?.difficultyOf(widget.level.id) ??
        LevelDifficulty.normal;
    // A harder level shows it all through the play: a frame round the
    // scene, a tag over it and a tinted panel, all in its colour.
    final accent = DifficultyBadge.colorOf(difficulty);
    // Clipped, so a zoomed or panned picture never draws over the bar.
    final scene = Expanded(
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            KeyedSubtree(
              key: _sceneKey,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Kept in the tree, only no longer painted, once the
                  // still takes its place.
                  Offstage(
                    offstage: _sceneStill != null,
                    child: RepaintBoundary(
                      key: _sceneBoundaryKey,
                      child: SceneView(
                        key: ObjectKey(_game),
                        game: _game,
                        acceptTaps: playing,
                      ),
                    ),
                  ),
                  if (_sceneStill case final still?)
                    RawImage(
                      image: still,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.low,
                    ),
                ],
              ),
            ),
            if (_spotlight case final spot? when playing)
              HintSpotlight(
                key: spot.key,
                focus: () => _game.screenOf(spot.center),
                // Round the object with some room, and never smaller than
                // a fingertip or wider than a third of a phone screen.
                radius: () => (spot.reach * _game.zoom * 1.35).clamp(48, 120),
                onDone: _closeSpotlight,
              ),
            if (accent != null) ...[
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: accent, width: _frameWidth),
                  ),
                ),
              ),
            ],
            if (session.isComplete)
              LevelCompleteOverlay(
                score: session.score,
                bestCombo: session.bestCombo,
                misses: session.misses,
                elapsed: session.elapsed!,
                reward: _reward,
                story: _story,
                nextStop: _nextStop(),
                onExit: () => _leaveFinished(() => context.pop()),
                onNext: _nextLevelAction(),
                onDoubleGold: _doubleGold,
                exitLabel: widget.special?.exitLabel ?? 'Haritaya Dön',
              )
            else if (session.isTimeUp)
              TimeUpOverlay(
                onRetry: _retry,
                onExit: () => context.pop(),
                exitLabel: widget.special?.exitLabel ?? 'Haritaya Dön',
              )
            else if (session.isOutOfLives)
              OutOfLivesOverlay(
                onRetry: _retry,
                onExit: () {
                  _giveUp();
                  context.pop();
                },
                onExtraLife: _revived ? null : _extraLife,
                roadAtStake: widget.special != null
                    ? 0
                    : ref.watch(roadStateProvider).value?.atStake ?? 0,
              )
            else if (_introducing)
              _buildIntro()
            // Paused for the hint window: the window shows, not the pause card.
            else if (session.isPaused && !_buyingHint)
              PauseOverlay(onResume: _resume, onExit: () => context.pop()),
          ],
        ),
      ),
    );
    // The panel under the scene, apart from it, the list the whole width.
    // The small view buttons and the hint stand centred on its rim: their
    // upper half in the gap over the panel, the lower half in room left
    // over the list. They hide neither the scene nor the list.
    final panel = TrayPanel(
      accent: accent,
      topRoom: _listRoom,
      child: ObjectTray(
        key: _trayKey,
        session: session,
        pending: {for (final flight in _flights) flight.id},
        itemKeys: _trayKeys,
        controller: _trayScroll,
      ),
    );
    final stopped = session.isOver || session.isPaused;
    return Stack(
      children: [
        Column(
          children: [
            _buildTopBar(session, difficulty, accent, playing),
            scene,
            const SizedBox(
              height: _sceneGap,
              width: double.infinity,
              child: ColoredBox(color: Color(0xFF24140A)),
            ),
            panel,
          ],
        ),
        // The buttons' middles on the rim's middle: the hint in the
        // middle, under the scene, the tour at one side; at the other, only
        // while the player has zoomed in, the way back to the whole scene.
        if (!stopped)
          Positioned(
            left: 0,
            right: 0,
            bottom: _panelHeight - _hintSize / 2 - 1.5,
            child: Center(
              heightFactor: 1,
              child: Pulse(
                active: _nudge.showing,
                child: HintButton(
                  hints: ref.watch(freeHintsProvider).value ?? 0,
                  size: _hintSize,
                  onPressed: playing && !_buyingHint ? _buyHint : null,
                ),
              ),
            ),
          ),
        if (!stopped && _nudge.showing)
          Positioned(
            left: 0,
            right: 0,
            bottom: _panelHeight + _hintSize / 2 + 14,
            child: Center(child: HintNudgeBubble(onTap: _buyHint)),
          ),
        if (!stopped)
          Positioned(
            left: 12,
            bottom: _panelHeight - _tourSize / 2 - 1.5,
            child: ValueListenableBuilder(
              valueListenable: _game.zoomedIn,
              builder: (context, zoomedIn, _) => WholeSceneButton(
                visible: zoomedIn,
                size: _tourSize,
                onPressed: playing ? _game.showWholeScene : null,
              ),
            ),
          ),
        if (!stopped)
          Positioned(
            right: 12,
            bottom: _panelHeight - _tourSize / 2 - 1.5,
            child: ValueListenableBuilder(
              valueListenable: _game.touring,
              builder: (context, touring, _) => TourButton(
                touring: touring,
                size: _tourSize,
                onPressed: playing ? _game.toggleTour : null,
              ),
            ),
          ),
      ],
    );
  }
}

/// The seconds left of a timed play; red in the last ones.
class _ClockPill extends StatelessWidget {
  const _ClockPill({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final late = seconds <= 15;
    final text =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Semantics(
      label: 'Kalan süre $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: late ? const Color(0xFFC62828) : const Color(0x66000000),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFD66B), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            const Icon(Icons.timer_outlined, color: Colors.white, size: 18),
            Text(text, style: embossedLettering(18, edge: woodEdge)),
          ],
        ),
      ),
    );
  }
}

/// The hint and tour buttons standing on the panel's rim.
const double _hintSize = 52;
const double _tourSize = 38;

/// The gap between the scene and the panel: the buttons' upper half, so
/// they never lie over the scene.
const double _sceneGap = _hintSize / 2 + 2;

/// Room between the rim and the list for the buttons' lower half.
const double _listRoom = 14;

/// The whole panel: rim, room, list.
const double _panelHeight = 4 + _listRoom + ObjectTray.height;

/// A strip of the wooden panel art, darkened so light things on it stand
/// out, and tinted in a harder level's colour.
class _WoodStrip extends StatelessWidget {
  const _WoodStrip({required this.child, this.accent});

  final Widget child;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final accent = this.accent;
    return Material(
      color: const Color(0xFF4A2F1B),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              GameArt.wood,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          const Positioned.fill(child: ColoredBox(color: Color(0x59000000))),
          if (accent != null)
            Positioned.fill(
              child: ColoredBox(color: accent.withValues(alpha: 0.18)),
            ),
          child,
        ],
      ),
    );
  }
}

/// Height of the bar over the scene: the count, the difficulty and the
/// score.
const double _topBar = 46;

/// Size of the round buttons in the bar over the scene.
const double _topButton = 38;

/// Width of the coloured frame round a harder level's scene.
const double _frameWidth = 4;
