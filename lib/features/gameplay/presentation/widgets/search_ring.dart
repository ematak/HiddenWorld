import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import 'hint_nudge.dart';

/// How long the player still has to find something before a life goes: a
/// ring that empties, with the seconds in it. In its last [warnFrom]
/// seconds it turns red and beats.
class SearchRing extends StatelessWidget {
  const SearchRing({
    super.key,
    required this.left,
    required this.limit,
    this.size = 34,
  });

  /// Time left, kept up to date by the screen.
  final ValueListenable<Duration> left;
  final Duration limit;
  final double size;

  static const int warnFrom = 10;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: left,
      builder: (context, left, _) {
        final seconds = (left.inMilliseconds / 1000).ceil();
        final late = seconds <= warnFrom;
        return Semantics(
          label: 'Bulmak için $seconds saniye',
          excludeSemantics: true,
          child: Pulse(
            active: late && seconds > 0,
            child: CustomPaint(
              painter: _RingPainter(
                part: (left.inMilliseconds / limit.inMilliseconds).clamp(0, 1),
                late: late,
              ),
              child: SizedBox.square(
                dimension: size,
                child: Center(
                  child: Text(
                    '$seconds',
                    style: embossedLettering(14, edge: woodEdge),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.part, required this.late});

  /// How much of the ring is left, from 1 to 0.
  final double part;
  final bool late;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 4.0;
    final rect = (Offset.zero & size).deflate(width / 2);
    canvas
      ..drawOval(
        rect,
        Paint()
          ..color = late ? const Color(0xFF8E1B1B) : const Color(0x99000000),
      )
      ..drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * part,
        false,
        Paint()
          ..color = late ? const Color(0xFFFF6B5E) : const Color(0xFFFFD66B)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.part != part || old.late != late;
}
