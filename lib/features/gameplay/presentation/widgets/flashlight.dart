import 'package:material_ui/material_ui.dart';

/// Darkness over the scene of a [PlayStyle.flashlight] level, but for a
/// soft light round where the finger last touched it. It takes no touch
/// itself: taps, drags and pinches go on to the scene under it.
class Flashlight extends StatefulWidget {
  const Flashlight({super.key, required this.child, this.on = true});

  /// The scene.
  final Widget child;

  /// Dark only while playing; the scene shows whole once it is over.
  final bool on;

  /// Radius of the light, in logical pixels.
  static const double radius = 95;

  @override
  State<Flashlight> createState() => _FlashlightState();
}

class _FlashlightState extends State<Flashlight> {
  /// Where the light is; the middle of the scene until the first touch.
  Offset? _at;

  void _move(PointerEvent event) => setState(() => _at = event.localPosition);

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _move,
      onPointerMove: _move,
      behavior: HitTestBehavior.translucent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: widget.on ? 1 : 0,
              duration: const Duration(milliseconds: 600),
              child: CustomPaint(painter: _Dark(_at)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dark extends CustomPainter {
  _Dark(this.at);

  final Offset? at;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = at ?? size.center(Offset.zero);
    final light = Rect.fromCircle(center: centre, radius: Flashlight.radius);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x00000000), Color(0x33000000), Color(0xF2050302)],
          stops: [0.55, 0.8, 1],
        ).createShader(light)
        // Beyond the light the gradient's last colour goes on.
        ..blendMode = BlendMode.srcOver,
    );
  }

  @override
  bool shouldRepaint(_Dark old) => old.at != at;
}
