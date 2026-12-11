import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../audio/application/game_feedback.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../economy/domain/prices.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../application/game_session_notifier.dart';
import '../application/scene_image_provider.dart';
import '../domain/game_mode.dart';
import '../domain/game_session.dart';
import '../game/hidden_object_game.dart';
import 'widgets/hud_controls.dart';
import 'widgets/level_complete_overlay.dart';
import 'widgets/object_tray.dart';
import 'widgets/play_state_overlays.dart';
import 'widgets/scene_view.dart';

/// Loads a level and its scene image, then shows the game.
class GameplayScreen extends ConsumerWidget {
  const GameplayScreen({
    super.key,
    required this.levelId,
    this.mode = GameMode.classic,
  });

  final String levelId;
  final GameMode mode;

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
            data: (image) =>
                GameplayView(level: level, sceneImage: image, mode: mode),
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
    this.mode = GameMode.classic,
  });

  final Level level;
  final ui.Image sceneImage;
  final GameMode mode;

  @override
  ConsumerState<GameplayView> createState() => _GameplayViewState();
}

class _GameplayViewState extends ConsumerState<GameplayView> {
  late final GameSetup _setup = (level: widget.level, mode: widget.mode);
  late HiddenObjectGame _game = _createGame();
  late final AppLifecycleListener _lifecycle;

  /// Saving the result and paying the reward; set when the level ends.
  Future<LevelReward>? _reward;

  /// A hint purchase is in flight; blocks double taps on the button.
  bool _buyingHint = false;

  /// Whether the story intro has been read in this visit.
  bool _introDone = false;

  LevelStory? get _story =>
      widget.mode == GameMode.story ? widget.level.story : null;

  GameSessionNotifier get _notifier =>
      ref.read(gameSessionProvider(_setup).notifier);

  HiddenObjectGame _createGame() => HiddenObjectGame(
    level: widget.level,
    sceneImage: widget.sceneImage,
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

  @override
  void initState() {
    super.initState();
    // Leaving the app pauses the game, so the clock never runs unseen.
    _lifecycle = AppLifecycleListener(onHide: () => _notifier.pause());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _restart() {
    ref.invalidate(gameSessionProvider(_setup));
    // A fresh game drops every marker and resets the camera.
    setState(() {
      _game = _createGame();
      _reward = null;
    });
  }

  void _resume() {
    setState(() => _introDone = true);
    _notifier.resume();
  }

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
      if (!paid) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('İpucu için ${Prices.hint} altın gerekiyor.'),
            ),
          );
        return;
      }
      _notifier.recordHint();
      ref.read(gameFeedbackProvider).hint();
      _game.showHint(target);
    } finally {
      if (mounted) setState(() => _buyingHint = false);
    }
  }

  void _onSessionChanged(GameSession? previous, GameSession next) {
    if (next.isTimeUp && !(previous?.isTimeUp ?? false)) {
      ref.read(gameFeedbackProvider).timeUp();
    }
    final justCompleted = next.isComplete && !(previous?.isComplete ?? false);
    if (!justCompleted) return;
    ref.read(gameFeedbackProvider).levelComplete();
    final completedAt = next.completedAt!;
    setState(() {
      _reward = ref
          .read(progressRepositoryProvider)
          .recordCompletion(
            level: widget.level,
            misses: next.misses,
            elapsed: next.elapsed!,
            completedAt: completedAt,
            timeLeft: next.timeLeftAt(completedAt),
            timeLimit: next.timeLimit,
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
    final story = _story;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                SceneView(
                  key: ObjectKey(_game),
                  game: _game,
                  acceptTaps: playing,
                ),
                const Positioned(top: 8, left: 8, child: _HudBackButton()),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    spacing: 8,
                    children: [
                      if (session.timeLimit != null && !session.isComplete)
                        CountdownBadge(setup: _setup),
                      HudPill(
                        child: Text(
                          '${session.foundCount} / ${session.targets.length}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (session.isComplete)
                  LevelCompleteOverlay(
                    misses: session.misses,
                    elapsed: session.elapsed!,
                    reward: _reward,
                    outro: story?.outro,
                    onReplay: _restart,
                    onExit: () => context.pop(),
                  )
                else if (session.isTimeUp)
                  TimeUpOverlay(
                    found: session.foundCount,
                    total: session.targets.length,
                    onRetry: _restart,
                    onExit: () => context.pop(),
                  )
                else if (session.isPaused)
                  PauseOverlay(
                    storyIntro: _introDone ? null : story?.intro,
                    onResume: _resume,
                    onExit: () => context.pop(),
                  ),
              ],
            ),
          ),
          // Tools sit beside the list, not over the scene, so they never
          // hide an object.
          Material(
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: Row(
              children: [
                const SizedBox(width: 8),
                HintButton(
                  cost: Prices.hint,
                  onPressed: playing && !_buyingHint ? _buyHint : null,
                ),
                Expanded(
                  child: ObjectTray(session: session, useClues: story != null),
                ),
                HudIconButton(
                  icon: Icons.pause,
                  tooltip: 'Duraklat',
                  onPressed: playing ? _notifier.pause : null,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HudBackButton extends StatelessWidget {
  const _HudBackButton();

  @override
  Widget build(BuildContext context) {
    return BackButton(
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface
            .withValues(alpha: 0.7),
      ),
    );
  }
}
