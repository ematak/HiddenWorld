import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/game_ui.dart';

/// The three menu pages and the bar under them that stays put while they
/// change. The pages are kept built side by side, so changing one is
/// instant: nothing is laid out again, nothing loads.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  /// The tabs' order: the bar shows them the same way.
  static const int storeTab = 0;
  static const int homeTab = 1;
  static const int settingsTab = 2;

  final StatefulNavigationShell shell;

  void _open(int tab) =>
      // Tapped again, a tab goes back to its first page.
      shell.goBranch(tab, initialLocation: tab == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final onHome = shell.currentIndex == homeTab;
    return PopScope(
      // The back button walks from the other pages to home, and only from
      // home out of the game.
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(homeTab);
      },
      child: Scaffold(
        bottomNavigationBar: MainTabBar(
          current: shell.currentIndex,
          onSelected: _open,
        ),
        body: shell,
      ),
    );
  }
}

/// The bar at the foot of the menus: the store, home and settings. The page
/// shown sits raised on a lit tile.
///
/// It changes in one frame, without a slide: while anything moves, the
/// whole page above is drawn again on every frame, and on weak phones the
/// menus' pages take longer than a frame to draw.
class MainTabBar extends StatelessWidget {
  const MainTabBar({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final int current;
  final ValueChanged<int> onSelected;

  static const double height = 76;

  /// How far the lit tile stands over the bar.
  static const double rise = 14;

  static const _items = [
    (icon: GameArt.coin, label: 'Mağaza'),
    (icon: GameArt.home, label: 'Ana Sayfa'),
    (icon: GameArt.settings, label: 'Ayarlar'),
  ];

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    return RepaintBoundary(
      child: SizedBox(
        height: height + inset,
        child: LayoutBuilder(
          builder: (context, box) {
            final slot = box.maxWidth / _items.length;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(child: _BarWood()),
                Positioned(
                  left: slot * current + 8,
                  width: slot - 16,
                  top: -rise,
                  bottom: inset + 6,
                  child: const _LitTile(),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: -rise,
                  bottom: inset,
                  child: Row(
                    children: [
                      for (final (i, item) in _items.indexed)
                        Expanded(
                          child: _Item(
                            icon: item.icon,
                            label: item.label,
                            here: i == current,
                            onTap: () => onSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BarWood extends StatelessWidget {
  const _BarWood();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF6B4528), Color(0xFF3A2414)],
      ),
      border: Border(top: BorderSide(color: Color(0xFFE0B84E), width: 3)),
      // Hard shadows: a blurred one costs every frame the bar moves.
      boxShadow: [BoxShadow(color: Color(0x66000000), offset: Offset(0, -2))],
    ),
  );
}

/// Under the page shown.
class _LitTile extends StatelessWidget {
  const _LitTile();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB07A44), Color(0xFF5A3A22)],
      ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE0B84E), width: 2.5),
      boxShadow: const [
        BoxShadow(color: Color(0x99000000), offset: Offset(0, 3)),
      ],
    ),
  );
}

/// The bar's lettering: the game's, with a hard shadow instead of a soft
/// one, which would be drawn again on every frame the bar moves.
TextStyle _lettering(bool here) =>
    gameLettering(15, color: here ? GameArt.gold : Colors.white).copyWith(
      shadows: const [Shadow(color: Color(0xCC2A1608), offset: Offset(0, 2))],
    );

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.here,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool here;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: here,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Transform.translate(
          // The page shown stands up, the others sit in the bar.
          offset: Offset(0, here ? 0 : MainTabBar.rise * 0.6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GameIcon(icon, size: here ? 42 : 34),
              const SizedBox(height: 4),
              FittedBox(child: Text(label, style: _lettering(here))),
            ],
          ),
        ),
      ),
    );
  }
}
