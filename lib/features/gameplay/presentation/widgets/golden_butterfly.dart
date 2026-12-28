import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';

/// When and where the golden butterfly comes: not in the list, it sits
/// somewhere in the scene for a moment, now and then, until it is caught.
/// Missing it costs nothing.
class GoldenButterflyRules {
  GoldenButterflyRules({math.Random? random})
    : _random = random ?? math.Random();

  final math.Random _random;

  static const int gold = 20;

  /// Seconds of searching before it first comes, how long it stays, and
  /// how long it is gone.
  static const int firstAfter = 12;
  static const int stays = 6;
  static const int gone = 25;

  int _seconds = firstAfter;
  bool showing = false;

  /// A second of searching went by; whether it came or went.
  bool tick() {
    if (--_seconds > 0) return false;
    showing = !showing;
    _seconds = showing ? stays : gone;
    return true;
  }

  /// A place in the scene, in parts of its size: of several, the one
  /// farthest from what is still [hidden], so it covers none of it.
  Offset place(Iterable<Rect> hidden) {
    double room(Offset spot) => hidden.fold(double.infinity, (least, rect) {
      final near = Offset(
        spot.dx.clamp(rect.left, rect.right),
        spot.dy.clamp(rect.top, rect.bottom),
      );
      return math.min(least, (spot - near).distance);
    });
    final spots = [
      for (var i = 0; i < 24; i++)
        Offset(
          0.12 + 0.76 * _random.nextDouble(),
          0.1 + 0.8 * _random.nextDouble(),
        ),
    ];
    return spots.reduce((a, b) => room(a) >= room(b) ? a : b);
  }
}

/// The butterfly over the scene.
class GoldenButterfly extends StatefulWidget {
  const GoldenButterfly({
    super.key,
    required this.searching,
    required this.hidden,
    required this.toScreen,
    required this.size,
    required this.onCaught,
    this.rules,
  });

  static const String picture = 'assets/images/treasures/butterfly.webp';

  /// Asked each second: only time spent searching counts.
  final bool Function() searching;

  /// Where the objects still to find are, in parts of the scene.
  final Iterable<Rect> Function() hidden;

  /// From parts of the scene to this widget's coordinates, asked every
  /// frame, as the camera moves.
  final Offset Function(Offset spot) toScreen;

  /// Its width on the screen, asked every frame too.
  final double Function() size;

  final VoidCallback onCaught;
  final GoldenButterflyRules? rules;

  @override
  State<GoldenButterfly> createState() => _GoldenButterflyState();
}

class _GoldenButterflyState extends State<GoldenButterfly>
    with SingleTickerProviderStateMixin {
  late final GoldenButterflyRules _rules =
      widget.rules ?? GoldenButterflyRules();
  late final Timer _seconds;

  /// One beat of the wings, or the words over a caught one.
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
    // Else it would flash by where the system asks for fewer animations.
    animationBehavior: AnimationBehavior.preserve,
  );

  Offset _spot = Offset.zero;
  bool _caught = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _seconds = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_caught || !widget.searching() || !_rules.tick()) return;
      setState(() {
        if (_rules.showing) {
          _spot = _rules.place(widget.hidden());
          _beat.repeat();
        } else {
          _beat.stop();
        }
      });
    });
  }

  @override
  void dispose() {
    _seconds.cancel();
    _beat.dispose();
    super.dispose();
  }

  void _catch() {
    if (_caught) return;
    setState(() => _caught = true);
    _seconds.cancel();
    widget.onCaught();
    _beat.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_done || !_rules.showing) return const SizedBox.shrink();
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _beat,
      builder: (context, _) {
        final middle = widget.toScreen(_spot);
        final t = _beat.value;
        if (_caught) {
          // Kept on the screen when it was caught at the edge.
          final width = MediaQuery.sizeOf(context).width;
          return _at(
            Offset(
              middle.dx.clamp(118, math.max(118, width - 118)),
              middle.dy - 40 * t,
            ),
            const Size(220, 60),
            IgnorePointer(
              child: Opacity(
                opacity: math.min(1, (1 - t) * 3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Altın Kelebek! +${GoldenButterflyRules.gold} altın',
                    style: gameLettering(20, color: GameArt.gold),
                  ),
                ),
              ),
            ),
          );
        }
        final size = widget.size();
        // Two quick beats, then it rests with its wings spread.
        final wings = still || t > 0.5
            ? 1.0
            : 1 - 0.45 * math.sin(t * 4 * math.pi).abs();
        final shine = still ? 0.6 : 0.5 + 0.5 * math.sin(t * 2 * math.pi);
        return _at(
          middle,
          // Never smaller than a fingertip.
          Size.square(math.max(size * 1.5, 48)),
          Semantics(
            button: true,
            label: 'Altın kelebek',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _catch,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Color.fromRGBO(255, 236, 160, 0.75 * shine),
                      const Color(0x00FFECA0),
                    ],
                  ),
                ),
                child: Center(
                  child: Transform.scale(
                    scaleX: wings,
                    child: Image.asset(
                      GoldenButterfly.picture,
                      width: size,
                      height: size,
                      cacheWidth: 200,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _at(Offset middle, Size size, Widget child) => Stack(
    children: [
      Positioned(
        left: middle.dx - size.width / 2,
        top: middle.dy - size.height / 2,
        width: size.width,
        height: size.height,
        child: child,
      ),
    ],
  );
}
