import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';

import '../application/journey_providers.dart';
import '../domain/journey.dart';
import '../domain/map_camera.dart';

/// Something standing on a [ReliefMap]: its foot (or head, when [below]) at
/// the map's [point].
class MapSign {
  const MapSign({
    required this.point,
    required this.child,
    this.below = false,
    this.calls = false,
  });

  final Offset point;
  final bool below;

  /// The sign of the target: the map opens with all of it in sight.
  final bool calls;
  final Widget child;
}

/// Mist over a part of the map; [clearing] mist lifts as the map opens.
typedef Mist = ({Offset middle, bool clearing});

/// A city's map as if it were a model on a table: near buildings slide past
/// far ones as it is dragged, pinched or simply watched. It opens on the
/// whole city and flies to [target]; when the target changes, it flies on
/// from the old one to the new as soon as the map is in sight.
///
/// With animations turned down on the device it is a still picture that can
/// be dragged and pinched.
class ReliefMap extends StatefulWidget {
  const ReliefMap({
    super.key,
    required this.art,
    required this.spots,
    required this.states,
    required this.mists,
    required this.signs,
    this.target,
    this.held = false,
    this.start = const Offset(0.5, 0.5),
    this.dive = false,
    this.covers = const [],
  });

  final MapArt art;

  /// The road goes through them in this order.
  final List<MapSpot> spots;

  /// How the player stands with each of them; the road is gold where they
  /// have been and where they go next.
  final List<LandmarkState> states;
  final List<Mist> mists;
  final List<MapSign> signs;
  final Offset? target;

  /// Waits on the whole city, while something is read over it.
  final bool held;

  /// The middle of the view it opens on.
  final Offset start;

  /// Goes down to the target at once and as close as it can, to change to
  /// the map of that place.
  final bool dive;

  /// What lies over the map and could hide the sign that calls.
  final List<GlobalKey> covers;

  @override
  State<ReliefMap> createState() => _ReliefMapState();
}

class _ReliefMapState extends State<ReliefMap>
    with SingleTickerProviderStateMixin {
  double get _closeUp => widget.dive ? MapCamera.maxZoom : 1.35;

  /// Seconds the flight to the target waits, and lasts.
  double get _flightWait => widget.dive ? 0 : 0.7;
  double get _flightTime => widget.dive ? 1.2 : 1.8;

  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _time = ValueNotifier(0);
  ui.FragmentShader? _shader;

  /// How thick the mist that stays lies, a small picture of the whole map.
  ui.Image? _mist;

  /// On the sign that calls, to know how large it is.
  final GlobalKey _calling = GlobalKey();

  late Offset _center = widget.start;

  /// The view the last flight ended on.
  MapCamera? _landed;

  /// The player has moved the map since.
  bool _moved = false;
  double _zoom = 1;

  /// Parts of the map per second, dying away after a drag.
  Offset _speed = Offset.zero;

  bool _flying = true;

  /// When the flight began; null until the map is in sight. A map that is
  /// covered does not tick, so a flight waits for the player to be back.
  double? _flightStart;
  late Offset _from = widget.start;
  double _fromZoom = 1;
  bool _still = false;

  // While a gesture runs.
  double _zoomBefore = 1;
  Offset _held = Offset.zero;

  @override
  void initState() {
    super.initState();
    if (widget.art.noise != null) {
      _shader = widget.art.program?.fragmentShader();
      _mist = _paintMist();
    }
  }

  @override
  void didUpdateWidget(ReliefMap old) {
    super.didUpdateWidget(old);
    if (widget.target != old.target && widget.target != null) {
      if (_still) {
        _land();
      } else {
        // From the place just finished, wherever the map was dragged to.
        if (!_flying) {
          final here = widget.dive || old.target == null;
          _from = here ? _center : _landed?.center ?? old.target!;
          _fromZoom = here ? _zoom : _landed?.zoom ?? _closeUp;
          _center = _from;
          _zoom = _fromZoom;
        }
        _speed = Offset.zero;
        _flying = true;
        _flightStart = null;
      }
    }
    if (_mist != null && !listEquals(old.mists, widget.mists)) {
      _mist?.dispose();
      _mist = _paintMist();
    }
  }

  ui.Image _paintMist() {
    const width = 128.0;
    final height = width * widget.art.aspect;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(const Color(0xFF000000), BlendMode.src);
    for (final mist in widget.mists) {
      if (mist.clearing) continue;
      final middle = Offset(mist.middle.dx * width, mist.middle.dy * height);
      const radius = _MapPainter._mistRadius * width;
      canvas.drawCircle(
        middle,
        radius,
        Paint()
          ..blendMode = BlendMode.lighten
          ..shader = ui.Gradient.radial(
            middle,
            radius,
            const [
              Color(0xFFE6E6E6),
              Color(0xFFC2C2C2),
              Color(0xFF737373),
              Color(0xFF242424),
              Color(0xFF000000),
            ],
            const [0.45, 0.59, 0.725, 0.86, 1],
          ),
      );
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width.toInt(), height.round());
    picture.dispose();
    return image;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _ticker.stop();
      if (_flying) _land();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _shader?.dispose();
    _mist?.dispose();
    super.dispose();
  }

  void _land() {
    _flying = false;
    if (widget.target case final target?) {
      _moved = false;
      _show(_goal(target));
      // A still map lands before anything has been laid out.
      if (_still) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || widget.target != target || _moved) return;
          setState(() => _show(_goal(target)));
        });
      }
    }
  }

  void _show(MapCamera goal) {
    _landed = goal;
    _center = goal.center;
    _zoom = goal.zoom;
  }

  /// The view of [target] with its sign in the clear.
  MapCamera _goal(Offset target) {
    final map = context.findRenderObject();
    final sign = _calling.currentContext?.findRenderObject();
    final ready = map is RenderBox && map.hasSize;
    final close = MapCamera(
      view: ready ? map.size : Size.zero,
      aspect: widget.art.aspect,
      center: target,
      zoom: _closeUp,
    );
    if (!ready || sign is! RenderBox || !sign.hasSize) return close;
    final calls = widget.signs.firstWhere((sign) => sign.calls);
    final nearness = widget.art.nearnessAt(calls.point);
    final size = sign.size;
    final corner = map.localToGlobal(Offset.zero);
    return close.showing(
      (camera) {
        final at = camera.project(calls.point, nearness);
        final foot = calls.below ? size.height : 0;
        final box =
            Offset(at.dx - size.width / 2, at.dy - size.height + foot) & size;
        // Its room for a fingertip may touch the others.
        return box.deflate(5);
      },
      [
        for (final cover in widget.covers)
          if (cover.currentContext?.findRenderObject() case final RenderBox box
              when box.hasSize)
            box.localToGlobal(Offset.zero) - corner & box.size,
      ],
    );
  }

  void _tick(Duration elapsed) {
    final now = elapsed.inMicroseconds / 1e6;
    final step = math.min(0.05, now - _time.value);
    if (_flying) {
      if (!widget.held) _flightStart ??= now;
      final gone = now - (_flightStart ?? now);
      final part = ((gone - _flightWait) / _flightTime).clamp(0.0, 1.0);
      final eased = Curves.easeInOutCubic.transform(part);
      if (widget.target case final target?) {
        final goal = _goal(target);
        _center = Offset.lerp(_from, goal.center, eased)!;
        _zoom = _fromZoom + (goal.zoom - _fromZoom) * eased;
      }
      if (part == 1) _land();
    } else if (_speed != Offset.zero) {
      _center += _speed * step;
      _speed *= math.exp(-4 * step);
      if (_speed.distance < 0.002) _speed = Offset.zero;
    }
    _time.value = now;
  }

  /// Seconds since the last flight began.
  double get _sinceFlight => _still
      ? double.infinity
      : _flightStart == null
      ? 0
      : _time.value - _flightStart!;

  /// The camera for a view of [size]; also brings the center back over the
  /// map after a drag past its edge.
  MapCamera _camera(Size size) {
    final time = _time.value;
    final camera = MapCamera(
      view: size,
      aspect: widget.art.aspect,
      sway: _still
          ? Offset.zero
          : Offset(math.sin(time * 0.55), math.sin(time * 0.38 + 1)),
    ).lookingAt(_center, _zoom);
    if (!_flying) {
      _center = camera.center;
      _zoom = camera.zoom;
    }
    return camera;
  }

  void _onStart(ScaleStartDetails details) {
    if (_flying) {
      // Taken over where the flight is.
      _flying = false;
      _flightStart ??= _time.value;
    }
    _moved = true;
    _speed = Offset.zero;
    _zoomBefore = _zoom;
    _held = details.localFocalPoint;
  }

  void _onUpdate(ScaleUpdateDetails details, Size size) {
    final before = _camera(size);
    // The point under the fingers stays under them.
    final middle = size.center(Offset.zero);
    final from = _held - middle;
    final to = details.localFocalPoint - middle;
    final zoom = (_zoomBefore * details.scale).clamp(1.0, MapCamera.maxZoom);
    final extent = before.extent;
    final after = extent * (zoom / before.zoom);
    _center =
        before.center +
        Offset(from.dx / extent.width, from.dy / extent.height) -
        Offset(to.dx / after.width, to.dy / after.height);
    _zoom = zoom;
    _held = details.localFocalPoint;
    if (_still) setState(() {});
  }

  void _onEnd(ScaleEndDetails details, Size size) {
    if (_still) return;
    final extent = _camera(size).extent;
    final speed = details.velocity.pixelsPerSecond;
    _speed = Offset(-speed.dx / extent.width, -speed.dy / extent.height);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: _onStart,
          onScaleUpdate: (details) => _onUpdate(details, size),
          onScaleEnd: (details) => _onEnd(details, size),
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: _MapPainter(
                      state: this,
                      map: widget,
                      time: _time,
                      center: _center,
                      zoom: _zoom,
                    ),
                  ),
                ),
                for (final sign in widget.signs)
                  AnimatedBuilder(
                    animation: _time,
                    builder: (context, child) {
                      final at = _camera(
                        size,
                      ).project(sign.point, widget.art.nearnessAt(sign.point));
                      return Positioned(left: at.dx, top: at.dy, child: child!);
                    },
                    child: FractionalTranslation(
                      translation: Offset(-0.5, sign.below ? 0 : -1),
                      child: sign.calls
                          ? KeyedSubtree(key: _calling, child: sign.child)
                          : sign.child,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A point of the road in the view, and half the road's width there.
typedef _RoadPoint = ({Offset at, double half});

/// The picture through the shader, then the road over it.
class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.state,
    required this.map,
    required ValueNotifier<double> time,
    required this.center,
    required this.zoom,
  }) : super(repaint: time);

  /// In parts of the map's width.
  static const double _mistRadius = 0.15;

  /// Points of the smooth road for each one given.
  static const int _parts = 8;

  final _ReliefMapState state;
  final ReliefMap map;

  /// The road as one smooth line over the map.
  late final List<Offset> _way = _smooth([
    for (final spot in map.spots) ...spot.road,
  ]);

  /// Where on [_way] each spot is reached.
  late final List<int> _stops = () {
    var points = 0;
    return [
      for (final spot in map.spots)
        math.max(0, (points += spot.road.length) - 1) * _parts,
    ];
  }();

  /// Only to tell a moved still map from an unmoved one.
  final Offset center;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final camera = state._camera(size);
    final time = state._time.value;
    final extent = camera.extent;
    final shader = state._shader;
    if (shader == null) {
      canvas.drawImageRect(
        map.art.picture,
        Offset.zero &
            Size(
              map.art.picture.width.toDouble(),
              map.art.picture.height.toDouble(),
            ),
        camera.project(Offset.zero, MapCamera.focus) & extent,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      var i = 0;
      void put(double value) => shader.setFloat(i++, value);
      put(size.width);
      put(size.height);
      put(camera.center.dx);
      put(camera.center.dy);
      put(extent.width);
      put(extent.height);
      put(camera.tilt.dx);
      put(camera.tilt.dy);
      put(MapCamera.focus);
      put(time);
      final clearing = map.mists.where((mist) => mist.clearing).firstOrNull;
      put(clearing?.middle.dx ?? 0);
      put(clearing?.middle.dy ?? 0);
      put(_mistRadius);
      put(
        clearing == null || state._still
            ? 0
            : 0.9 * (1 - ((state._sinceFlight - 1.2) / 2).clamp(0.0, 1.0)),
      );
      shader
        ..setImageSampler(0, map.art.picture, filterQuality: FilterQuality.low)
        ..setImageSampler(1, map.art.depth, filterQuality: FilterQuality.low)
        ..setImageSampler(2, map.art.noise!, filterQuality: FilterQuality.low)
        ..setImageSampler(3, state._mist!, filterQuality: FilterQuality.low);
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    }
    _paintRoad(canvas, camera, time);
  }

  /// The one way through all the spots, a ribbon lying on the ground: gold as
  /// far as the player has ever come, with light running along it, frosted
  /// glass beyond. A medal lies where it reaches a spot.
  void _paintRoad(Canvas canvas, MapCamera camera, double time) {
    if (_way.length < 2) return;
    final scale = camera.extent.width / 420;
    final road = [
      for (final p in _way)
        (
          at: camera.project(p, map.art.nearnessAt(p)),
          // Broader near the eye.
          half: (1.6 + 1.5 * p.dy) * scale,
        ),
    ];
    final farthest = map.states.lastIndexWhere(
      (state) => switch (state) {
        LandmarkState.done ||
        LandmarkState.visited ||
        LandmarkState.next => true,
        LandmarkState.locked || LandmarkState.coming => false,
      },
    );
    var gold = const <_RoadPoint>[];
    if (farthest != -1) {
      gold = road.sublist(0, _stops[farthest] + 1);
      if (map.states[farthest] == LandmarkState.next) {
        // The way to a new place grows with the flight.
        final before = farthest == 0 ? 0 : _stops[farthest - 1];
        final grown = ((state._sinceFlight - 0.6) / 2).clamp(0.0, 1.0);
        gold = [
          ...road.sublist(0, before + 1),
          ..._begin(road.sublist(before, _stops[farthest] + 1), grown).skip(1),
        ];
      }
    }

    final drop = Offset(0, 1.6 * scale);
    void lay(List<_RoadPoint> part, double width, Color color, [Offset? by]) {
      if (part.length < 2) return;
      final path = _ribbon(part, width);
      canvas.drawPath(
        by == null ? path : path.shift(by),
        Paint()..color = color,
      );
    }

    // Under the gold while that grows.
    final frosted = farthest == -1
        ? road
        : road.sublist(
            map.states[farthest] != LandmarkState.next
                ? _stops[farthest]
                : farthest == 0
                ? 0
                : _stops[farthest - 1],
          );
    lay(frosted, 0.95, const Color(0x33101820), drop);
    lay(frosted, 0.8, const Color(0x99FFFFFF));
    lay(frosted, 0.45, const Color(0x59DDEBF2));

    lay(gold, 2, const Color(0x2EFFC94D));
    lay(gold, 1.35, const Color(0x59201005), drop);
    lay(gold, 1.3, const Color(0xFFFFF6DC));
    lay(gold, 0.95, const Color(0xFFE9A020));
    lay(gold, 0.55, const Color(0xFFFFCF57));
    if (!state._still) _paintLights(canvas, gold, time, scale);

    for (final (i, spot) in map.spots.indexed) {
      if (spot.road.isEmpty) continue;
      _paintMedal(canvas, road[_stops[i]], map.states[i], time);
    }
  }

  /// Glints running along the way walked.
  void _paintLights(
    Canvas canvas,
    List<_RoadPoint> road,
    double time,
    double scale,
  ) {
    final gap = 64 * scale;
    final glow = Paint()..color = const Color(0x66FFFFFF);
    final core = Paint()..color = const Color(0xFFFFFFFF);
    var next = (time * 26 * scale) % gap;
    var gone = 0.0;
    for (var s = 1; s < road.length; s++) {
      final from = road[s - 1];
      final to = road[s];
      final length = (to.at - from.at).distance;
      while (next <= gone + length && length > 0) {
        final at = Offset.lerp(from.at, to.at, (next - gone) / length)!;
        canvas
          ..drawCircle(at, to.half * 0.95, glow)
          ..drawCircle(at, to.half * 0.45, core);
        next += gap;
      }
      gone += length;
    }
  }

  /// Where the road reaches a spot: ticked once it is done, with rings
  /// spreading from it while it is the way on.
  void _paintMedal(
    Canvas canvas,
    _RoadPoint point,
    LandmarkState standing,
    double time,
  ) {
    final radius = point.half * 2.6;
    final at = point.at;
    // It lies on the ground, seen from above at a slant.
    Rect disc(double r) =>
        Rect.fromCenter(center: at, width: r * 2, height: r * 1.56);
    final open =
        standing != LandmarkState.locked && standing != LandmarkState.coming;
    if (standing == LandmarkState.next && !state._still) {
      final spread = (time / 1.6) % 1;
      canvas.drawOval(
        disc(radius * (1 + 1.3 * spread)),
        Paint()
          ..color = const Color(0xFFFFE08A)
              .withValues(alpha: 0.6 * (1 - spread)),
      );
    }
    canvas
      ..drawOval(
        disc(radius * 1.08).shift(Offset(0, radius * 0.22)),
        Paint()..color = const Color(0x59201005),
      )
      ..drawOval(
        disc(radius),
        Paint()..color = Color(open ? 0xFFFFF6DC : 0xCCFFFFFF),
      )
      ..drawOval(
        disc(radius * 0.74),
        Paint()
          ..color = switch (standing) {
            LandmarkState.done => const Color(0xFF3C9A44),
            LandmarkState.next ||
            LandmarkState.visited => const Color(0xFFF0A92A),
            LandmarkState.locked ||
            LandmarkState.coming => const Color(0x99AEBCC4),
          },
      );
    if (standing == LandmarkState.done) {
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - radius * 0.34, at.dy)
          ..lineTo(at.dx - radius * 0.08, at.dy + radius * 0.24)
          ..lineTo(at.dx + radius * 0.38, at.dy - radius * 0.26),
        Paint()
          ..color = const Color(0xFFFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = radius * 0.2,
      );
    } else if (standing == LandmarkState.next) {
      canvas.drawOval(
        disc(radius * 0.3),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
  }

  /// The first [part] of [road], 0..1 of its length.
  static List<_RoadPoint> _begin(List<_RoadPoint> road, double part) {
    if (part == 1) return road;
    var left = 0.0;
    for (var s = 1; s < road.length; s++) {
      left += (road[s].at - road[s - 1].at).distance;
    }
    left *= part;
    final result = [road.first];
    for (var s = 1; s < road.length; s++) {
      final from = road[s - 1];
      final to = road[s];
      final length = (to.at - from.at).distance;
      if (length > left) {
        final at = Offset.lerp(from.at, to.at, left / length)!;
        return [...result, (at: at, half: to.half)];
      }
      left -= length;
      result.add(to);
    }
    return result;
  }

  /// The outline of a ribbon along [road], [width] times as wide as it is.
  static Path _ribbon(List<_RoadPoint> road, double width) {
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i < road.length; i++) {
      final along =
          road[math.min(i + 1, road.length - 1)].at -
          road[math.max(i - 1, 0)].at;
      if (along == Offset.zero) continue;
      final side =
          Offset(-along.dy, along.dx) / along.distance * (road[i].half * width);
      left.add(road[i].at + side);
      right.add(road[i].at - side);
    }
    final path = Path();
    if (left.isEmpty) return path;
    // Round where it begins.
    final middle = Offset.lerp(left.first, right.first, 0.5)!;
    final side = left.first - middle;
    final back = Offset(-side.dy, side.dx);
    path.addPolygon([
      ...left,
      ...right.reversed,
      for (var k = 1; k < 8; k++)
        middle -
            side * math.cos(k * math.pi / 8) +
            back * math.sin(k * math.pi / 8),
    ], true);
    return path;
  }

  /// A curve through [points] (Catmull-Rom).
  static List<Offset> _smooth(List<Offset> points) {
    if (points.isEmpty) return const [];
    final result = <Offset>[points.first];
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[math.max(0, i - 1)];
      final b = points[i];
      final c = points[i + 1];
      final d = points[math.min(points.length - 1, i + 2)];
      for (var k = 1; k <= _parts; k++) {
        final t = k / _parts;
        result.add(
          (b * 2 +
                  (c - a) * t +
                  (a * 2 - b * 5 + c * 4 - d) * (t * t) +
                  (b * 3 - a - c * 3 + d) * (t * t * t)) *
              0.5,
        );
      }
    }
    return result;
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.map != map || old.center != center || old.zoom != zoom;
}
