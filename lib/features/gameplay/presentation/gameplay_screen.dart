import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../application/game_session_notifier.dart';
import '../application/scene_image_provider.dart';
import '../domain/game_session.dart';
import '../game/hidden_object_game.dart';
import 'widgets/level_complete_overlay.dart';
import 'widgets/object_tray.dart';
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
            data: (image) => GameplayView(level: level, sceneImage: image),
          );
        },
      ),
    );
  }
}

/// The game itself: scene, HUD and end-of-level overlay.
class GameplayView extends ConsumerStatefulWidget {
  const GameplayView({
    super.key,
    required this.level,
    required this.sceneImage,
  });

  final Level level;
  final ui.Image sceneImage;

  @override
  ConsumerState<GameplayView> createState() => _GameplayViewState();
}

class _GameplayViewState extends ConsumerState<GameplayView> {
  late HiddenObjectGame _game = _createGame();

  HiddenObjectGame _createGame() => HiddenObjectGame(
    level: widget.level,
    sceneImage: widget.sceneImage,
    onSceneTap: (point, {required tolerance}) => ref
        .read(gameSessionProvider(widget.level).notifier)
        .tap(point, tolerance: tolerance),
  );

  /// Saving the result and paying the reward; set when the level ends.
  Future<LevelReward>? _reward;

  void _restart() {
    ref.invalidate(gameSessionProvider(widget.level));
    // A fresh game drops every marker and resets the camera.
    setState(() {
      _game = _createGame();
      _reward = null;
    });
  }

  void _onSessionChanged(GameSession? previous, GameSession next) {
    final justCompleted = next.isComplete && !(previous?.isComplete ?? false);
    if (!justCompleted) return;
    setState(() {
      _reward = ref
          .read(progressRepositoryProvider)
          .recordCompletion(
            level: widget.level,
            misses: next.misses,
            elapsed: next.elapsed!,
            completedAt: next.completedAt!,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(gameSessionProvider(widget.level));
    ref.listen(gameSessionProvider(widget.level), _onSessionChanged);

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
                  acceptTaps: !session.isComplete,
                ),
                const Positioned(top: 8, left: 8, child: _HudBackButton()),
                Positioned(
                  top: 8,
                  right: 8,
                  child: _ProgressBadge(
                    found: session.foundCount,
                    total: session.targets.length,
                  ),
                ),
                if (session.isComplete)
                  LevelCompleteOverlay(
                    misses: session.misses,
                    elapsed: session.elapsed!,
                    reward: _reward,
                    onReplay: _restart,
                    onExit: () => context.pop(),
                  ),
              ],
            ),
          ),
          ObjectTray(session: session),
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

class _ProgressBadge extends StatelessWidget {
  const _ProgressBadge({required this.found, required this.total});

  final int found;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          '$found / $total',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: colors.primary),
        ),
      ),
    );
  }
}
