import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// The lives of a play as a row of hearts: full ones still to lose, empty
/// ones lost. A heart being lost shrinks away and the empty one pops in.
class LivesHearts extends StatelessWidget {
  const LivesHearts({
    super.key,
    required this.left,
    required this.total,
    this.size = 26,
  });

  final int left;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Can: $left / $total',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          for (var i = 0; i < total; i++)
            SizedBox.square(
              dimension: size,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: CustomPaint(
                  key: ValueKey(i < left),
                  size: Size.square(size),
                  painter: _HeartPainter(full: i < left),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter({required this.full});

  final bool full;

  static const Color _edge = Color(0xFF3A2414);

  static Path _heart(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(w * 0.5, h * 0.9)
      ..cubicTo(w * 0.1, h * 0.62, w * 0.02, h * 0.42, w * 0.08, h * 0.26)
      ..cubicTo(w * 0.16, h * 0.06, w * 0.42, h * 0.06, w * 0.5, h * 0.27)
      ..cubicTo(w * 0.58, h * 0.06, w * 0.84, h * 0.06, w * 0.92, h * 0.26)
      ..cubicTo(w * 0.98, h * 0.42, w * 0.9, h * 0.62, w * 0.5, h * 0.9)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final heart = _heart(size);
    final fill = Paint();
    if (full) {
      fill.shader = ui.Gradient.linear(
        Offset(0, size.height * 0.1),
        Offset(0, size.height * 0.9),
        [const Color(0xFFFF6B5E), const Color(0xFFC81E1E)],
      );
    } else {
      fill.color = const Color(0x66000000);
    }
    canvas
      ..drawPath(heart, fill)
      ..drawPath(
        heart,
        Paint()
          ..color = _edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.09
          ..strokeJoin = StrokeJoin.round,
      );
    if (full) {
      // A shine on the upper left.
      canvas.drawOval(
        Rect.fromLTWH(
          size.width * 0.2,
          size.height * 0.22,
          size.width * 0.18,
          size.height * 0.12,
        ),
        Paint()..color = const Color(0xCCFFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_HeartPainter oldDelegate) => oldDelegate.full != full;
}

/// One big full heart on a soft round glow, for windows about lives; with
/// [bonus], a "+1" tag on its corner for a life to win back.
class BigHeart extends StatelessWidget {
  const BigHeart({super.key, this.size = 110, this.bonus = false});

  final double size;
  final bool bonus;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // A warm glow behind, a shade darker than the parchment.
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFE9C9A0),
                  const Color(0xFFE9C9A0).withValues(alpha: 0),
                ],
              ),
            ),
            child: SizedBox.square(dimension: size),
          ),
          CustomPaint(
            size: Size.square(size * 0.72),
            painter: const _HeartPainter(full: true),
          ),
          if (bonus)
            Positioned(
              right: size * 0.02,
              bottom: size * 0.1,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size * 0.08,
                  vertical: size * 0.02,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E8B3A),
                  borderRadius: BorderRadius.circular(size),
                  border: Border.all(color: const Color(0xFFFFE9A8), width: 2),
                ),
                child: Text(
                  '+1',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.18,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
