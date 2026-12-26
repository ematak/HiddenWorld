import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../audio/application/game_feedback.dart';
import '../../audio/domain/sound.dart';
import '../../gameplay/application/scene_image_provider.dart';
import '../domain/differences.dart';
import 'play_shell.dart';

/// "Farkı bul": two pictures of a place, one over the other, that are not
/// quite the same.
class DifferencesScreen extends StatelessWidget {
  const DifferencesScreen({
    super.key,
    required this.levelId,
    required this.picture,
    required this.changed,
    required this.areas,
    this.random,
  });

  final String levelId;

  /// Asset of the place with everything in it.
  final String picture;

  /// Asset of its second picture, the same but for [areas].
  final String changed;

  /// The parts that differ, normalized to the scene.
  final List<Rect> areas;

  /// For tests: fixed differences.
  final math.Random? random;

  @override
  Widget build(BuildContext context) => PlayShell(
    levelId: levelId,
    music: Music.differences,
    rule:
        'Farkı Bul: İki resim arasındaki ${areas.length} farkı bul ve üstüne '
        'dokun. Farklar resmin her yerinde: aşağısını görmek için '
        'parmağınla kaydır.',
    builder: (_, parts) => Consumer(
      builder: (_, ref, _) => AsyncValueView<ui.Image>(
        value: ref.watch(sceneImageProvider(picture)),
        onRetry: () => ref.invalidate(sceneImageProvider(picture)),
        data: (first) => AsyncValueView<ui.Image>(
          value: ref.watch(sceneImageProvider(changed)),
          onRetry: () => ref.invalidate(sceneImageProvider(changed)),
          data: (second) => _Differences(
            parts: parts,
            picture: first,
            changed: second,
            areas: areas,
            random: random ?? math.Random(),
          ),
        ),
      ),
    ),
  );
}

class _Differences extends ConsumerStatefulWidget {
  const _Differences({
    required this.parts,
    required this.picture,
    required this.changed,
    required this.areas,
    required this.random,
  });

  final PlayParts parts;
  final ui.Image picture;
  final ui.Image changed;
  final List<Rect> areas;
  final math.Random random;

  @override
  ConsumerState<_Differences> createState() => _DifferencesState();
}

class _DifferencesState extends ConsumerState<_Differences>
    with SingleTickerProviderStateMixin {
  /// Both pictures are looked at through it, so they zoom together.
  final TransformationController _camera = TransformationController();
  late DifferencesGame _game = DifferencesGame.deal(
    widget.areas,
    widget.random,
  );
  int _hints = PlayBar.freeHints;
  int? _hinted;

  /// Moves the camera to [_goal] from [_from].
  late final AnimationController _glide = AnimationController(vsync: this)
    ..addListener(() {
      final t = Curves.easeInOut.transform(_glide.value);
      _look(_from + (_goal - _from) * t);
    });
  double _from = 0;
  double _goal = 0;

  /// The size of each window on the scene, and of the scene in it.
  Size _window = Size.zero;
  double get _height =>
      _window.width * widget.picture.height / widget.picture.width;

  /// Puts the scene's [top] at the top of both windows, not zoomed.
  void _look(double top) =>
      _camera.value = Matrix4.translationValues(0, -top, 0);

  /// Moves both windows until [middle], a part of the scene's height, is
  /// in the middle of them.
  void _goTo(double middle) {
    _from = -_camera.value.getTranslation().y;
    _goal = (middle * _height - _window.height / 2).clamp(
      0.0,
      math.max(0.0, _height - _window.height),
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _look(_goal);
      return;
    }
    _glide
      ..duration = const Duration(milliseconds: 600)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _glide.dispose();
    _camera.dispose();
    super.dispose();
  }

  void _tap(Offset point) {
    final game = _game;
    if (game.isDone || game.isLost) return;
    final (:next, :hit) = game.tap(point);
    if (identical(next, game)) return;
    final feedback = ref.read(gameFeedbackProvider);
    hit == null ? feedback.missed() : feedback.found();
    setState(() {
      _game = next;
      if (hit != null && hit == _hinted) _hinted = null;
    });
    if (next.isDone) {
      Timer(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        widget.parts.onDone(stars: next.stars, misses: next.misses);
      });
    } else if (next.isLost) {
      widget.parts.onLost(() => setState(() => _game = _game.revive()));
    }
  }

  void _hint() {
    final game = _game;
    final wanted = game.unfound;
    if (wanted == null || _hinted != null) return;
    ref.read(gameFeedbackProvider).hint();
    setState(() {
      _hints--;
      _hinted = wanted;
    });
    _goTo(game.differences[wanted].area.center.dy);
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    return Column(
      children: [
        PlayBar(
          progress: '${game.found.length} / ${game.differences.length}',
          livesLeft: game.livesLeft,
          lives: DifferencesGame.lives,
          hints: _hints,
          onHint: _hint,
        ),
        for (final top in const [true, false])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: _picture(game, top: top),
            ),
          ),
      ],
    );
  }

  Widget _picture(DifferencesGame game, {required bool top}) => Semantics(
    label: top ? 'Üstteki resim' : 'Alttaki resim',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LayoutBuilder(
        builder: (_, box) {
          _window = box.biggest;
          final size = Size(_window.width, _height);
          return Stack(
            fit: StackFit.expand,
            children: [
              // A finger takes the camera over.
              Listener(
                onPointerDown: (_) => _glide.stop(),
                child: InteractiveViewer(
                  transformationController: _camera,
                  constrained: false,
                  minScale: 1,
                  maxScale: 4,
                  child: SizedBox.fromSize(
                    size: size,
                    child: _scene(game, size, top: top),
                  ),
                ),
              ),
              Positioned(
                right: 4,
                top: 8,
                bottom: 8,
                width: 5,
                child: IgnorePointer(child: _whereabouts()),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _scene(DifferencesGame game, Size size, {required bool top}) =>
      GestureDetector(
        onTapUp: (details) => _tap(
          Offset(
            details.localPosition.dx / size.width,
            details.localPosition.dy / size.height,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _PlacePainter(
                  scene: widget.picture,
                  changed: widget.changed,
                  areas: [
                    for (final d in game.differences)
                      if (d.onTop == top) d.area,
                  ],
                ),
              ),
            ),
            for (final (i, d) in game.differences.indexed)
              if (game.found.contains(i) || i == _hinted)
                _ring(i, d.area, size, found: game.found.contains(i)),
          ],
        ),
      );

  /// A bar at the side: how much of the scene is seen, and where.
  Widget _whereabouts() => ValueListenableBuilder(
    valueListenable: _camera,
    builder: (_, camera, _) {
      final whole = _height * camera.getMaxScaleOnAxis();
      final seen = (_window.height / whole).clamp(0.05, 1.0);
      final hidden = whole - _window.height;
      final at = hidden <= 0
          ? 0.0
          : (-camera.getTranslation().y / hidden).clamp(0.0, 1.0);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x66000000),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Align(
          alignment: Alignment(0, at * 2 - 1),
          child: FractionallySizedBox(
            heightFactor: seen,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFE9A8),
                borderRadius: BorderRadius.circular(3),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
    },
  );

  Widget _ring(int index, Rect area, Size size, {required bool found}) {
    final ring =
        math.max(area.width * size.width, area.height * size.height) *
        (found ? 1.1 : 1.6);
    return Positioned(
      key: ValueKey((index, found)),
      left: area.center.dx * size.width - ring / 2,
      top: area.center.dy * size.height - ring / 2,
      width: ring,
      height: ring,
      child: found
          ? const PlayRing()
          : const PlayRing(color: PlayRing.hintColor),
    );
  }
}

/// The place, with the parts [areas] as they are in [changed].
class _PlacePainter extends CustomPainter {
  _PlacePainter({
    required this.scene,
    required this.changed,
    required this.areas,
  });

  final ui.Image scene;
  final ui.Image changed;
  final List<Rect> areas;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final whole = Offset.zero & size;
    Rect all(ui.Image image) =>
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(scene, all(scene), whole, paint);
    // Outside these the two are the same: a straight cut does not show.
    final parts = Path();
    for (final area in areas) {
      parts.addRect(
        Rect.fromLTRB(
          area.left * size.width,
          area.top * size.height,
          area.right * size.width,
          area.bottom * size.height,
        ),
      );
    }
    canvas
      ..save()
      ..clipPath(parts)
      ..drawImageRect(changed, all(changed), whole, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_PlacePainter old) =>
      old.scene != scene || old.changed != changed || old.areas != areas;
}
