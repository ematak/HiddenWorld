import 'package:material_ui/material_ui.dart';

/// Three stars, the first [stars] of them filled.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.stars, this.size = 20});

  static const int maxStars = 3;

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: '$stars / $maxStars yıldız',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < maxStars; i++)
            Icon(
              i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: color,
            ),
        ],
      ),
    );
  }
}
