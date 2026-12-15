import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../application/treasure_road_providers.dart';
import '../domain/treasure_road.dart';
import 'chest_opening.dart';
import 'chest_picture.dart';
import 'treasure_road_button.dart';

/// The treasure road as a climb up an old tree: a numbered stop for each
/// step on the trunk, the chests on its branches and a lantern where the
/// player is. A chest reached opens as soon as the screen shows.
class TreasureRoadScreen extends ConsumerStatefulWidget {
  const TreasureRoadScreen({super.key});

  @override
  ConsumerState<TreasureRoadScreen> createState() => _TreasureRoadScreenState();
}

/// Where things are on the climb, from the top of the drawing.
abstract final class _Climb {
  /// Between two steps.
  static const double gap = 128;

  /// The ground under step 0, and the crown over the last step.
  static const double ground = 170;
  static const double crown = 260;

  static const double height = ground + TreasureRoad.length * gap + crown;

  /// The middle of the trunk, where the stops are.
  static const double trunkX = 66;

  static double yOf(int step) => height - ground - step * gap;
}

class _TreasureRoadScreenState extends ConsumerState<TreasureRoadScreen>
    with TickerProviderStateMixin {
  ScrollController? _scroll;

  /// A ready chest rocks; the lantern bobs.
  late final AnimationController _rock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  bool _showing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _rock
        ..stop()
        ..value = 0.5;
    } else if (!_rock.isAnimating) {
      unawaited(_rock.repeat());
    }
  }

  @override
  void dispose() {
    _rock.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  /// Offers the first chest ready, after the frame.
  void _offerChest(RoadState state) {
    if (_showing || state.ready.isEmpty) return;
    _showing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ready = ref.read(roadStateProvider).value?.ready ?? const [];
      if (ready.isEmpty || !(ModalRoute.isCurrentOf(context) ?? true)) {
        _showing = false;
        return;
      }
      await showChestOpening(context, chest: ready.first);
      _showing = false;
      final next = ref.read(roadStateProvider).value;
      if (mounted && next != null) _offerChest(next);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(roadStateProvider).value;
    if (state != null) _offerChest(state);
    final shown = state ?? const RoadState();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1B2C44),
                  Color(0xFF2F5249),
                  Color(0xFF4F6B3A),
                ],
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, box) {
              // Opens with the player's stop in the middle of the screen.
              _scroll ??= ScrollController(
                initialScrollOffset: math.max(
                  0,
                  _Climb.yOf(shown.step) - box.maxHeight / 2,
                ),
              );
              return SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top + 96,
                ),
                child: Center(
                  child: SizedBox(
                    width: math.min(box.maxWidth, 480),
                    height: _Climb.height,
                    child: AnimatedBuilder(
                      animation: _rock,
                      builder: (context, _) =>
                          _Tree(state: shown, beat: _rock.value),
                    ),
                  ),
                ),
              );
            },
          ),
          _Header(state: shown),
        ],
      ),
    );
  }
}

/// The title strip over the climb: back, the name and round, the rules.
class _Header extends StatelessWidget {
  const _Header({required this.state});

  final RoadState state;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3A2414), Color(0xFF5A3A22)],
          ),
          border: Border(
            bottom: BorderSide(color: Color(0xFFE0B84E), width: 3),
          ),
          boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 8)],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Row(
              children: [
                const ArtBackButton(),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        child: Text('Hazine Yolu', style: gameLettering(28)),
                      ),
                      Text(
                        state.round > 0
                            ? '${state.round + 1}. tur · ${state.step} / '
                                  '${TreasureRoad.length}'
                            : '${state.step} / ${TreasureRoad.length}',
                        style: gameLettering(16, color: GameArt.gold),
                      ),
                    ],
                  ),
                ),
                ArtIconButton(
                  icon: GameArt.hint,
                  tooltip: 'Kurallar',
                  picture: FittedBox(
                    child: Text('?', style: gameLettering(30)),
                  ),
                  onPressed: () => unawaited(showRoadRules(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The tree and everything on it.
class _Tree extends StatelessWidget {
  const _Tree({required this.state, required this.beat});

  final RoadState state;

  /// 0 to 1, again and again: the rocking and bobbing.
  final double beat;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _TreePainter(step: state.step)),
            ),
            for (var chest = 0; chest < TreasureRoad.chestSteps.length; chest++)
              _chest(context, chest, width),
            for (var step = 0; step <= TreasureRoad.length; step++)
              Positioned(
                left: _Climb.trunkX - 23,
                top: _Climb.yOf(step) - 23,
                child: _Stop(step: step, reached: step <= state.step),
              ),
            Positioned(
              left: _Climb.trunkX - 34,
              top:
                  _Climb.yOf(state.step) -
                  34 -
                  6 * math.sin(beat * 2 * math.pi),
              child: const IgnorePointer(child: _Lantern()),
            ),
            Positioned(
              left: _Climb.trunkX + 60,
              right: 16,
              top: _Climb.yOf(0) - 30,
              child: Text(
                state.step == 0
                    ? 'Bölüm bitirdikçe ağaca tırman!'
                    : 'Her bölüm bir adım yukarı.',
                style: gameLettering(17),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _chest(BuildContext context, int chest, double width) {
    final step = TreasureRoad.chestSteps[chest];
    final big = chest == TreasureRoad.chestSteps.length - 1;
    final size = big ? 140.0 : 112.0;
    final reached = step <= state.step;
    final opened = state.opened.contains(chest);
    final ready = reached && !opened;
    final reward = TreasureRoad.rewardFor(state.round, chest);
    // Sits on its branch, a little to the right of the trunk.
    final left = math.min(width - size - 20, _Climb.trunkX + 100);
    final angle = ready && beat < 0.35
        ? math.sin(beat / 0.35 * math.pi * 2) * 0.1
        : 0.0;
    return Positioned(
      left: left,
      top: _Climb.yOf(step) - size * 0.95,
      width: size,
      child: Semantics(
        button: ready,
        label: ready ? 'Sandığı aç' : null,
        child: GestureDetector(
          onTap: ready
              ? () => unawaited(showChestOpening(context, chest: chest))
              : null,
          child: Column(
            children: [
              Transform.rotate(
                angle: angle,
                child: ChestPicture(
                  kind: TreasureRoad.kindOf(chest),
                  size: size,
                  open: opened ? 1 : 0,
                  dim: !reached,
                ),
              ),
              const SizedBox(height: 46),
              _RewardTag(
                text: opened
                    ? 'Açıldı'
                    : reward.hints == 0
                    ? '${reward.gold} altın'
                    : '${reward.gold} altın · ${reward.hints} ipucu',
                ready: ready,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a chest holds, under its branch.
class _RewardTag extends StatelessWidget {
  const _RewardTag({required this.text, required this.ready});

  final String text;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: ready ? const Color(0xFF2E7D32) : const Color(0xD92E1C10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0B84E), width: 1.5),
        ),
        child: Text(ready ? 'Aç!' : text, style: gameLettering(14)),
      ),
    );
  }
}

/// A numbered stop on the trunk.
class _Stop extends StatelessWidget {
  const _Stop({required this.step, required this.reached});

  final int step;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: reached
              ? const [Color(0xFF7CC04A), Color(0xFF2E7D32)]
              : const [Color(0xFF6B4A30), Color(0xFF3A2414)],
        ),
        border: Border.all(color: const Color(0xFFE0B84E), width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0x88000000), offset: Offset(0, 2)),
        ],
      ),
      child: Text('$step', style: gameLettering(19)),
    );
  }
}

/// Where the player is: a lit lantern.
class _Lantern extends StatelessWidget {
  const _Lantern();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0xAAFFE9A0), Color(0x00FFE9A0)],
              ),
            ),
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFD66B),
              border: Border.all(color: const Color(0xFF8A5A14), width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x99000000), offset: Offset(0, 3)),
              ],
            ),
            alignment: Alignment.center,
            child: const GameIcon(GameArt.hint, size: 32),
          ),
        ],
      ),
    );
  }
}

/// The trunk, its bark, the branches under the chests, the track of
/// stops, the grass at its foot and the leaves at its crown.
class _TreePainter extends CustomPainter {
  _TreePainter({required this.step});

  final int step;

  @override
  void paint(Canvas canvas, Size size) {
    final x = _Climb.trunkX;
    _sky(canvas, size);
    _fireflies(canvas, size);
    // The trunk: wide at the foot, a little narrower at the top.
    final trunk = Path()..moveTo(-30, size.height);
    trunk.lineTo(x + 78, size.height);
    for (var y = size.height; y > 60; y -= 40) {
      final t = y / size.height;
      trunk.lineTo(x + 46 + 30 * t + 5 * math.sin(y / 70), y);
    }
    trunk
      ..lineTo(x + 46, 40)
      ..lineTo(-30, 40)
      ..close();
    canvas.drawPath(
      trunk,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF4A2E18), Color(0xFF8A5A34), Color(0xFF5E3C20)],
          stops: [0, 0.55, 1],
        ).createShader(Rect.fromLTWH(-30, 0, x + 120, size.height)),
    );
    canvas.drawPath(
      trunk,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF2E1C10),
    );
    // Bark: long grooves and a knot here and there.
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x664A2E18);
    for (final gx in [8.0, 30.0, 104.0, 124.0]) {
      final p = Path()..moveTo(gx, size.height);
      for (var y = size.height; y > 60; y -= 30) {
        p.lineTo(gx + 4 * math.sin(y / 55 + gx), y);
      }
      canvas.drawPath(p, groove);
    }
    for (var y = 300.0; y < size.height - 200; y += 410) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + 34, y), width: 22, height: 34),
        Paint()..color = const Color(0x884A2E18),
      );
    }
    // Branches under the chests, each with a few leaves.
    for (var chest = 0; chest < TreasureRoad.chestSteps.length; chest++) {
      final y = _Climb.yOf(TreasureRoad.chestSteps[chest]) + 6;
      final end = math.min(size.width - 6, x + 100 + (chest == 2 ? 170 : 140));
      final branch = Path()
        ..moveTo(x + 50, y - 16)
        ..quadraticBezierTo((x + end) / 2, y - 4, end, y - 2)
        ..lineTo(end, y + 12)
        ..quadraticBezierTo((x + end) / 2, y + 20, x + 50, y + 26)
        ..close();
      canvas
        ..drawPath(branch, Paint()..color = const Color(0xFF6B4528))
        ..drawPath(
          branch,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = const Color(0xFF2E1C10),
        );
      _leaves(canvas, Offset(end - 8, y + 18), 0.8);
    }
    // The track up the trunk, gold as far as the player has come.
    final top = _Climb.yOf(TreasureRoad.length);
    final bottom = _Climb.yOf(0);
    final track = RRect.fromLTRBR(
      x - 9,
      top,
      x + 9,
      bottom,
      const Radius.circular(9),
    );
    canvas
      ..drawRRect(track, Paint()..color = const Color(0xFF2E1C10))
      ..drawRRect(
        RRect.fromLTRBR(
          x - 6,
          _Climb.yOf(step),
          x + 6,
          bottom,
          const Radius.circular(6),
        ),
        Paint()..color = GameArt.gold,
      );
    // Grass at the foot.
    final grass = Path()..moveTo(0, size.height - 70);
    for (var gx = 0.0; gx <= size.width; gx += 40) {
      grass.quadraticBezierTo(
        gx + 20,
        size.height - 96 + 10 * math.sin(gx),
        gx + 40,
        size.height - 70,
      );
    }
    grass
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      grass,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5E9A3A), Color(0xFF2F5A22)],
        ).createShader(Rect.fromLTWH(0, size.height - 100, size.width, 100)),
    );
    // The crown, over the top of the trunk.
    _leaves(canvas, Offset(x - 6, 70), 2.2);
  }

  void _leaves(Canvas canvas, Offset at, double scale) {
    const spots = [
      Offset(0, 0),
      Offset(-26, 10),
      Offset(24, 8),
      Offset(-10, -18),
      Offset(14, -16),
    ];
    for (final (i, s) in spots.indexed) {
      canvas.drawCircle(
        at + s * scale,
        18 * scale,
        Paint()
          ..color = i.isEven
              ? const Color(0xFF3E7A2E)
              : const Color(0xFF4F9238),
      );
    }
    canvas.drawCircle(
      at + const Offset(-6, -6) * scale,
      7 * scale,
      Paint()..color = const Color(0x3384C25A),
    );
  }

  /// The moon and a few soft clouds, far behind the tree.
  void _sky(Canvas canvas, Size size) {
    final moon = Offset(size.width - 70, 120);
    canvas
      ..drawCircle(
        moon,
        90,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0x55FFF3C4), Color(0x00FFF3C4)],
          ).createShader(Rect.fromCircle(center: moon, radius: 90)),
      )
      ..drawCircle(moon, 34, Paint()..color = const Color(0xFFFFF1C2))
      ..drawCircle(
        moon + const Offset(-10, -6),
        6,
        Paint()..color = const Color(0x22B08A40),
      )
      ..drawCircle(
        moon + const Offset(9, 10),
        4,
        Paint()..color = const Color(0x22B08A40),
      );
    final cloud = Paint()..color = const Color(0x1FFFFFFF);
    final random = math.Random(3);
    for (var y = 420.0; y < size.height - 300; y += 330) {
      final cx = 180 + random.nextDouble() * (size.width - 220);
      for (final (dx, dy, r) in const [
        (0.0, 0.0, 34.0),
        (-36.0, 10.0, 24.0),
        (38.0, 8.0, 26.0),
        (10.0, 14.0, 28.0),
      ]) {
        canvas.drawCircle(Offset(cx + dx, y + dy), r, cloud);
      }
    }
  }

  void _fireflies(Canvas canvas, Size size) {
    final random = math.Random(7);
    for (var i = 0; i < 60; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      canvas.drawCircle(
        at,
        1.2 + random.nextDouble() * 1.8,
        Paint()..color = const Color(0x88FFE9A0),
      );
    }
  }

  @override
  bool shouldRepaint(_TreePainter old) => old.step != step;
}
