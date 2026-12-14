import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import 'binoculars_icon.dart';

/// A dark wooden counter that keeps HUD items readable over any scene.
class HudPill extends StatelessWidget {
  const HudPill({super.key, required this.child});

  final Widget child;

  static const double height = 42;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          const Positioned.fill(child: SlicedArt.counter(height: height)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              widthFactor: 1,
              child: DefaultTextStyle.merge(
                style: embossedLettering(17, edge: woodEdge, face: goldFace),
                child: IconTheme.merge(
                  data: const IconThemeData(color: GameArt.gold),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Round wooden HUD button with a drawn picture.
class HudIconButton extends StatelessWidget {
  const HudIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 50,
    this.picture,
    this.green = false,
  });

  /// The picture, one of [GameArt]'s icons.
  final String icon;

  /// Drawn instead of [icon] when set.
  final Widget? picture;

  /// The green base, for a button that is switched on.
  final bool green;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => ArtIconButton(
    icon: icon,
    tooltip: tooltip,
    onPressed: onPressed,
    size: size,
    picture: picture,
    green: green,
  );
}

/// Buys a hint: a big round button that floats over the scene, with the
/// price on it so the cost is never a surprise.
class HintButton extends StatelessWidget {
  const HintButton({
    super.key,
    required this.cost,
    required this.onPressed,
    this.size = defaultSize,
    this.priceBeside = false,
  });

  final int cost;
  final VoidCallback? onPressed;
  final double size;

  /// The price on a tag coming out from behind the button, one piece with
  /// it, rather than on its foot: for a small button, which the tag would
  /// cover.
  final bool priceBeside;

  static const double defaultSize = 62;

  @override
  Widget build(BuildContext context) {
    // The whole square takes the tap, the price tag too: a tap there
    // used to fall through to the scene and count as a miss.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: _buildFace(),
    );
  }

  Widget _buildFace() {
    final button = ArtIconButton(
      icon: GameArt.hint,
      tooltip: 'İpucu',
      green: true,
      size: size,
      onPressed: onPressed,
    );
    if (priceBeside) {
      return Stack(
        alignment: Alignment.centerLeft,
        children: [
          Padding(
            padding: EdgeInsets.only(left: size / 2),
            child: IgnorePointer(
              child: Container(
                height: size * 0.62,
                padding: EdgeInsets.only(left: size / 2 + 4, right: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFF5A3A22),
                  borderRadius: BorderRadius.horizontal(
                    right: Radius.circular(size),
                  ),
                  border: Border.all(color: const Color(0xFFE0B84E), width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    const GameIcon(GameArt.coin, size: 16),
                    Text(
                      '$cost',
                      style: gameLettering(14, color: GameArt.gold),
                    ),
                  ],
                ),
              ),
            ),
          ),
          button,
        ],
      );
    }
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, top: 0, child: button),
          // The price, on a coin tag at the button's foot.
          Positioned(right: -6, bottom: 0, child: _priceTag()),
        ],
      ),
    );
  }

  Widget _priceTag() {
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.fromLTRB(3, 1, 7, 1),
        decoration: BoxDecoration(
          color: const Color(0xFF5A3A22),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0B84E), width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            const GameIcon(GameArt.coin, size: 16),
            Text('$cost', style: gameLettering(13, color: GameArt.gold)),
          ],
        ),
      ),
    );
  }
}

/// Starts and stops the camera's tour of the scene: a small round button
/// beside the [HintButton]. Wooden while idle, green while touring.
class TourButton extends StatelessWidget {
  const TourButton({
    super.key,
    required this.touring,
    required this.onPressed,
    this.size = defaultSize,
  });

  static const double defaultSize = 42;

  final bool touring;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ArtIconButton(
      icon: GameArt.hint,
      picture: const BinocularsIcon(),
      tooltip: touring ? 'Gezmeyi bitir' : 'Sahneyi gez',
      green: touring,
      size: size,
      onPressed: onPressed,
    );
  }
}

/// The play's points.
class ScorePill extends StatelessWidget {
  const ScorePill({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return HudPill(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [const GameIcon(GameArt.bolt, size: 22), Text('$score')],
      ),
    );
  }
}
