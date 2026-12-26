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
  const MapSign({required this.point, required this.child, this.below = false});

  final Offset point;
  final bool below;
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

  late Offset _center = widget.start;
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
          _from = here ? _center : old.target!;
          _fromZoom = here ? _zoom : _closeUp;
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
      _center = target;
      _zoom = _closeUp;
    }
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
        _center = Offset.lerp(_from, target, eased)!;
        _zoom = _fromZoom + (_closeUp - _fromZoom) * eased;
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
                      child: sign.child,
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

  final _ReliefMapState state;
  final ReliefMap map;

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

  /// Dots along the one way through all the spots: gold as far as the player
  /// has ever come, pale beyond; toward the next place they walk.
  void _paintRoad(Canvas canvas, MapCamera camera, double time) {
    final scale = camera.extent.width / 420;
    final gap = 11.0 * scale;
    final edge = Paint()..color = const Color(0xB3341F10);
    final gold = Paint()..color = const Color(0xFFFFD66B);
    final pale = Paint()..color = const Color(0x8CFFFFFF);
    Offset? last;
    final farthest = map.states.lastIndexWhere(
      (state) => switch (state) {
        LandmarkState.done ||
        LandmarkState.visited ||
        LandmarkState.next => true,
        LandmarkState.locked || LandmarkState.coming => false,
      },
    );
    for (final (i, landmark) in map.spots.indexed) {
      final walking = map.states[i] == LandmarkState.next;
      final reached = i <= farthest;
      final way = [?last, ...landmark.road];
      last = landmark.road.lastOrNull ?? last;
      if (way.length < 2) continue;
      final points = [
        for (final p in _smooth(way)) camera.project(p, map.art.nearnessAt(p)),
      ];
      // The way to a new place grows with the flight.
      var end = double.infinity;
      if (walking && i == farthest) {
        var length = 0.0;
        for (var s = 1; s < points.length; s++) {
          length += (points[s] - points[s - 1]).distance;
        }
        end = length * ((state._sinceFlight - 0.6) / 2).clamp(0.0, 1.0);
      }
      var next = walking ? (time * 14 * scale) % gap : gap / 2;
      var gone = 0.0;
      for (var s = 1; s < points.length; s++) {
        final from = points[s - 1];
        final to = points[s];
        final length = (to - from).distance;
        while (next <= gone + length && next <= end && length > 0) {
          final at = Offset.lerp(from, to, (next - gone) / length)!;
          if (reached) canvas.drawCircle(at, 3.4 * scale, edge);
          canvas.drawCircle(
            at,
            (reached ? 2.4 : 1.8) * scale,
            reached ? gold : pale,
          );
          next += gap;
        }
        gone += length;
      }
    }
  }

  /// A curve through [points] (Catmull-Rom).
  static List<Offset> _smooth(List<Offset> points) {
    const parts = 8;
    final result = <Offset>[points.first];
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[math.max(0, i - 1)];
      final b = points[i];
      final c = points[i + 1];
      final d = points[math.min(points.length - 1, i + 2)];
      for (var k = 1; k <= parts; k++) {
        final t = k / parts;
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
