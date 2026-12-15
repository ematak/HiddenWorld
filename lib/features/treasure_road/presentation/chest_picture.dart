import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/treasure_road.dart';

/// A treasure chest, drawn: wood with metal bands, a lock, and a lid that
/// swings open by [open] (0 shut, 1 wide open) with light from inside.
class ChestPicture extends StatelessWidget {
  const ChestPicture({
    super.key,
    required this.kind,
    this.size = 48,
    this.open = 0,
    this.dim = false,
  });

  final ChestKind kind;
  final double size;
  final double open;

  /// Greyed out: not reached yet.
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.86),
      painter: _ChestPainter(kind: kind, open: open, dim: dim),
    );
  }
}

class _ChestPainter extends CustomPainter {
  const _ChestPainter({
    required this.kind,
    required this.open,
    required this.dim,
  });

  final ChestKind kind;
  final double open;
  final bool dim;

  static const Color _edge = Color(0xFF3A2414);

  ({Color wood, Color woodDark, Color metal, Color metalDark}) get _colors =>
      switch (kind) {
        ChestKind.wooden => (
          wood: const Color(0xFFC97A3A),
          woodDark: const Color(0xFF7E4319),
          metal: const Color(0xFFE2B54E),
          metalDark: const Color(0xFF8E6112),
        ),
        ChestKind.silver => (
          wood: const Color(0xFF9A5A2E),
          woodDark: const Color(0xFF5A3014),
          metal: const Color(0xFFF2F6FA),
          metalDark: const Color(0xFF8592A2),
        ),
        ChestKind.golden => (
          wood: const Color(0xFFC8352C),
          woodDark: const Color(0xFF6A1512),
          metal: const Color(0xFFFFE07A),
          metalDark: const Color(0xFFB37812),
        ),
      };

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final c = _colors;
    if (dim) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()
          ..colorFilter = const ColorFilter.matrix([
            0.3, 0.4, 0.1, 0, 20, //
            0.3, 0.4, 0.1, 0, 20, //
            0.3, 0.4, 0.1, 0, 20, //
            0, 0, 0, 1, 0,
          ]),
      );
    }
    final stroke = Paint()
      ..color = _edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeJoin = StrokeJoin.round;

    // Its shadow on the ground.
    canvas.drawOval(
      Rect.fromLTRB(w * 0.02, h * 0.88, w * 0.98, h * 1.0),
      Paint()..color = const Color(0x55000000),
    );

    // The hinge: where the lid meets the body, at the back.
    final hinge = h * 0.44;
    // The lid swings back about the hinge: seen from the front it shrinks,
    // then shows its inside above the body.
    final flip = 1 - 1.6 * open;
    final lid =
        (Path()
              ..moveTo(w * 0.06, hinge)
              ..lineTo(w * 0.06, h * 0.3)
              ..quadraticBezierTo(w * 0.06, h * 0.06, w * 0.5, h * 0.06)
              ..quadraticBezierTo(w * 0.94, h * 0.06, w * 0.94, h * 0.3)
              ..lineTo(w * 0.94, hinge)
              ..close())
            .transform(
              (Matrix4.identity()
                    ..translateByDouble(0, hinge, 0, 1)
                    ..scaleByDouble(1, math.max(flip.abs(), 0.05), 1, 1)
                    ..translateByDouble(0, -hinge, 0, 1))
                  .storage,
            );
    final inside = flip < 0;

    // Light from inside the open chest.
    if (open > 0) {
      final glow = Offset(w / 2, hinge);
      canvas.drawCircle(
        glow,
        w * 0.75 * open,
        Paint()
          ..shader = ui.Gradient.radial(glow, w * 0.75 * open, [
            const Color(0xCCFFF3B0),
            const Color(0x00FFF3B0),
          ]),
      );
    }

    // Open far enough, the lid is behind the body: drawn first.
    if (inside) _lid(canvas, lid, w, h, c, stroke, inside: true);

    final body = RRect.fromLTRBR(
      w * 0.06,
      h * 0.42,
      w * 0.94,
      h * 0.96,
      Radius.circular(w * 0.06),
    );
    canvas
      ..drawRRect(
        body,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, body.top),
            Offset(0, body.bottom),
            [c.wood, c.woodDark],
          ),
      )
      ..drawRRect(body, stroke);
    _planks(canvas, body.outerRect, c.woodDark, [0.62, 0.8]);
    // Lit from the left: the right side falls into shade.
    canvas.drawRRect(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          body.outerRect.centerLeft,
          body.outerRect.centerRight,
          const [Color(0x22FFFFFF), Color(0x00000000), Color(0x44000000)],
          const [0, 0.5, 1],
        ),
    );
    _bands(canvas, w, body.top, body.bottom, c.metal, c.metalDark);
    _corners(canvas, body.outerRect, w, c.metal, c.metalDark);
    canvas.drawRRect(body, stroke..strokeWidth = w * 0.045);

    if (inside) {
      // The opening, and the gold heaped in it.
      final mouth = RRect.fromLTRBR(
        w * 0.1,
        h * 0.4,
        w * 0.9,
        h * 0.5,
        Radius.circular(w * 0.04),
      );
      canvas
        ..drawRRect(mouth, Paint()..color = const Color(0xFF2A160A))
        ..drawRRect(mouth, stroke..strokeWidth = w * 0.035);
      final coin = Paint()..color = const Color(0xFFFFC93C);
      final coinEdge = Paint()
        ..color = const Color(0xFFB07A12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.018;
      final rise = (open - 0.62).clamp(0.0, 0.38) / 0.38;
      for (final (x, y) in [
        (0.24, 0.43),
        (0.38, 0.4),
        (0.52, 0.37),
        (0.66, 0.4),
        (0.78, 0.43),
        (0.45, 0.44),
        (0.6, 0.45),
        (0.31, 0.46),
        (0.71, 0.46),
      ]) {
        final centre = Offset(w * x, h * (y + 0.06 * (1 - rise)));
        final r = Size(w * 0.11, h * 0.08);
        final oval = Rect.fromCenter(
          center: centre,
          width: r.width,
          height: r.height,
        );
        canvas
          ..drawOval(oval, coin)
          ..drawOval(oval, coinEdge);
      }
    } else {
      _lid(canvas, lid, w, h, c, stroke, inside: false);
      // A metal rim where lid and body meet.
      final rim = RRect.fromLTRBR(
        w * 0.03,
        h * 0.4,
        w * 0.97,
        h * 0.47,
        Radius.circular(w * 0.03),
      );
      canvas
        ..drawRRect(rim, _metal(rim.outerRect, c.metal, c.metalDark))
        ..drawRRect(rim, stroke..strokeWidth = w * 0.035);
      // The lock, only while shut: a shield with a keyhole.
      if (open < 0.2) {
        final lock = Path()
          ..moveTo(w * 0.39, h * 0.38)
          ..lineTo(w * 0.61, h * 0.38)
          ..lineTo(w * 0.61, h * 0.54)
          ..quadraticBezierTo(w * 0.61, h * 0.62, w * 0.5, h * 0.66)
          ..quadraticBezierTo(w * 0.39, h * 0.62, w * 0.39, h * 0.54)
          ..close();
        canvas
          ..drawPath(lock, _metal(lock.getBounds(), c.metal, c.metalDark))
          ..drawPath(lock, stroke..strokeWidth = w * 0.035);
        final hole = Paint()..color = const Color(0xFF1E1008);
        canvas
          ..drawCircle(Offset(w * 0.5, h * 0.48), w * 0.032, hole)
          ..drawPath(
            Path()
              ..moveTo(w * 0.485, h * 0.49)
              ..lineTo(w * 0.515, h * 0.49)
              ..lineTo(w * 0.525, h * 0.57)
              ..lineTo(w * 0.475, h * 0.57)
              ..close(),
            hole,
          );
      }
      if (kind == ChestKind.golden) {
        _sparkle(canvas, Offset(w * 0.8, h * 0.14), w * 0.09);
      }
    }
    if (dim) canvas.restore();
  }

  void _lid(
    Canvas canvas,
    Path lid,
    double w,
    double h,
    ({Color wood, Color woodDark, Color metal, Color metalDark}) c,
    Paint stroke, {
    required bool inside,
  }) {
    final bounds = lid.getBounds();
    canvas.drawPath(
      lid,
      Paint()
        ..shader = ui.Gradient.linear(
          bounds.topCenter,
          bounds.bottomCenter,
          inside
              ? [c.woodDark, Color.lerp(c.woodDark, Colors.black, 0.35)!]
              : [Color.lerp(c.wood, Colors.white, 0.15)!, c.wood],
        ),
    );
    canvas
      ..save()
      ..clipPath(lid);
    if (!inside) _planks(canvas, bounds, c.woodDark, [0.45]);
    _bands(canvas, w, bounds.top, bounds.bottom, c.metal, c.metalDark);
    if (!inside && bounds.height > h * 0.3) {
      // A shine along the rounded top of the shut lid.
      canvas.drawOval(
        Rect.fromLTWH(w * 0.14, h * 0.1, w * 0.5, h * 0.07),
        Paint()..color = const Color(0x55FFFFFF),
      );
    }
    canvas.restore();
    canvas.drawPath(lid, stroke..strokeWidth = w * 0.05);
  }

  void _bands(
    Canvas canvas,
    double w,
    double top,
    double bottom,
    Color metal,
    Color metalDark,
  ) {
    for (final x in [0.24, 0.76]) {
      final band = Rect.fromLTRB(w * (x - 0.05), top, w * (x + 0.05), bottom);
      canvas.drawRect(
        band,
        Paint()
          ..shader = ui.Gradient.linear(
            band.centerLeft,
            band.centerRight,
            [metalDark, metal, metalDark],
            [0, 0.5, 1],
          ),
      );
      if (bottom - top > w * 0.25) {
        for (final y in [top + w * 0.07, bottom - w * 0.07]) {
          _rivet(canvas, Offset(band.center.dx, y), w * 0.026, metalDark);
        }
      }
    }
  }

  /// Boards: dark seams across [area] at [at] of its height, and a grain.
  void _planks(Canvas canvas, Rect area, Color dark, List<double> at) {
    final seam = Paint()
      ..color = dark
      ..strokeWidth = area.width * 0.022;
    for (final f in at) {
      final y = area.top + area.height * f;
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), seam);
    }
    final grain = Paint()
      ..color = dark.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = area.width * 0.01;
    for (final (x, f) in [(0.36, 0.3), (0.58, 0.72), (0.44, 0.9)]) {
      final y = area.top + area.height * f;
      canvas.drawPath(
        Path()
          ..moveTo(area.left + area.width * x, y)
          ..relativeQuadraticBezierTo(
            area.width * 0.05,
            -area.width * 0.02,
            area.width * 0.12,
            0,
          ),
        grain,
      );
    }
  }

  /// Metal brackets on the body's lower corners.
  void _corners(Canvas canvas, Rect body, double w, Color metal, Color dark) {
    final s = w * 0.13;
    for (final left in [true, false]) {
      final x = left ? body.left : body.right - s;
      final plate = Rect.fromLTWH(x, body.bottom - s, s, s);
      canvas.drawRect(plate, _metal(plate, metal, dark));
      _rivet(canvas, plate.center, w * 0.022, dark);
    }
  }

  void _rivet(Canvas canvas, Offset at, double r, Color dark) {
    canvas
      ..drawCircle(at, r, Paint()..color = dark)
      ..drawCircle(
        at - Offset(r * 0.3, r * 0.3),
        r * 0.45,
        Paint()..color = const Color(0xCCFFFFFF),
      );
  }

  Paint _metal(Rect area, Color metal, Color dark) =>
      Paint()
        ..shader = ui.Gradient.linear(
          area.topCenter,
          area.bottomCenter,
          [Color.lerp(metal, Colors.white, 0.35)!, metal, dark],
          const [0, 0.45, 1],
        );

  /// A four-pointed glint.
  void _sparkle(Canvas canvas, Offset at, double r) {
    final t = r * 0.22;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx, at.dy - r)
        ..quadraticBezierTo(at.dx + t, at.dy - t, at.dx + r, at.dy)
        ..quadraticBezierTo(at.dx + t, at.dy + t, at.dx, at.dy + r)
        ..quadraticBezierTo(at.dx - t, at.dy + t, at.dx - r, at.dy)
        ..quadraticBezierTo(at.dx - t, at.dy - t, at.dx, at.dy - r)
        ..close(),
      Paint()..color = const Color(0xF2FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_ChestPainter old) =>
      old.kind != kind || old.open != open || old.dim != dim;
}

/// Rays turning slowly behind something precious.
class ChestRays extends StatelessWidget {
  const ChestRays({super.key, required this.turn, required this.size});

  /// 0 to 1: one full turn.
  final double turn;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _RaysPainter(turn));
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter(this.turn);

  final double turn;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    canvas
      ..translate(center.dx, center.dy)
      ..rotate(turn * 2 * math.pi);
    final paint = Paint()
      ..shader = ui.Gradient.radial(Offset.zero, r, [
        const Color(0x99FFE9A0),
        const Color(0x00FFE9A0),
      ]);
    const rays = 12;
    for (var i = 0; i < rays; i++) {
      final a = i * 2 * math.pi / rays;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(r * math.cos(a - 0.12), r * math.sin(a - 0.12))
        ..lineTo(r * math.cos(a + 0.12), r * math.sin(a + 0.12))
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.turn != turn;
}
