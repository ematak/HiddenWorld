import 'package:material_ui/material_ui.dart';

import 'game_ui.dart';

/// Three stars, the first [stars] of them filled.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.stars,
    this.size = 20,
    this.reveal,
  });

  static const int maxStars = 3;

  final int stars;
  final double size;

  /// When given, the filled stars pop in one after the other as it runs
  /// from 0 to 1; the empty ones wait, dim, from the start.
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    final reveal = this.reveal;
    return Semantics(
      label: '$stars / $maxStars yıldız',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < maxStars; i++)
            if (reveal == null || i >= stars)
              GameIcon(i < stars ? GameArt.star : GameArt.starEmpty, size: size)
            else
              _PoppingStar(
                size: size,
                // The middle star stands a little higher, like a podium.
                lift: i == 1 ? size * 0.15 : 0,
                animation: CurvedAnimation(
                  parent: reveal,
                  curve: Interval(
                    i / maxStars,
                    (i + 1) / maxStars,
                    curve: Curves.elasticOut,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// A star that grows out of its empty outline with a bounce and a spin.
class _PoppingStar extends StatelessWidget {
  const _PoppingStar({
    required this.size,
    required this.lift,
    required this.animation,
  });

  final double size;
  final double lift;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, -lift),
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GameIcon(GameArt.starEmpty, size: size),
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final t = animation.value;
                return Opacity(
                  opacity: t.clamp(0, 1),
                  child: Transform.rotate(
                    angle: (1 - t) * -0.8,
                    child: Transform.scale(
                      scale: t.clamp(0, 2) * 1.0,
                      child: child,
                    ),
                  ),
                );
              },
              child: GameIcon(GameArt.star, size: size),
            ),
          ],
        ),
      ),
    );
  }
}
