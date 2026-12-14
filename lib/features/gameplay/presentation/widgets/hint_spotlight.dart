import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// A hint's show: the scene blurs and darkens, and a magnifying glass
/// opens over the hidden object, which stays sharp inside the lens. It
/// never takes a tap, so the object can be tapped through it, and it goes
/// away by itself.
class HintSpotlight extends StatefulWidget {
  const HintSpotlight({
    super.key,
    required this.focus,
    required this.radius,
    required this.onDone,
    this.duration = defaultDuration,
  });

  static const Duration defaultDuration = Duration(milliseconds: 2600);

  /// Where the object is, in this widget's coordinates. Asked every frame,
  /// since the camera glides to it while the lens opens.
  final Offset Function() focus;

  /// The lens's radius in logical pixels, asked every frame too.
  final double Function() radius;

  final VoidCallback onDone;
  final Duration duration;

  @override
  State<HintSpotlight> createState() => _HintSpotlightState();
}

class _HintSpotlightState extends State<HintSpotlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    // A hint must stay long enough to be seen, even where the system asks
    // for fewer animations (which would play it twenty times faster).
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => _frame(box.biggest),
        ),
      ),
    );
  }

  /// Keeps the lens on screen for an object at the edge of the scene,
  /// moving it in no further than keeps the object inside the glass.
  static Offset _onScreen(Offset focus, double radius, Size size) {
    final margin = radius * 0.9;
    final leeway = radius * 0.55;
    double axis(double value, double length) {
      if (length <= margin * 2) return value;
      final kept = value.clamp(margin, length - margin);
      return kept.clamp(value - leeway, value + leeway);
    }

    return Offset(axis(focus.dx, size.width), axis(focus.dy, size.height));
  }

  Widget _frame(Size size) {
    final t = _controller.value;
    // Comes in quickly, holds, then fades over the last fifth.
    final strength = math.min(t / 0.1, 1.0) * math.min((1 - t) / 0.2, 1.0);
    // The lens opens with a little bounce.
    final open = Curves.easeOutBack.transform(math.min(t / 0.25, 1.0));
    final fullRadius = widget.radius();
    final center = _onScreen(widget.focus(), fullRadius, size);
    final radius = fullRadius * open;
    return _layers(t, strength, center, radius);
  }

  Widget _layers(double t, double strength, Offset center, double radius) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(
          clipper: _OutsideCircle(center, radius * 0.94),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: 6 * strength + 0.01,
              sigmaY: 6 * strength + 0.01,
            ),
            child: ColoredBox(
              color: Color.fromRGBO(20, 10, 4, 0.35 * strength),
            ),
          ),
        ),
        CustomPaint(
          painter: _LensPainter(
            center: center,
            radius: radius,
            opacity: strength,
            pulse: math.sin(t * math.pi * 6) * 0.5 + 0.5,
          ),
        ),
      ],
    );
  }
}

/// Everything but a circle: the blur stops at the lens.
class _OutsideCircle extends CustomClipper<Path> {
  _OutsideCircle(this.center, this.radius);

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addOval(Rect.fromCircle(center: center, radius: math.max(radius, 0)));

  @override
  bool shouldReclip(_OutsideCircle old) =>
      old.center != center || old.radius != radius;
}

/// A brass magnifying glass with a wooden handle, drawn round [center].
class _LensPainter extends CustomPainter {
  _LensPainter({
    required this.center,
    required this.radius,
    required this.opacity,
    required this.pulse,
  });

  final Offset center;
  final double radius;
  final double opacity;

  /// 0 to 1 and back: the glow round the rim breathes.
  final double pulse;

  static const Color _brass = Color(0xFFE0B84E);
  static const Color _brassLight = Color(0xFFFFE9A6);
  static const Color _edge = Color(0xFF3A2414);
  static const Color _wood = Color(0xFF8B5A2B);

  Color _fade(Color color, [double alpha = 1]) =>
      color.withValues(alpha: color.a * alpha * opacity);

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 1 || opacity <= 0) return;
    final r = radius;
    // The handle points down and to the right, or the other way when the
    // lens is near the right edge.
    final right = center.dx < size.width - r * 2;
    final direction = Offset(right ? 0.7071 : -0.7071, 0.7071);
    final handleStart = center + direction * r;
    final handleEnd = center + direction * (r * 2.0);
    final ferruleEnd = center + direction * (r * 1.28);

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    // Handle: dark edge, wood, a brass ferrule next to the rim.
    canvas
      ..drawLine(handleStart, handleEnd, stroke(_fade(_edge), r * 0.34))
      ..drawLine(handleStart, handleEnd, stroke(_fade(_wood), r * 0.24))
      ..drawLine(
        handleStart + direction * (r * 0.1),
        handleEnd - direction * (r * 0.12),
        stroke(_fade(const Color(0x55FFFFFF)), r * 0.06),
      )
      ..drawLine(handleStart, ferruleEnd, stroke(_fade(_edge), r * 0.4))
      ..drawLine(handleStart, ferruleEnd, stroke(_fade(_brass), r * 0.3));

    // A breathing glow round the glass.
    canvas.drawCircle(
      center,
      r * (1.12 + 0.06 * pulse),
      stroke(_fade(_brassLight, 0.25 + 0.35 * pulse), r * 0.08),
    );

    // The glass: a faint sheen and a highlight at the top left.
    canvas
      ..drawCircle(
        center,
        r * 0.94,
        Paint()
          ..shader = ui.Gradient.radial(
            center - Offset(r * 0.35, r * 0.35),
            r * 1.3,
            [_fade(const Color(0x30FFFFFF)), _fade(const Color(0x00FFFFFF))],
          ),
      )
      ..drawArc(
        Rect.fromCircle(center: center, radius: r * 0.72),
        math.pi * 1.08,
        math.pi * 0.32,
        false,
        stroke(_fade(const Color(0x99FFFFFF)), r * 0.07),
      );

    // The brass rim.
    canvas
      ..drawCircle(center, r, stroke(_fade(_edge), r * 0.18 + 2))
      ..drawCircle(center, r, stroke(_fade(_brass), r * 0.13))
      ..drawCircle(center, r * 0.97, stroke(_fade(_brassLight, 0.8), r * 0.03));
  }

  @override
  bool shouldRepaint(_LensPainter old) =>
      old.center != center ||
      old.radius != radius ||
      old.opacity != opacity ||
      old.pulse != pulse;
}
