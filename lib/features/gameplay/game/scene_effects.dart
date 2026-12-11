import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart' show Curves;

import '../domain/scene_hit_tester.dart';

/// Colors of in-scene feedback. Kept here, not in the Material theme, because
/// Flame paints with raw dart:ui colors.
abstract final class SceneColors {
  static const Color found = Color(0xFFFFD54F);
  static const Color miss = Color(0xFFE57373);
}

/// Gold outline that stays on a found object for the rest of the level.
class FoundMarker extends PolygonComponent {
  FoundMarker(List<ScenePoint> polygon, {required double strokeWidth})
    : super(
        [for (final p in polygon) Vector2(p.x, p.y)],
        paint: Paint()
          ..color = SceneColors.found
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeJoin = StrokeJoin.round,
      );

  @override
  Future<void> onLoad() async {
    opacity = 0;
    await add(OpacityEffect.fadeIn(EffectController(duration: 0.25)));
  }
}

/// Ring that bursts outward from a found object, then disappears.
class FoundBurst extends CircleComponent {
  FoundBurst({required Vector2 center, required double radius})
    : super(
        position: center,
        radius: radius,
        anchor: Anchor.center,
        paint: Paint()
          ..color = SceneColors.found
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius / 6,
      );

  @override
  Future<void> onLoad() async {
    final controller = EffectController(duration: 0.5, curve: Curves.easeOut);
    await addAll([
      ScaleEffect.to(Vector2.all(2), controller),
      OpacityEffect.fadeOut(
        EffectController(duration: 0.5, curve: Curves.easeOut),
        onComplete: removeFromParent,
      ),
    ]);
  }
}

/// Short red ring where a tap hit nothing.
class MissMarker extends CircleComponent {
  MissMarker({required Vector2 center, required double radius})
    : super(
        position: center,
        radius: radius,
        anchor: Anchor.center,
        paint: Paint()
          ..color = SceneColors.miss
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius / 5,
      );

  @override
  Future<void> onLoad() async {
    await add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.4),
        onComplete: removeFromParent,
      ),
    );
  }
}
