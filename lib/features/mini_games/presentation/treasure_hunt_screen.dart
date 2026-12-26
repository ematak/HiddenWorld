import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../audio/application/game_feedback.dart';
import '../../level/domain/level.dart';
import '../../progress/application/progress_providers.dart';
import '../application/mini_games_providers.dart';
import '../domain/mini_games.dart';
import '../domain/treasure_hunt.dart';
import 'mini_game_ui.dart';

/// The picture shown when the treasure is found.
const String treasurePicture = 'assets/images/objects/t01b_gold_ring.webp';

/// The treasure hunt: a hidden spot in a scene, found by warm and cold.
class TreasureHuntScreen extends ConsumerStatefulWidget {
  const TreasureHuntScreen({super.key, this.random});

  /// For tests: a fixed scene and spot.
  final math.Random? random;

  @override
  ConsumerState<TreasureHuntScreen> createState() => _TreasureHuntScreenState();
}

class _TreasureHuntScreenState extends ConsumerState<TreasureHuntScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  SceneImage? _scene;
  TreasureHunt? _hunt;
  bool _finished = false;

  void _start(List<SceneImage> scenes) {
    final scene = scenes[_random.nextInt(scenes.length)];
    setState(() {
      _scene = scene;
      _hunt = TreasureHunt.hide(_random, aspect: scene.height / scene.width);
      _finished = false;
    });
  }

  Future<void> _tap(Offset at, Size size) async {
    final hunt = _hunt;
    if (hunt == null || hunt.isOver) return;
    final next = hunt.tap(at.dx / size.width, at.dy / size.height);
    final feedback = ref.read(gameFeedbackProvider);
    if (next.found) {
      feedback.found();
    } else {
      feedback.missed();
    }
    setState(() => _hunt = next);
    if (next.isOver) await _finish(next);
  }

  Future<void> _finish(TreasureHunt hunt) async {
    if (_finished) return;
    _finished = true;
    if (hunt.found) ref.read(gameFeedbackProvider).levelComplete();
    final taps = hunt.taps.length;
    final paid = await payPlay(
      ref.read(progressRepositoryProvider),
      MiniGame.treasure,
      ref.read(clockProvider)(),
      gold: TreasureHunt.prizeFor(found: hunt.found, taps: taps).gold,
    );
    ref.invalidate(miniGamesStatusProvider);
    // Time to see the treasure, or where it was.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    await showMiniGameResult(
      context,
      game: MiniGame.treasure,
      title: hunt.found ? 'Hazineyi buldun!' : 'Hazine kaçtı!',
      stars: TreasureHunt.starsFor(found: hunt.found, taps: taps),
      text: hunt.found
          ? '$taps dokunuşta buldun.'
          : 'Hazine parlayan yerdeydi. Bir daha dene!',
      paid: paid,
      onAgain: () {
        final scenes = ref.read(scenePicturesProvider).value;
        if (scenes != null) _start(scenes);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scenes = ref.watch(scenePicturesProvider).value;
    if (_hunt == null && scenes != null && scenes.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _hunt == null) _start(scenes);
      });
    }
    final hunt = _hunt;
    final scene = _scene;
    final last = hunt == null || hunt.taps.isEmpty ? null : hunt.taps.last;
    return MiniGamePage(
      title: MiniGame.treasure.title,
      subtitle: 'Sahnede bir hazine saklı. Dokun, sıcak mı soğuk mu gör!',
      child: hunt == null || scene == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 18,
                  children: [
                    _HeatLabel(heat: last?.heat),
                    Text(
                      'Kalan: ${hunt.tapsLeft}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFFF1D0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: scene.width / scene.height,
                        child: _Field(scene: scene, hunt: hunt, onTap: _tap),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// The scene with the rings of the taps, and the treasure once the hunt
/// is over.
class _Field extends StatelessWidget {
  const _Field({required this.scene, required this.hunt, required this.onTap});

  final SceneImage scene;
  final TreasureHunt hunt;
  final void Function(Offset at, Size size) onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final ring = size.width * 0.12;
        final bag = size.width * 0.16;
        return Semantics(
          label: 'Hazine sahnesi',
          button: !hunt.isOver,
          child: GestureDetector(
            onTapUp: (details) => onTap(details.localPosition, size),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Transform.flip(
                      flipX: scene.mirrored,
                      child: Image.asset(
                        scene.asset,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Color(0xFF3A2A1A)),
                      ),
                    ),
                  ),
                  for (final (i, tap) in hunt.taps.indexed)
                    Positioned(
                      left: tap.x * size.width - ring / 2,
                      top: tap.y * size.height - ring / 2,
                      width: ring,
                      height: ring,
                      child: IgnorePointer(
                        child: _Ring(
                          key: ValueKey(i),
                          color: _colorOf(tap.heat),
                          latest: i == hunt.taps.length - 1,
                        ),
                      ),
                    ),
                  if (hunt.isOver)
                    Positioned(
                      left: hunt.spotX * size.width - bag / 2,
                      top: hunt.spotY * size.height - bag / 2,
                      width: bag,
                      height: bag,
                      child: IgnorePointer(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.elasticOut,
                          builder: (_, t, child) =>
                              Transform.scale(scale: t, child: child),
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xCCFFD54F),
                                  blurRadius: 24,
                                  spreadRadius: 6,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              treasurePicture,
                              excludeFromSemantics: true,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Color _colorOf(Heat heat) => switch (heat) {
  Heat.cold => const Color(0xFF4FA3E0),
  Heat.mild => const Color(0xFF9CCC65),
  Heat.warm => const Color(0xFFFFB74D),
  Heat.hot => const Color(0xFFEF5350),
  Heat.found => const Color(0xFFFFD54F),
};

/// A ring where the player tapped, in the colour of how near it was.
class _Ring extends StatelessWidget {
  const _Ring({super.key, required this.color, required this.latest});

  final Color color;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      builder: (_, t, _) => Transform.scale(
        scale: t,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: latest ? 0.35 : 0.18),
            border: Border.all(
              color: color.withValues(alpha: latest ? 1 : 0.6),
              width: latest ? 4 : 2.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// How near the last tap was, in words and colour.
class _HeatLabel extends StatelessWidget {
  const _HeatLabel({required this.heat});

  final Heat? heat;

  @override
  Widget build(BuildContext context) {
    final heat = this.heat;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: heat == null ? const Color(0x55000000) : _colorOf(heat),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        heat?.text ?? 'Bir yere dokun',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: heat == null
              ? const Color(0xFFFFF1D0)
              : const Color(0xFF2B1A0A),
        ),
      ),
    );
  }
}
