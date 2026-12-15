import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../level/domain/level.dart';

/// Drawn over the scene picture but under the object layers, so a glow
/// never covers an object the player is looking for.
const int ambiencePriority = 1;

/// Drifting specks go over everything but the tap feedback; they are small
/// and faint enough not to hide anything.
const int motesPriority = 900;

/// Parses "#rrggbb"; white for anything else (the validator rejects it).
Color parseHexColor(String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return value == null || hex.length != 7
      ? const Color(0xFFFFFFFF)
      : Color(0xFF000000 | value);
}

/// A soft halo over a light in the picture (a candle, a glowing bottle)
/// that flickers like a flame.
class GlowFlicker extends PositionComponent {
  GlowFlicker({
    required Vector2 center,
    required double radius,
    required this.color,
    required this.seed,
  }) : super(
         position: center,
         size: Vector2.all(radius * 2),
         anchor: Anchor.center,
         priority: ambiencePriority,
       );

  final Color color;

  /// Makes each glow flicker out of step with the others.
  final int seed;

  double _time = 0;
  late final Paint _paint = Paint()..blendMode = BlendMode.plus;

  /// Brightness now, 0..1: a slow breath with a quicker, irregular flicker
  /// on top.
  double get brightness {
    final phase = seed * 1.7;
    final slow = math.sin(_time * 1.3 + phase);
    final quick = math.sin(_time * 7.1 + phase * 2) * math.sin(_time * 3.7);
    return (0.7 + 0.15 * slow + 0.15 * quick).clamp(0.0, 1.0);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  /// Brightness steps a glow is drawn at; finer than the eye can tell.
  static const int _steps = 32;

  /// One gradient per brightness step, made the first time it is needed
  /// instead of a new one on every frame.
  late final List<Gradient?> _shaders = List.filled(_steps + 1, null);

  Gradient _shaderFor(int step) => _shaders[step] ??= () {
    final radius = size.x / 2;
    final strength = step / _steps;
    return Gradient.radial(
      Offset(radius, radius),
      radius * (0.9 + 0.1 * strength),
      [
        color.withValues(alpha: 0.55 * strength),
        color.withValues(alpha: 0.18 * strength),
        color.withValues(alpha: 0),
      ],
      const [0, 0.35, 1],
    );
  }();

  @override
  void render(Canvas canvas) {
    final radius = size.x / 2;
    _paint.shader = _shaderFor((brightness * _steps).round());
    canvas.drawCircle(Offset(radius, radius), radius, _paint);
  }
}

/// Specks of glowing dust that float slowly up through the scene, sway,
/// and fade in and out, wrapping around when they leave it.
class DriftingMotes extends Component {
  DriftingMotes({required this.count, required this.sceneSize, this.seed = 7})
    : super(priority: motesPriority);

  final int count;
  final Vector2 sceneSize;
  final int seed;

  late final List<_Mote> _motes;

  /// How many specks are drifting.
  int get moteCount => _motes.length;
  final Paint _core = Paint()..blendMode = BlendMode.plus;
  final Paint _halo = Paint()..blendMode = BlendMode.plus;

  @override
  Future<void> onLoad() async {
    final random = math.Random(seed);
    final unit = sceneSize.x / 1000;
    _motes = [
      for (var i = 0; i < count; i++)
        _Mote(
          x: random.nextDouble() * sceneSize.x,
          y: random.nextDouble() * sceneSize.y,
          speed: (8 + random.nextDouble() * 14) * unit,
          sway: (6 + random.nextDouble() * 10) * unit,
          size: (1.6 + random.nextDouble() * 2.2) * unit,
          phase: random.nextDouble() * math.pi * 2,
          warm: random.nextDouble() < 0.7,
        ),
    ];
  }

  @override
  void update(double dt) {
    for (final mote in _motes) {
      mote.age += dt;
      mote.y -= mote.speed * dt;
      if (mote.y < -mote.size * 4) mote.y = sceneSize.y + mote.size * 4;
    }
  }

  @override
  void render(Canvas canvas) {
    for (final mote in _motes) {
      // Twinkles: each fades in and out on its own slow beat.
      final alpha = 0.35 + 0.35 * math.sin(mote.age * 1.1 + mote.phase);
      if (alpha <= 0.02) continue;
      final x = mote.x + math.sin(mote.age * 0.8 + mote.phase) * mote.sway;
      final color = mote.warm
          ? const Color(0xFFFFD27A)
          : const Color(0xFFB9E6FF);
      _halo.color = color.withValues(alpha: alpha * 0.25);
      _core.color = color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, mote.y), mote.size * 3, _halo);
      canvas.drawCircle(Offset(x, mote.y), mote.size, _core);
    }
  }
}

class _Mote {
  _Mote({
    required this.x,
    required this.y,
    required this.speed,
    required this.sway,
    required this.size,
    required this.phase,
    required this.warm,
  });

  double x;
  double y;
  final double speed;
  final double sway;
  final double size;
  final double phase;
  final bool warm;
  double age = 0;
}

/// The components that bring [effects] to life on a scene of [sceneSize].
List<Component> ambienceFor(SceneEffects effects, Vector2 sceneSize) => [
  for (final (i, glow) in effects.glows.indexed)
    GlowFlicker(
      center: Vector2(glow.x * sceneSize.x, glow.y * sceneSize.y),
      radius: glow.radius * sceneSize.x,
      color: parseHexColor(glow.color),
      seed: i,
    ),
  if (effects.motes > 0)
    DriftingMotes(count: effects.motes, sceneSize: sceneSize),
];
