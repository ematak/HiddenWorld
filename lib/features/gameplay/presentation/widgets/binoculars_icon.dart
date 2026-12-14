import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Brass binoculars with glass lenses, drawn in the colours of the game's
/// painted icons: the picture of the button that tours the scene.
class BinocularsIcon extends StatelessWidget {
  const BinocularsIcon({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _BinocularsPainter(), size: Size.infinite);
}

class _BinocularsPainter extends CustomPainter {
  const _BinocularsPainter();

  static const Color _edge = Color(0xFF3A2414);
  static const Color _brass = Color(0xFFD9A441);
  static const Color _brassLight = Color(0xFFFFE3A0);
  static const Color _leather = Color(0xFF7A4A26);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    final outline = Paint()
      ..color = _edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.06
      ..strokeJoin = StrokeJoin.round;

    // The bridge between the two barrels.
    final bridge = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.4, s * 0.3, s * 0.2, s * 0.2),
      Radius.circular(s * 0.04),
    );
    canvas
      ..drawRRect(bridge, Paint()..color = _brass)
      ..drawRRect(bridge, outline);

    for (final left in [s * 0.06, s * 0.56]) {
      // A barrel: leather body with a brass band at the eyepiece end.
      final body = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, s * 0.16, s * 0.38, s * 0.5),
        Radius.circular(s * 0.1),
      );
      canvas
        ..drawRRect(
          body,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(left, 0),
              Offset(left + s * 0.38, 0),
              [_leather, const Color(0xFFA06434), _leather],
              [0, 0.45, 1],
            ),
        )
        ..drawRRect(body, outline);
      final band = Rect.fromLTWH(left, s * 0.16, s * 0.38, s * 0.12);
      canvas
        ..drawRRect(
          RRect.fromRectAndCorners(
            band,
            topLeft: Radius.circular(s * 0.1),
            topRight: Radius.circular(s * 0.1),
          ),
          Paint()..color = _brass,
        )
        ..drawLine(
          Offset(left, s * 0.28),
          Offset(left + s * 0.38, s * 0.28),
          outline,
        );

      // The big lens at the bottom, glassy, with a shine.
      final lensCenter = Offset(left + s * 0.19, s * 0.7);
      final lensRadius = s * 0.2;
      canvas
        ..drawCircle(lensCenter, lensRadius, Paint()..color = _brass)
        ..drawCircle(lensCenter, lensRadius, outline)
        ..drawCircle(
          lensCenter,
          lensRadius * 0.68,
          Paint()
            ..shader = ui.Gradient.radial(
              lensCenter - Offset(lensRadius * 0.3, lensRadius * 0.3),
              lensRadius,
              [const Color(0xFFE8F4FA), const Color(0xFF7FA9C4)],
            ),
        )
        ..drawCircle(
          lensCenter,
          lensRadius * 0.68,
          Paint()
            ..color = _edge
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.035,
        )
        ..drawArc(
          Rect.fromCircle(center: lensCenter, radius: lensRadius * 0.45),
          3.6,
          1.1,
          false,
          Paint()
            ..color = const Color(0xCCFFFFFF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.04
            ..strokeCap = StrokeCap.round,
        )
        ..drawArc(
          Rect.fromCircle(center: lensCenter, radius: lensRadius * 0.88),
          3.5,
          1.2,
          false,
          Paint()
            ..color = _brassLight
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.03
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  @override
  bool shouldRepaint(_BinocularsPainter oldDelegate) => false;
}
