import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';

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
  });

  /// The picture, one of [GameArt]'s icons.
  final String icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => ArtIconButton(
    icon: icon,
    tooltip: tooltip,
    onPressed: onPressed,
    size: size,
  );
}

/// Buys a hint: a big round button that floats over the scene, with the
/// price on it so the cost is never a surprise.
class HintButton extends StatelessWidget {
  const HintButton({super.key, required this.cost, required this.onPressed});

  final int cost;
  final VoidCallback? onPressed;

  static const double size = 62;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: ArtIconButton(
              icon: GameArt.hint,
              tooltip: 'İpucu',
              green: true,
              size: size,
              onPressed: onPressed,
            ),
          ),
          // The price, on a coin tag at the button's foot.
          Positioned(
            right: -6,
            bottom: 0,
            child: IgnorePointer(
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
                    Text(
                      '$cost',
                      style: gameLettering(13, color: GameArt.gold),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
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
