import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Lays the game out on a canvas of at least [design] logical pixels and
/// scales it to the screen, so every screen looks as it does on the phone
/// it was made on: smaller phones see it smaller, nothing cut off; tablets
/// see it larger, not lost in empty space.
///
/// The canvas keeps the screen's own shape, so nothing is letterboxed: a
/// screen relatively wider than [design] gets a wider canvas, a taller one
/// a taller canvas. Taps and drags reach the canvas through the scale.
class DesignScale extends StatelessWidget {
  const DesignScale({super.key, required this.child});

  /// The phone the screens were made on, in logical pixels (portrait).
  static const Size design = Size(392, 850);

  /// Closer to 1 than this, the screen is used as it is: no resampling for
  /// a difference nobody would see.
  static const double _tolerance = 0.03;

  final Widget child;

  /// How much the canvas is scaled to fill [screen].
  static double scaleFor(Size screen) =>
      math.min(screen.width / design.width, screen.height / design.height);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screen = media.size;
    if (screen.isEmpty) return child;
    final scale = scaleFor(screen);
    if ((scale - 1).abs() < _tolerance) return child;
    final canvas = screen / scale;
    return MediaQuery(
      data: media.copyWith(
        size: canvas,
        devicePixelRatio: media.devicePixelRatio * scale,
        padding: media.padding / scale,
        viewPadding: media.viewPadding / scale,
        viewInsets: media.viewInsets / scale,
        systemGestureInsets: media.systemGestureInsets / scale,
      ),
      child: FittedBox(
        fit: BoxFit.fill,
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(size: canvas, child: child),
      ),
    );
  }
}
