import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The game's drawn interface pieces (made with tool/ui/import_ui.py) and
/// the widgets built from them, so every screen looks like the same game.
abstract final class GameArt {
  static const String _dir = 'assets/images/ui';

  static const String background = '$_dir/background.webp';
  static const String logo = '$_dir/logo.webp';
  static const String panel = '$_dir/panel.webp';
  static const String ribbon = '$_dir/ribbon.webp';
  static const String shelf = '$_dir/shelf.webp';

  /// Plain wood, to fill a bar of any size.
  static const String wood = '$_dir/wood.webp';
  static const String counter = '$_dir/counter.webp';
  static const String roundWood = '$_dir/round_wood.webp';
  static const String roundGreen = '$_dir/round_green.webp';

  static const String settings = '$_dir/icon_settings.webp';
  static const String pause = '$_dir/icon_pause.webp';
  static const String back = '$_dir/icon_back.webp';
  static const String hint = '$_dir/icon_hint.webp';
  static const String sound = '$_dir/icon_sound.webp';
  static const String music = '$_dir/icon_music.webp';
  static const String vibration = '$_dir/icon_vibration.webp';
  static const String coin = '$_dir/icon_coin.webp';
  static const String star = '$_dir/icon_star.webp';
  static const String starEmpty = '$_dir/icon_star_empty.webp';
  static const String bolt = '$_dir/icon_bolt.webp';
  static const String flame = '$_dir/icon_flame.webp';
  static const String gift = '$_dir/icon_gift.webp';
  static const String check = '$_dir/icon_check.webp';
  static const String home = '$_dir/icon_home.webp';
  static const String map = 'assets/images/objects/t01a_rolled_map.webp';
  static const String replay = '$_dir/icon_replay.webp';

  /// Dark brown of text written on parchment.
  static const Color ink = Color(0xFF4A3524);

  /// Warm gold of text written on dark wood.
  static const Color gold = Color(0xFFFFD66B);
}

/// White, bold lettering with a dark edge, readable on any picture: the
/// writing on buttons, ribbons and counters.
TextStyle gameLettering(double size, {Color color = Colors.white}) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w700,
  // The font is variable: its weight comes from the 'wght' axis.
  fontVariations: const [FontVariation('wght', 800)],
  color: color,
  letterSpacing: 0.3,
  shadows: const [
    Shadow(color: Color(0xCC2A1608), offset: Offset(0, 2), blurRadius: 1),
    Shadow(color: Color(0x992A1608), blurRadius: 4),
  ],
);

/// Lettering that looks made of the same stuff as the art under it: a
/// thick edge in a dark shade of that art's colour, a face shading from
/// white to cream like the buttons' gloss, and a drop below for depth.
TextStyle embossedLettering(
  double size, {
  required Color edge,
  List<Color> face = _whiteFace,
}) {
  // A thinner edge than before: the lettering stays light, not heavy.
  final r = size * 0.06;
  return TextStyle(
    // Some places set this style alone, with no family to take over.
    fontFamily: 'Nunito',
    fontSize: size,
    fontWeight: FontWeight.w700,
    fontVariations: const [FontVariation('wght', 850)],
    letterSpacing: size * 0.01,
    height: 1.1,
    foreground: Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: face,
        stops: const [0, 0.45, 1],
      ).createShader(Rect.fromLTWH(0, 0, 0, size * 1.1)),
    shadows: [
      // The edge: the face drawn again all round, a little out. Eight
      // times is enough for an edge this thin; each one is a whole drawing
      // of the text on every frame, which weak phones feel.
      for (var i = 0; i < 8; i++)
        Shadow(
          color: edge,
          offset: Offset(
            math.cos(i * math.pi / 4) * r,
            math.sin(i * math.pi / 4) * r,
          ),
        ),
      // The depth: the edge again, lower.
      Shadow(color: edge, offset: Offset(0, r * 2.2)),
      Shadow(color: edge, offset: Offset(r * 0.7, r * 2)),
      Shadow(color: edge, offset: Offset(-r * 0.7, r * 2)),
      // Hard: a blurred shadow costs a blur on every frame.
      Shadow(color: const Color(0x55000000), offset: Offset(0, r * 3)),
    ],
  );
}

const List<Color> _whiteFace = [Colors.white, Colors.white, Color(0xFFFFEFC2)];

/// The face of lettering on dark wood: bright gold.
const List<Color> goldFace = [
  Color(0xFFFFF6C8),
  Color(0xFFFFE07A),
  Color(0xFFF2B33A),
];

/// The edge of lettering on dark wood.
const Color woodEdge = Color(0xFF2E1808);

/// A picture of the interface, decorative only.
class GameIcon extends StatelessWidget {
  const GameIcon(this.asset, {super.key, this.size = 24});

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    // A missing picture must not break a screen.
    errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
  );
}

/// A drawn frame stretched to any size without stretching its edges: only
/// the part inside [slice] (in the picture's pixels) grows.
class SlicedArt extends StatelessWidget {
  const SlicedArt({
    super.key,
    required this.asset,
    required this.slice,
    required this.pixelsPerPoint,
  });

  /// A wide button: its rounded ends keep their shape.
  const SlicedArt.button(this.asset, {super.key, double height = 58})
    : slice = const Rect.fromLTRB(130, 0, 554, 304),
      pixelsPerPoint = 304 / height;

  const SlicedArt.panel({super.key})
    : asset = GameArt.panel,
      slice = const Rect.fromLTRB(150, 150, 834, 618),
      pixelsPerPoint = 3.5;

  const SlicedArt.counter({super.key, double height = 40})
    : asset = GameArt.counter,
      slice = const Rect.fromLTRB(120, 110, 476, 242),
      pixelsPerPoint = 352 / height;

  final String asset;
  final Rect slice;

  /// How many of the picture's pixels make one logical pixel at the edges.
  final double pixelsPerPoint;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    scale: pixelsPerPoint,
    centerSlice: Rect.fromLTRB(
      slice.left / pixelsPerPoint,
      slice.top / pixelsPerPoint,
      slice.right / pixelsPerPoint,
      slice.bottom / pixelsPerPoint,
    ),
    fit: BoxFit.fill,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const SizedBox.expand(),
  );
}

/// Shrinks a little while pressed, like a real button.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.onPressed, required this.child});

  final VoidCallback? onPressed;
  final Widget child;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: () => _set(false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _down ? 0.92 : 1,
        duration: const Duration(milliseconds: 90),
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.5,
          duration: const Duration(milliseconds: 200),
          child: widget.child,
        ),
      ),
    );
  }
}

enum ArtButtonColor {
  green('$_ui/button_green.webp', Color(0xFF14501C)),
  orange('$_ui/button_orange.webp', Color(0xFF8A3F00)),
  blue('$_ui/button_blue.webp', Color(0xFF123A78));

  const ArtButtonColor(this.asset, this.edge);

  final String asset;

  /// Dark shade of the button: the edge of its lettering.
  final Color edge;
}

const String _ui = 'assets/images/ui';

/// A wide drawn button with its label on it.
class ArtButton extends StatelessWidget {
  const ArtButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = ArtButtonColor.green,
    this.icon,
    this.flipIcon = false,
    this.height = 58,
    this.minWidth = 200,
  });

  final String label;
  final VoidCallback? onPressed;
  final ArtButtonColor color;

  /// An optional picture before the label.
  final String? icon;

  /// The picture drawn mirrored: the back arrow then points forward.
  final bool flipIcon;
  final double height;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: _Pressable(
        onPressed: onPressed,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth),
          child: SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: SlicedArt.button(color.asset, height: height),
                ),
                Padding(
                  // The art's lower edge is its shadow: centre on the face.
                  padding: EdgeInsets.fromLTRB(
                    height * 0.5,
                    0,
                    height * 0.5,
                    height * 0.12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      if (icon != null)
                        Transform.flip(
                          flipX: flipIcon,
                          child: GameIcon(icon, size: height * 0.5),
                        ),
                      // A label too long for the room (narrow screens,
                      // large system fonts) shrinks instead of overflowing.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: embossedLettering(
                              height * 0.32,
                              edge: color.edge,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A round drawn button with a picture on it.
class ArtIconButton extends StatelessWidget {
  const ArtIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 50,
    this.green = false,
    this.picture,
  });

  final String icon;

  /// Drawn instead of [icon] when set: a picture painted in code.
  final Widget? picture;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  /// The green base instead of the wooden one.
  final bool green;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: _Pressable(
          onPressed: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                GameIcon(
                  green ? GameArt.roundGreen : GameArt.roundWood,
                  size: size,
                ),
                picture == null
                    ? GameIcon(icon, size: size * 0.55)
                    : SizedBox.square(dimension: size * 0.6, child: picture),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Goes back a page: a drawn back arrow on a wooden button.
class ArtBackButton extends StatelessWidget {
  const ArtBackButton({super.key, this.size = 50});

  final double size;

  @override
  Widget build(BuildContext context) => ArtIconButton(
    icon: GameArt.back,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    size: size,
    onPressed: () => Navigator.maybePop(context),
  );
}

/// A value on a dark wooden counter, with its picture.
class ArtCounter extends StatelessWidget {
  const ArtCounter({
    super.key,
    required this.icon,
    required this.child,
    this.height = 40,
  });

  final String icon;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: SlicedArt.counter(height: height)),
          Padding(
            padding: EdgeInsets.fromLTRB(
              height * 0.36,
              0,
              height * 0.42,
              height * 0.06,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                GameIcon(icon, size: height * 0.62),
                // A long line shrinks to fit rather than overflow.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DefaultTextStyle(
                      style: embossedLettering(
                        height * 0.42,
                        edge: woodEdge,
                        face: goldFace,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A red ribbon with a title on it.
class ArtRibbon extends StatelessWidget {
  const ArtRibbon(this.title, {super.key, this.width = 280});

  final String title;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 408 / 1076;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: GameIcon(GameArt.ribbon, size: width)),
          Padding(
            // The ribbon's face is its upper part; the folds hang below.
            padding: EdgeInsets.fromLTRB(
              width * 0.18,
              0,
              width * 0.18,
              height * 0.3,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: embossedLettering(
                  width * 0.09,
                  edge: const Color(0xFF6E1410),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Parchment in a wooden frame: the window of every dialog. Its content is
/// written in dark ink.
class ArtPanel extends StatelessWidget {
  const ArtPanel({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inked = theme.copyWith(
      textTheme: theme.textTheme.apply(
        bodyColor: GameArt.ink,
        displayColor: GameArt.ink,
      ),
      colorScheme: theme.colorScheme.copyWith(
        onSurface: GameArt.ink,
        onSurfaceVariant: const Color(0xFF6B5440),
        primary: const Color(0xFF9A6B00),
      ),
    );
    return Stack(
      children: [
        const Positioned.fill(child: SlicedArt.panel()),
        Padding(
          padding: padding ?? const EdgeInsets.fromLTRB(48, 44, 48, 44),
          child: Theme(
            data: inked,
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: GameArt.ink),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

/// The old city behind the menus.
class MenuBackground extends StatelessWidget {
  const MenuBackground({super.key, required this.child, this.dim = 0});

  final Widget child;

  /// How much darker the picture is, 0 to 1: more for screens with a lot
  /// of writing on them.
  final double dim;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          GameArt.background,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF2A1E12)),
        ),
        if (dim > 0) ColoredBox(color: Colors.black.withValues(alpha: dim)),
        child,
      ],
    );
  }
}

/// Lays [child] out at a comfortable width and, where the screen is too
/// small for it, shrinks it all of a piece: a window keeps its look and
/// always leaves some of the screen around it.
class FitOnScreen extends StatelessWidget {
  const FitOnScreen({
    super.key,
    required this.child,
    this.maxWidth = 460,
    this.minWidth = 340,
    this.widthShare = 0.92,
    this.heightShare = 0.86,
  });

  final Widget child;

  /// The width [child] is laid out at, at most and at least; below
  /// [minWidth] it is shrunk instead of squeezed.
  final double maxWidth;
  final double minWidth;

  /// How much of the screen's width and height the window may take.
  final double widthShare;
  final double heightShare;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = Size(
          constraints.maxWidth * widthShare,
          constraints.maxHeight * heightShare,
        );
        final width = room.width.clamp(minWidth, maxWidth);
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints.loose(room),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    );
  }
}
