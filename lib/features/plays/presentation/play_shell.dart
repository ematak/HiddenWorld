import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../audio/domain/sound.dart';
import '../../audio/presentation/play_music.dart';
import '../../gameplay/application/scene_image_provider.dart';
import '../../gameplay/presentation/level_flow.dart';
import '../../gameplay/presentation/widgets/hud_controls.dart';
import '../../gameplay/presentation/widgets/level_complete_overlay.dart';
import '../../gameplay/presentation/widgets/lives_hearts.dart';
import '../../gameplay/presentation/widgets/out_of_lives_overlay.dart';
import '../../gameplay/presentation/widgets/play_state_overlays.dart';
import '../../gameplay/presentation/widgets/scene_view.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../progress/domain/level_progress.dart';

/// What a play is made of, and what it says when it is over.
class PlayParts {
  const PlayParts({
    required this.level,
    required this.scene,
    required this.sprites,
    required this.onDone,
    required this.onLost,
  });

  final Level level;

  /// The place without its objects, and the picture of each object.
  final ui.Image scene;
  final Map<String, ui.Image> sprites;

  /// Finished, with [stars] and [misses].
  final void Function({required int stars, required int misses}) onDone;

  /// Lost; [goOn] lets the player go on from there, once an ad was watched.
  final void Function(VoidCallback goOn) onLost;
}

/// What is said when a play is lost.
typedef LostWords = ({
  String title,
  String offer,
  String lost,

  /// In place of the heart.
  String? icon,
});

/// A level of a kind of play other than the search: the place's own opening
/// card with the [rule], the play, then what is worth knowing.
class PlayShell extends ConsumerStatefulWidget {
  const PlayShell({
    super.key,
    required this.levelId,
    required this.rule,
    required this.music,
    this.lost = (
      title: 'Canın Bitti!',
      offer:
          'Devam etmek için bir cana ihtiyacın var. Kısa bir reklam izle, '
          'kaldığın yerden devam et.',
      lost: 'Canların bitti. Bölüme baştan başlayabilirsin.',
      icon: null,
    ),
    required this.builder,
  });

  final String levelId;
  final String rule;
  final Music music;
  final LostWords lost;
  final Widget Function(BuildContext context, PlayParts parts) builder;

  @override
  ConsumerState<PlayShell> createState() => _PlayShellState();
}

class _PlayShellState extends ConsumerState<PlayShell> with LevelFlow {
  bool _started = false;

  /// Set while the play is lost.
  VoidCallback? _goOn;

  /// It went on after an ad already: once is enough.
  bool _revived = false;
  int _round = 0;
  DateTime? _startedAt;
  ({int misses, Duration elapsed, DateTime completedAt})? _result;
  Future<LevelReward>? _reward;

  void _start() => setState(() {
    _started = true;
    _startedAt = ref.read(clockProvider)();
  });

  void _retry() {
    fallBack();
    setState(() {
      _goOn = null;
      _revived = false;
      _round++;
    });
    _start();
  }

  /// Shows a rewarded ad; once watched, the play goes on. Completes with
  /// whether it did.
  Future<bool> _revive() async {
    if (!await ref.read(adServiceProvider).showRewarded()) return false;
    final goOn = _goOn;
    if (!mounted || goOn == null) return false;
    setState(() {
      _goOn = null;
      _revived = true;
    });
    goOn();
    return true;
  }

  void _done(Level level, {required int stars, required int misses}) {
    if (!mounted || _result != null) return;
    ref.read(gameFeedbackProvider).levelComplete();
    final now = ref.read(clockProvider)();
    final elapsed = now.difference(_startedAt!);
    final reward = finishLevel(
      level,
      misses: misses,
      stars: stars,
      elapsed: elapsed,
      completedAt: now,
    );
    setState(() {
      _result = (misses: misses, elapsed: elapsed, completedAt: now);
      _reward = reward;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF1A0E06),
    body: PlayMusic(
      music: widget.music,
      child: AsyncValueView<Level>(
        value: ref.watch(levelProvider(widget.levelId)),
        onRetry: () => ref.invalidate(levelProvider(widget.levelId)),
        data: (level) => AsyncValueView<ui.Image>(
          value: ref.watch(sceneImageProvider(level.scene.asset)),
          onRetry: () => ref.invalidate(sceneImageProvider(level.scene.asset)),
          data: (scene) => AsyncValueView<Map<String, ui.Image>>(
            value: ref.watch(objectSpritesProvider(level)),
            onRetry: () => ref.invalidate(objectSpritesProvider(level)),
            data: (sprites) => _play(context, level, scene, sprites),
          ),
        ),
      ),
    ),
  );

  Widget _play(
    BuildContext context,
    Level level,
    ui.Image scene,
    Map<String, ui.Image> sprites,
  ) {
    final story = level.story;
    final result = _result;
    return Stack(
      fit: StackFit.expand,
      children: [
        SceneBackdrop(image: scene),
        SafeArea(
          child: KeyedSubtree(
            key: ValueKey(_round),
            child: widget.builder(
              context,
              PlayParts(
                level: level,
                scene: scene,
                sprites: sprites,
                onDone: ({required stars, required misses}) =>
                    _done(level, stars: stars, misses: misses),
                onLost: (goOn) {
                  if (mounted) setState(() => _goOn = goOn);
                },
              ),
            ),
          ),
        ),
        if (!_started)
          StoryIntroOverlay(
            title: level.title,
            era: story?.era,
            builder: story?.builder,
            intro: story?.intro ?? '',
            rule: widget.rule,
            onStart: _start,
          )
        else if (result != null)
          LevelCompleteOverlay(
            misses: result.misses,
            elapsed: result.elapsed,
            reward: _reward,
            story: story,
            nextStop: watchNextStop(level),
            onDoubleGold: (gold) => doubleGold(level, gold, result.completedAt),
            onExit: () => leaveFinished(() => context.pop()),
          )
        else if (_goOn != null)
          OutOfLivesOverlay(
            title: widget.lost.title,
            offerText: widget.lost.offer,
            lostText: widget.lost.lost,
            emblem: switch (widget.lost.icon) {
              final icon? => GameIcon(icon, size: 72),
              null => null,
            },
            onExit: () {
              fallBack();
              context.pop();
            },
            onRetry: _retry,
            roadAtStake: watchRoadAtStake(),
            onExtraLife: _revived ? null : _revive,
          ),
      ],
    );
  }
}

/// The way back, how far the play has come, its lives and hints. The
/// hints come with the level and cost nothing.
class PlayBar extends StatelessWidget {
  const PlayBar({
    super.key,
    required this.progress,
    this.livesLeft,
    this.lives = 3,
    this.extra,
    required this.hints,
    required this.onHint,
  });

  final String progress;

  /// Null for a play without lives.
  final int? livesLeft;
  final int lives;
  final Widget? extra;
  final int hints;
  final VoidCallback onHint;

  /// Hints a level gives.
  static const int freeHints = 3;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
    child: Row(
      spacing: 10,
      children: [
        const ArtBackButton(),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              spacing: 14,
              children: [
                Text(progress, style: gameLettering(24)),
                if (livesLeft case final left?)
                  LivesHearts(left: left, total: lives),
                ?extra,
              ],
            ),
          ),
        ),
        HintButton(
          size: 46,
          hints: hints,
          onPressed: hints > 0 ? onHint : null,
        ),
      ],
    ),
  );
}

/// A ring that pops in round something found, or pulses round a hint.
class PlayRing extends StatelessWidget {
  const PlayRing({super.key, this.color = const Color(0xFF66E07A)});

  final Color color;

  static const Color hintColor = Color(0xFFFFD54F);

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (_, t, child) => Transform.scale(scale: t, child: child),
      // A dark edge round the colour, to stand out on any picture.
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x80000000), width: 5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
            ),
          ),
        ),
      ),
    ),
  );
}
