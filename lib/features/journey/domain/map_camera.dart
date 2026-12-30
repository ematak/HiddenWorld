import 'dart:math' as math;
import 'dart:ui';

/// Where the map is looked at from: which point is in the middle, how close,
/// and how far near things slide against far ones, which is what gives the
/// drawn map its depth. The shader does the same sum for the picture.
class MapCamera {
  const MapCamera({
    required this.view,
    required this.aspect,
    this.center = const Offset(0.5, 0.5),
    this.zoom = 1,
    this.sway = Offset.zero,
  });

  static const double maxZoom = 2.2;

  /// The nearness that stays in place.
  static const double focus = 0.45;

  /// The map is a little larger than the view even at its smallest, so the
  /// sliding never shows its edge.
  static const double _spare = 1.07;

  /// The most a point slides, in parts of the map.
  static const double _reach = 0.05;

  final Size view;

  /// The map's height for a width of 1.
  final double aspect;

  /// The point of the map in the middle of the view, 0..1.
  final Offset center;
  final double zoom;

  /// A slow movement of the eye on its own, -1..1 each way.
  final Offset sway;

  /// The whole map's size on the screen.
  Size get extent {
    final width = math.max(view.width, view.height / aspect) * _spare * zoom;
    return Size(width, width * aspect);
  }

  /// How far the nearest point slides, in parts of the map.
  Offset get tilt => Offset(
    ((center.dx - 0.5) * 0.35 + sway.dx * 0.016).clamp(-_reach, _reach),
    ((center.dy - 0.5) * 0.05 + sway.dy * 0.006).clamp(-_reach / 2, _reach / 2),
  );

  /// Where the map's [point] shows in the view, given how near it is.
  Offset project(Offset point, double nearness) {
    final flat = point - tilt * (nearness - focus) - center;
    return Offset(
      flat.dx * extent.width + view.width / 2,
      flat.dy * extent.height + view.height / 2,
    );
  }

  /// This camera looking at [center] from [zoom], kept over the map.
  MapCamera lookingAt(Offset center, double zoom) {
    final near = MapCamera(
      view: view,
      aspect: aspect,
      zoom: zoom.clamp(1, maxZoom),
      sway: sway,
    );
    final size = near.extent;
    // What the sliding may bring in from beyond the view.
    const slack = _reach * (1 - focus);
    double keep(double at, double view, double extent, double slack) {
      final edge = math.min(0.5, view / extent / 2 + slack);
      return at.clamp(edge, 1 - edge);
    }

    return MapCamera(
      view: view,
      aspect: aspect,
      zoom: near.zoom,
      sway: sway,
      center: Offset(
        keep(center.dx, view.width, size.width, slack),
        keep(center.dy, view.height, size.height, slack / 2),
      ),
    );
  }

  /// This camera moved as little as it takes for a sign to be in sight and
  /// off all [covers], what lies over the map; closer when moving is not
  /// enough, as near the map's edges. [signAt] tells where the sign shows for
  /// a camera. Unmoved when there is no such place.
  MapCamera showing(Rect Function(MapCamera camera) signAt, List<Rect> covers) {
    for (var closer = zoom; closer <= maxZoom; closer += 0.1) {
      final moved = lookingAt(center, closer)._moved(signAt, covers);
      if (moved != null) return moved;
    }
    return this;
  }

  MapCamera? _moved(Rect Function(MapCamera camera) signAt, List<Rect> covers) {
    final whole = Offset.zero & view;
    bool free(Rect sign) =>
        whole.contains(sign.topLeft) &&
        whole.contains(sign.bottomRight) &&
        !covers.any(sign.overlaps);

    final sign = signAt(this);
    if (free(sign)) return this;
    // A little more than needed: near and far slide differently on the way.
    const more = 4.0;
    final across = [
      0.0,
      more - sign.left,
      view.width - more - sign.right,
      for (final cover in covers) ...[
        cover.right + more - sign.left,
        cover.left - more - sign.right,
      ],
    ];
    final down = [
      0.0,
      more - sign.top,
      view.height - more - sign.bottom,
      for (final cover in covers) ...[
        cover.bottom + more - sign.top,
        cover.top - more - sign.bottom,
      ],
    ];
    final moves = [
      for (final dx in across)
        for (final dy in down) Offset(dx, dy),
    ]..sort((a, b) => a.distanceSquared.compareTo(b.distanceSquared));
    for (final move in moves) {
      final moved = lookingAt(
        center - Offset(move.dx / extent.width, move.dy / extent.height),
        zoom,
      );
      if (free(signAt(moved))) return moved;
    }
    return null;
  }

  MapCamera swayed(Offset sway) => MapCamera(
    view: view,
    aspect: aspect,
    center: center,
    zoom: zoom,
    sway: sway,
  );
}
