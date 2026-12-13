import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// A found object flying from where it stood in the scene to its card in
/// the list. Lives in a [Stack]; both rects are in that stack's coordinates.
class FlyingObject extends StatefulWidget {
  const FlyingObject({
    super.key,
    required this.image,
    required this.from,
    required this.to,
    required this.onLanded,
    this.duration = const Duration(milliseconds: 650),
  });

  final ui.Image image;

  /// Where the object is in the scene.
  final Rect from;

  /// Where its card is now; asked every frame, since the list may scroll
  /// while the object flies.
  final Rect Function() to;

  final VoidCallback onLanded;
  final Duration duration;

  @override
  State<FlyingObject> createState() => _FlyingObjectState();
}

class _FlyingObjectState extends State<FlyingObject>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted) widget.onLanded();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final t = _progress.value;
        final card = widget.to();
        // Lands as a picture about the size of the one on the card.
        final side = math.min(card.width, card.height) * 0.7;
        final end = Rect.fromCenter(
          center: card.center,
          width: side,
          height: side,
        );
        final rect = Rect.lerp(widget.from, end, t)!;
        // A slight arc: up a little before it drops into the list.
        final lift = math.sin(math.pi * t) * 40;
        return Positioned.fromRect(
          rect: rect.shift(Offset(0, -lift)),
          child: IgnorePointer(
            child: RawImage(image: widget.image, fit: BoxFit.contain),
          ),
        );
      },
    );
  }
}
