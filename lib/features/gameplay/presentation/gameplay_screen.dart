import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../economy/domain/prices.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_difficulty.dart';
import '../../level/presentation/difficulty_badge.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../application/game_session_notifier.dart';
import '../application/scene_image_provider.dart';
import '../domain/game_session.dart';
import '../game/hidden_object_game.dart';
import 'widgets/flying_object.dart';
import 'widgets/free_hint_offer.dart';
import 'widgets/hud_controls.dart';
import 'widgets/level_complete_overlay.dart';
import 'widgets/object_tray.dart';
import 'widgets/play_state_overlays.dart';
import 'widgets/scene_view.dart';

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

/// The game itself: scene, HUD and overlays.
class GameplayView extends ConsumerStatefulWidget {
  const GameplayView({
    super.key,
    required this.level,
    required this.sceneImage,
    this.objectSprites = const {},
  });

  final Level level;
  final ui.Image sceneImage;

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

  /// The finished level is being left (maybe after an ad).
  bool _leaving = false;

  /// Found objects flying to the list, in launch order.
  final List<({String id, ui.Image image, Rect from})> _flights = [];

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _sceneKey = GlobalKey();
  final GlobalKey _trayKey = GlobalKey();
  final ScrollController _trayScroll = ScrollController();
  late final Map<String, GlobalKey> _trayKeys = {
    for (final object in widget.level.objects) object.id: GlobalKey(),
  };

  /// How hard this level is, from its place in the game.
  LevelDifficulty get _difficulty =>
      ref.read(levelCatalogProvider).value?.difficultyOf(widget.level.id) ??
      LevelDifficulty.normal;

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
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _trayScroll.dispose();
    super.dispose();
  }

  /// Goes to the level after this one; null after the last level.
  VoidCallback? _nextLevelAction() {
    final next = ref
        .watch(levelCatalogProvider)
        .value
        ?.levelAfter(widget.level.id);
    if (next == null) return null;
    return () =>
        _leaveFinished(() => context.go(AppRoutes.level(next.level.id)));
  }

  /// Leaves a finished level, after a full-screen ad when one is due.
  Future<void> _leaveFinished(VoidCallback go) async {
    if (_leaving) return;
    _leaving = true;
    final policy = ref.read(interstitialPolicyProvider);
    final now = ref.read(clockProvider)();
    if (!ref.read(adsRemovedProvider) && policy.shouldShow(now)) {
      if (await ref.read(adServiceProvider).showInterstitial()) {
        policy.recordShown(ref.read(clockProvider)());
      }
    }
    if (mounted) go();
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

  /// Not enough gold: offers a rewarded ad for the hint instead.
  Future<bool> _freeHintFromAd() async {
    _notifier.pause();
    final watch = await offerFreeHint(context);
    final earned = watch && await ref.read(adServiceProvider).showRewarded();
    if (!mounted) return false;
    _notifier.resume();
    if (watch && !earned) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Şu an reklam yok, biraz sonra tekrar dene.'),
          ),
        );
    }
    return earned;
  }

  void _resume() => _notifier.resume();

  Future<void> _buyHint() async {
    final target = ref.read(gameSessionProvider(_setup)).hintTarget;
    if (target == null || _buyingHint) return;
    setState(() => _buyingHint = true);
    try {
      final paid = await ref
          .read(progressRepositoryProvider)
          .trySpendGold(
            Prices.hint,
            reason: LedgerReason.hint,
            referenceId: widget.level.id,
            at: ref.read(clockProvider)(),
          );
      if (!mounted) return;
      if (!paid && !await _freeHintFromAd()) return;
      if (!mounted) return;
      _notifier.recordHint();
      ref.read(gameFeedbackProvider).hint();
      _game.showHint(target);
    } finally {
      if (mounted) setState(() => _buyingHint = false);
    }
  }

  void _onSessionChanged(GameSession? previous, GameSession next) {
    final justCompleted = next.isComplete && !(previous?.isComplete ?? false);
    if (!justCompleted) return;
    ref.read(gameFeedbackProvider).levelComplete();
    final completedAt = next.completedAt!;
    final number = ref
        .read(levelCatalogProvider)
        .value
        ?.numberOf(widget.level.id);
    if (number != null) {
      ref.read(interstitialPolicyProvider).recordFinished(number);
    }
    setState(() {
      _reward = ref
          .read(progressRepositoryProvider)
          .recordCompletion(
            level: widget.level,
            misses: next.misses,
            elapsed: next.elapsed!,
            completedAt: completedAt,
            difficulty: _difficulty,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(gameSessionProvider(_setup));
    // Keeps settings loaded, so the first sound already honours them.
    ref.watch(gameFeedbackProvider);
    ref.listen(gameSessionProvider(_setup), _onSessionChanged);
    final playing = !session.isOver && !session.isPaused;

    return SafeArea(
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
              child: SceneView(
                key: ObjectKey(_game),
                game: _game,
                acceptTaps: playing,
              ),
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
                onExit: () => _leaveFinished(() => context.pop()),
                onNext: _nextLevelAction(),
                onDoubleGold: _doubleGold,
              )
            else if (session.isPaused)
              PauseOverlay(onResume: _resume, onExit: () => context.pop()),
          ],
        ),
      ),
    );
    // The panel under the scene: a strip with the buttons, the count and the
    // score, then the list. Nothing sits over the picture but the hint
    // button, on the panel's top edge at the far right, so the scene can
    // fill the screen from side to side.
    final panel = _WoodStrip(
      accent: accent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _panelStrip,
            child: Padding(
              // Leaves room on the right for the hint button.
              padding: const EdgeInsets.only(left: 8, right: 84),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    spacing: 8,
                    children: [
                      const _HudBackButton(),
                      HudIconButton(
                        size: _stripButton,
                        icon: GameArt.pause,
                        tooltip: 'Duraklat',
                        onPressed: playing ? _notifier.pause : null,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${session.foundCount} / ${session.targets.length}',
                        style: embossedLettering(18, edge: woodEdge),
                      ),
                      DifficultyBadge(difficulty: difficulty),
                      ScorePill(score: session.score),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ObjectTray(
            key: _trayKey,
            session: session,
            pending: {for (final flight in _flights) flight.id},
            itemKeys: _trayKeys,
            controller: _trayScroll,
          ),
        ],
      ),
    );
    final stopped = session.isComplete || session.isPaused;
    return Stack(
      children: [
        Column(children: [scene, panel]),
        if (!stopped)
          Positioned(
            right: 12,
            bottom: ObjectTray.height + _panelStrip - HintButton.size / 2 - 4,
            child: HintButton(
              cost: Prices.hint,
              onPressed: playing && !_buyingHint ? _buyHint : null,
            ),
          ),
      ],
    );
  }
}

/// Height of the strip over the list: the buttons, count and score.
const double _panelStrip = 52;

/// Size of the round buttons in that strip.
const double _stripButton = 44;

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

/// Width of the coloured frame round a harder level's scene.
const double _frameWidth = 4;

class _HudBackButton extends StatelessWidget {
  const _HudBackButton();

  @override
  Widget build(BuildContext context) {
    return const ArtBackButton(size: _stripButton);
  }
}
