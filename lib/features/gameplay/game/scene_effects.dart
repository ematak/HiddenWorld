import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;

import '../domain/scene_hit_tester.dart';

/// Colors of in-scene feedback. Kept here, not in the Material theme, because
/// Flame paints with raw dart:ui colors.
abstract final class SceneColors {
  static const Color found = Color(0xFFFFD54F);
  static const Color miss = Color(0xFFE57373);
  static const Color hint = Color(0xFF80DEEA);
}

/// Feedback is drawn over the scene and every object layer.
const int _feedbackPriority = 1000;

/// Paint for the scene picture and its objects. The default samples the
/// nearest pixel only: blocky when zoomed in, flickering lines when the
/// picture is drawn smaller than it is. Medium blends neighbouring pixels
/// and uses smaller copies of the picture when it is drawn small.
Paint smoothPaint() => Paint()..filterQuality = FilterQuality.medium;

/// One object drawn over the scene. Found, it pops and shrinks away,
/// leaving the empty spot the scene picture shows behind it.
class ObjectLayer extends SpriteComponent {
  ObjectLayer({
    required Image image,
    required Vector2 position,
    required Vector2 size,
    required int priority,
    this.mirrored = false,
  }) : super(
         sprite: Sprite(image),
         // Anchored at the centre, so it scales in place.
         position: position + size / 2,
         size: size,
         anchor: Anchor.center,
         priority: priority,
         paint: smoothPaint(),
       ) {
    if (mirrored) flipHorizontally();
  }

  /// Whether the picture is drawn flipped left to right.
  final bool mirrored;

  /// Whether the find animation has started.
  bool get isVanishing => _vanishing;
  bool _vanishing = false;

  void vanish() {
    if (_vanishing) return;
    _vanishing = true;
    add(
      SequenceEffect([
        ScaleEffect.to(
          _scaled(1.15),
          EffectController(duration: 0.12, curve: Curves.easeOut),
        ),
        ScaleEffect.to(
          _scaled(0.05),
          EffectController(duration: 0.35, curve: Curves.easeIn),
        ),
      ], onComplete: removeFromParent),
    );
    add(
      OpacityEffect.fadeOut(EffectController(duration: 0.3, startDelay: 0.17)),
    );
  }

  /// A scale of [factor] that keeps a flipped picture flipped.
  Vector2 _scaled(double factor) =>
      Vector2(mirrored ? -factor : factor, factor);
}

/// Gold outline that stays on a found object for the rest of the level.
class FoundMarker extends PolygonComponent {
  FoundMarker(List<ScenePoint> polygon, {required double strokeWidth})
    : super(
        [for (final p in polygon) Vector2(p.x, p.y)],
        priority: _feedbackPriority,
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
        priority: _feedbackPriority,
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

/// Little golden stars that fly out of a found object, turn and fade: the
/// small reward of a find.
class SparkleBurst extends PositionComponent {
  SparkleBurst({required Vector2 center, required this.unit, int seed = 0})
    : _random = math.Random(seed),
      super(position: center, priority: _feedbackPriority);

  /// One logical pixel on screen, in world units, so the stars keep their
  /// size whatever the zoom.
  final double unit;

  /// Seconds until it is gone.
  static const double lifetime = 0.7;
  static const int count = 10;

  final math.Random _random;
  late final List<(double angle, double speed, double size, double spin)>
  _stars = [
    for (var i = 0; i < count; i++)
      (
        2 * math.pi * (i + _random.nextDouble() * 0.6) / count,
        60 + _random.nextDouble() * 50,
        4 + _random.nextDouble() * 4,
        (_random.nextDouble() - 0.5) * 8,
      ),
  ];
  final Paint _paint = Paint()..color = SceneColors.found;
  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= lifetime) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final t = (_age / lifetime).clamp(0.0, 1.0);
    // Fast out, slowing down; fading over the second half.
    final travel = 1 - (1 - t) * (1 - t);
    final alpha = t < 0.5 ? 1.0 : 1 - (t - 0.5) / 0.5;
    _paint.color = SceneColors.found.withValues(alpha: alpha);
    for (final (angle, speed, size, spin) in _stars) {
      final d = speed * travel * unit;
      canvas
        ..save()
        ..translate(math.cos(angle) * d, math.sin(angle) * d)
        ..rotate(spin * t)
        ..drawPath(_star(size * unit * (1 - 0.4 * t)), _paint)
        ..restore();
    }
  }

  /// A four-pointed star of radius [r] around the origin.
  static Path _star(double r) {
    final inner = r * 0.3;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? r : inner;
      final a = math.pi / 4 * i - math.pi / 2;
      final x = math.cos(a) * radius, y = math.sin(a) * radius;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path..close();
  }
}

/// A soft round cross where a tap hit nothing: it pops up, shakes its
/// head "no", then floats up a little and fades away.
class MissMarker extends PositionComponent {
  MissMarker({required Vector2 center, required this.radius})
    : super(
        position: center,
        size: Vector2.all(radius * 2),
        anchor: Anchor.center,
        priority: _feedbackPriority,
      );

  final double radius;

  static const double _pop = 0.16;
  static const double _shake = 0.34;
  static const double _fade = 0.36;

  static const Color _face = Color(0xFFF08A7E);
  static const Color _edge = Color(0xFFB9534A);
  static const Color _mark = Color(0xFFFFF6E8);

  double _age = 0;

  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= _pop + _shake + _fade) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final grow = (_age / _pop).clamp(0.0, 1.0);
    final shook = ((_age - _pop) / _shake).clamp(0.0, 1.0);
    final gone = ((_age - _pop - _shake) / _fade).clamp(0.0, 1.0);
    // Pops a little past full size, and shrinks a little as it goes.
    final scale =
        (grow < 1 ? Curves.easeOutBack.transform(grow) : 1.0) *
        (1 - 0.3 * gone);
    final alpha = 1 - Curves.easeIn.transform(gone);
    if (alpha <= 0 || scale <= 0) return;
    // Two quick turns each way, dying down.
    final tilt = shook > 0 && shook < 1
        ? math.sin(shook * math.pi * 4) * 0.32 * (1 - shook)
        : 0.0;

    Color a(Color c) => c.withValues(alpha: c.a * alpha);
    final r = radius * scale;
    canvas
      ..save()
      ..translate(radius, radius - radius * 0.6 * gone)
      ..rotate(tilt);
    canvas.drawCircle(
      Offset(0, r * 0.1),
      r,
      _paint
        ..style = PaintingStyle.fill
        ..color = a(const Color(0x40000000)),
    );
    canvas.drawCircle(Offset.zero, r, _paint..color = a(_edge));
    canvas.drawCircle(Offset.zero, r * 0.84, _paint..color = a(_face));
    // A little shine, top left.
    canvas.drawCircle(
      Offset(-r * 0.36, -r * 0.4),
      r * 0.14,
      _paint..color = a(const Color(0x99FFFFFF)),
    );
    final arm = r * 0.34;
    _paint
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.24
      ..color = a(_mark);
    canvas
      ..drawLine(Offset(-arm, -arm), Offset(arm, arm), _paint)
      ..drawLine(Offset(arm, -arm), Offset(-arm, arm), _paint)
      ..restore();
  }
}

/// Pulsing ring that points the player at an object after a hint. Fades
/// away on its own, or is removed when the object is found.
class HintMarker extends CircleComponent {
  HintMarker({
    required this.objectId,
    required Vector2 center,
    required double radius,
    required double strokeWidth,
    this.delay = 0,
  }) : super(
         position: center,
         radius: radius,
         anchor: Anchor.center,
         priority: _feedbackPriority,
         paint: Paint()
           ..color = SceneColors.hint
           ..style = PaintingStyle.stroke
           ..strokeWidth = strokeWidth,
       );

  final String objectId;

  /// Seconds before the ring shows: it waits while the magnifier is over
  /// the object.
  final double delay;

  /// How long the ring stays once shown, in seconds.
  static const double lifetime = 4;

  @override
  Future<void> onLoad() async {
    if (delay > 0) {
      opacity = 0;
      await add(
        OpacityEffect.fadeIn(
          EffectController(duration: 0.3, startDelay: delay),
        ),
      );
    }
    await addAll([
      ScaleEffect.to(
        Vector2.all(1.25),
        EffectController(
          duration: 0.5,
          reverseDuration: 0.5,
          infinite: true,
          curve: Curves.easeInOut,
        ),
      ),
      RemoveEffect(delay: delay + lifetime),
    ]);
  }
}

/// The combo of a find and the time it won, rising from the object and fading.
class ComboPopup extends PositionComponent {
  ComboPopup({
    required Vector2 center,
    required this.lines,
    required this.unit,
    this.bounds,
    this.lifetime = 1.0,
  }) : super(
         position: center,
         anchor: Anchor.center,
         priority: _feedbackPriority,
       );

  /// Text lines, top first; the first one is drawn largest.
  final List<String> lines;

  /// One logical pixel on screen, in world units, so the text keeps its
  /// size whatever the zoom.
  final double unit;

  /// The part of the world on screen, in world units: the text is kept
  /// inside it. Null to leave it centred on the object.
  final Rect? bounds;

  /// Seconds until it is gone.
  final double lifetime;

  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    // Rises about 50 pixels on screen over its life.
    position.y -= 50 * unit * dt / lifetime;
    if (_age >= lifetime) removeFromParent();
  }

  /// The lines drawn once, shadow and all, at the screen's pixel density;
  /// fading only changes the paint. Laying out and blurring the text anew
  /// every frame made quick finds stutter.
  Image? _image;

  /// Space round the text for its shadow, in the image's pixels.
  double _pad = 0;

  /// Width of the widest line, in the image's pixels.
  double _widest = 0;

  /// Image pixels per logical pixel on screen.
  double _density = 1;

  final Paint _paint = Paint()..filterQuality = FilterQuality.medium;

  @override
  void render(Canvas canvas) {
    final image = _image ??= _draw();
    final t = (_age / lifetime).clamp(0.0, 1.0);
    // Fully visible for the first half, then fades.
    final alpha = t < 0.5 ? 1.0 : 1 - (t - 0.5) / 0.5;
    // World units per image pixel.
    final scale = unit / _density;
    final widest = _widest * scale;
    // Shift sideways so the widest line stays on screen.
    var dx = 0.0;
    final bounds = this.bounds;
    if (bounds != null) {
      final margin = 6 * unit;
      final left = position.x - widest / 2;
      final right = position.x + widest / 2;
      if (left < bounds.left + margin) {
        dx = bounds.left + margin - left;
      } else if (right > bounds.right - margin) {
        dx = bounds.right - margin - right;
      }
    }
    final width = image.width * scale;
    _paint.color = Color.fromRGBO(255, 255, 255, alpha);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(dx - width / 2, -_pad * scale, width, image.height * scale),
      _paint,
    );
  }

  @override
  void onRemove() {
    _image?.dispose();
    _image = null;
    super.onRemove();
  }

  Image _draw() {
    _density = PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 3;
    _pad = 8 * _density;
    final painters = [
      for (final (i, line) in lines.indexed) _painter(line, i == 0),
    ];
    _widest = painters.fold(0.0, (w, p) => math.max(w, p.width));
    final height = painters.fold(0.0, (h, p) => h + p.height);
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    var y = _pad;
    for (final painter in painters) {
      painter.paint(canvas, Offset(_pad + (_widest - painter.width) / 2, y));
      y += painter.height;
      painter.dispose();
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (_widest + 2 * _pad).ceil(),
      (height + 2 * _pad).ceil(),
    );
    picture.dispose();
    return image;
  }

  TextPainter _painter(String line, bool first) {
    final size = (first ? 26 : 18) * _density;
    return TextPainter(
      text: TextSpan(
        text: line,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          color: SceneColors.found,
          // Hard dark copies under the text rather than one blurred
          // shadow: a blur cost a dropped frame on every find.
          shadows: [
            Shadow(
              color: const Color(0xB3000000),
              offset: Offset(0, 2 * _density),
            ),
            Shadow(
              color: const Color(0x66000000),
              offset: Offset(0, -1 * _density),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }
}
