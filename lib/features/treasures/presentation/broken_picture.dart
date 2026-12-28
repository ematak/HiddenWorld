import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A picture broken into [count] pieces round its middle: the [found] ones
/// are there, the others only a dark shape. The [fresh] one flies in, and
/// with the last one the cracks close in a flash of gold.
class BrokenPicture extends StatefulWidget {
  const BrokenPicture({
    super.key,
    required this.picture,
    required this.count,
    required this.found,
    this.fresh,
    required this.size,
  });

  final String picture;
  final int count;
  final Set<int> found;
  final int? fresh;
  final double size;

  @override
  State<BrokenPicture> createState() => _BrokenPictureState();
}

class _BrokenPictureState extends State<BrokenPicture>
    with SingleTickerProviderStateMixin {
  late final AnimationController _joining = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
    value: widget.fresh == null ? 1 : 0,
  );

  late final Animation<double> _flight = CurvedAnimation(
    parent: _joining,
    curve: const Interval(0.1, 0.55, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _closing = CurvedAnimation(
    parent: _joining,
    curve: const Interval(0.6, 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _joining.value = 1;
    } else if (!_joining.isCompleted && !_joining.isAnimating) {
      _joining.forward();
    }
  }

  @override
  void dispose() {
    _joining.dispose();
    super.dispose();
  }

  Widget get _image => Image.asset(
    widget.picture,
    width: widget.size,
    height: widget.size,
    cacheWidth: (widget.size * MediaQuery.devicePixelRatioOf(context)).round(),
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => SizedBox.square(dimension: widget.size),
  );

  Widget _pieces(Set<int> pieces) =>
      ClipPath(clipper: _PiecesClipper(pieces, widget.count), child: _image);

  @override
  Widget build(BuildContext context) {
    final whole = widget.found.length == widget.count;
    final fresh = widget.fresh;
    if (whole && fresh == null) return _image;
    final lying = {...widget.found}..remove(fresh);
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Opacity(
            opacity: 0.5,
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Color(0xFF2A1A10),
                BlendMode.srcIn,
              ),
              child: _image,
            ),
          ),
          if (lying.isNotEmpty) _pieces(lying),
          if (fresh != null)
            AnimatedBuilder(
              animation: _flight,
              builder: (_, child) {
                final away = 1 - _flight.value;
                return Opacity(
                  opacity: math.min(1, _flight.value * 3),
                  child: Transform.translate(
                    offset: Offset(0, widget.size * 0.9 * away),
                    child: Transform.rotate(
                      angle: away * 1.6,
                      child: Transform.scale(
                        scale: 1 + away * 0.5,
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              child: _pieces({fresh}),
            ),
          if (whole) ...[
            FadeTransition(opacity: _closing, child: _image),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _closing,
                  builder: (_, _) {
                    final glow = math.sin(_closing.value * math.pi);
                    return Transform.scale(
                      scale: 1.1 + 0.4 * _closing.value,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              Color.fromRGBO(255, 224, 130, 0.85 * glow),
                              const Color(0x00FFE082),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PiecesClipper extends CustomClipper<Path> {
  const _PiecesClipper(this.pieces, this.count);

  final Set<int> pieces;
  final int count;

  @override
  Path getClip(Size size) {
    final path = Path();
    for (final piece in pieces) {
      path.addPath(piecePath(piece, count, size.width), Offset.zero);
    }
    return path;
  }

  @override
  bool shouldReclip(_PiecesClipper old) =>
      old.count != count ||
      old.pieces.length != pieces.length ||
      !old.pieces.containsAll(pieces);
}

/// Piece [index] of a picture of [size] broken into [count]: what lies
/// between two jagged cracks from the middle to beyond the edge. Drawn back
/// from its neighbours a little, so the cracks show.
Path piecePath(int index, int count, double size) {
  final from = _crack(index, count);
  final to = _crack((index + 1) % count, count);
  final start = _angle(index, count);
  final end =
      _angle((index + 1) % count, count) +
      (index + 1 == count ? 2 * math.pi : 0);
  final middle = (start + end) / 2;
  final back = Offset.fromDirection(middle, 0.01);
  final points = [
    ...from,
    // Round the outside, clear of the corners.
    for (var i = 0; i <= 8; i++)
      Offset.fromDirection(start + (end - start) * i / 8, 1.2),
    ...to.reversed,
  ];
  return Path()..addPolygon([
    for (final point in points) (const Offset(0.5, 0.5) + point + back) * size,
  ], true);
}

/// The way crack [i] goes. Evenly round, but never quite.
double _angle(int i, int count) =>
    (i + 0.22 * math.sin(i * 12.9 + count)) * 2 * math.pi / count - math.pi / 2;

/// Crack [i], from the middle outwards, round (0, 0).
List<Offset> _crack(int i, int count) {
  final way = Offset.fromDirection(_angle(i, count));
  final across = Offset(-way.dy, way.dx);
  return [
    Offset.zero,
    for (var step = 1; step <= 6; step++)
      way * (step * 0.12) +
          across *
              (0.018 * math.sin(i * 7.3 + step * 2.4) * (step > 1 ? 1 : 0)),
  ];
}
