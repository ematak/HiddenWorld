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

/// Asks for a hint: a round button with, on its corner, how many hints the
/// player holds, or a "+" when there are none and a tap offers more.
class HintButton extends StatelessWidget {
  const HintButton({
    super.key,
    required this.onPressed,
    this.size = defaultSize,
    this.hints = 0,
  });

  /// Hints held: from chests and packs.
  final int hints;
  final VoidCallback? onPressed;
  final double size;

  static const double defaultSize = 62;

  @override
  Widget build(BuildContext context) {
    final badge = size * 0.46;
    // The badge stands out over the corner; the box is as wide on both
    // sides, so the button is in its middle.
    final out = badge * 0.3;
    // The whole square takes the tap, the badge too: a tap there would
    // otherwise fall through to the scene and count as a miss.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: SizedBox(
        width: size + 2 * out,
        height: size + out,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: out,
              bottom: 0,
              child: ArtIconButton(
                icon: GameArt.hint,
                tooltip: 'İpucu',
                green: true,
                size: size,
                onPressed: onPressed,
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: IgnorePointer(
                child: Container(
                  constraints: BoxConstraints(minWidth: badge),
                  height: badge,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hints > 0
                        ? const Color(0xFFD84315)
                        : const Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(badge),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    hints > 0 ? '$hints' : '+',
                    style: gameLettering(badge * 0.6),
                  ),
                ),
              ),
            ),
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
