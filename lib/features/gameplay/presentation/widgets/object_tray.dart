import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../level/domain/level.dart';
import '../../domain/game_session.dart';
import '../../domain/tray_order.dart';

/// Strip listing the objects to find: a picture of each, as it looks in
/// the scene, standing on the wood; a long press shows its name.
/// Objects near each other in the scene are never next to each other here,
/// at any time of the play (see [trayOrder]). Found ones are ticked, dimmed
/// and moved to the end, so what is left to find stays in view.
class ObjectTray extends StatefulWidget {
  const ObjectTray({
    super.key,
    required this.session,
    this.pending = const {},
    this.itemKeys = const {},
    this.controller,
  });

  /// Scrolls the list; lets the screen bring it back to the start.
  final ScrollController? controller;

  /// Height the tray takes in the bottom bar.
  static const double height = 80;

  final GameSession session;

  /// Found objects still on their way to the list: shown as not found
  /// until they land.
  final Set<String> pending;

  /// Keys for the items, by object id, so a flying object can find its
  /// card. Objects without one get a plain key.
  final Map<String, GlobalKey> itemKeys;

  @override
  State<ObjectTray> createState() => _ObjectTrayState();
}

class _ObjectTrayState extends State<ObjectTray> {
  late List<HiddenObject> _order = _listed();

  bool _isDone(HiddenObject object) =>
      widget.session.isFound(object) && !widget.pending.contains(object.id);

  // Seeded by the play's start, so a fresh list keeps the same order.
  List<HiddenObject> _listed() => trayOrder(
    widget.session.level,
    math.Random(widget.session.startedAt.microsecondsSinceEpoch),
    found: _done(widget),
  );

  static List<String> _done(ObjectTray tray) => [
    for (final id in tray.session.foundIds)
      if (!tray.pending.contains(id)) id,
  ];

  /// The list is worked out again only when it changes, not on every build.
  @override
  void didUpdateWidget(ObjectTray old) {
    super.didUpdateWidget(old);
    if (old.session.startedAt != widget.session.startedAt ||
        old.session.level != widget.session.level ||
        !listEquals(_done(old), _done(widget))) {
      _order = _listed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final targets = _order;
    return SizedBox(
      height: ObjectTray.height,
      child: ListView.separated(
        controller: widget.controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        itemCount: targets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 4),
        itemBuilder: (context, index) {
          final object = targets[index];
          final found = _isDone(object);
          final icon = object.icon;
          return AnimatedOpacity(
            key: widget.itemKeys[object.id] ?? ValueKey(object.id),
            opacity: found ? 0.55 : 1,
            duration: const Duration(milliseconds: 250),
            child: icon == null
                ? _TextItem(object: object, found: found)
                : _PictureItem(object: object, icon: icon, found: found),
          );
        },
      ),
    );
  }
}

/// Size of one item.
const _item = 68.0;

/// The panel under the scene: the list on dark warm wood under a brass
/// rim. [accent] colours the rim for harder levels. [topRoom] between the
/// rim and the list leaves room for buttons standing on the rim.
class TrayPanel extends StatelessWidget {
  const TrayPanel({
    super.key,
    required this.child,
    this.accent,
    this.topRoom = 0,
  });

  final Widget child;
  final Color? accent;
  final double topRoom;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFF4A2F1B),
        boxShadow: [
          // A dark line over the rim, not a blur: cheap to draw.
          BoxShadow(color: Color(0x66000000), offset: Offset(0, -1.5)),
        ],
      ),
      // The rim goes over the wood.
      position: DecorationPosition.background,
      child: Stack(
        children: [
          // Planks of the wood art, each the panel's width, one over
          // another: sharp and seamless, where one plank stretched over the
          // whole panel was blurred.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(GameArt.wood),
                  fit: BoxFit.fitWidth,
                  repeat: ImageRepeat.repeatY,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
          // Darker and warmer, so the framed pictures stand out.
          const Positioned.fill(child: ColoredBox(color: Color(0x704A2208))),
          // The brass rim along the top, with a light line under it.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Column(
              children: [
                SizedBox(
                  height: 3,
                  width: double.infinity,
                  child: ColoredBox(color: accent ?? const Color(0xFFD9A441)),
                ),
                const SizedBox(
                  height: 1,
                  width: double.infinity,
                  child: ColoredBox(color: Color(0x66FFE3A0)),
                ),
              ],
            ),
          ),
          Padding(
            // Under the rim.
            padding: EdgeInsets.only(top: 4 + topRoom),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// An object's picture in a simple frame: a soft light tile edged in gold.
class _PictureItem extends StatelessWidget {
  const _PictureItem({
    required this.object,
    required this.icon,
    required this.found,
  });

  final HiddenObject object;
  final String icon;
  final bool found;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: object.name,
      triggerMode: TooltipTriggerMode.longPress,
      child: Center(
        child: SizedBox.square(
          dimension: _item,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0x40FFF1D0),
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  border: Border.fromBorderSide(
                    BorderSide(color: Color(0xCCE0B84E), width: 1.5),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(7),
                child: Image.asset(
                  icon,
                  fit: BoxFit.contain,
                  semanticLabel: object.name,
                  // A missing picture must not break the tray: a long
                  // press still names it.
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
              ),
              if (found)
                const Align(
                  alignment: Alignment.bottomRight,
                  child: GameIcon(GameArt.check, size: 24),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextItem extends StatelessWidget {
  const _TextItem({required this.object, required this.found});

  final HiddenObject object;
  final bool found;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Chip(
        avatar: found ? Icon(Icons.check, color: colors.primary) : null,
        label: Text(
          object.name,
          style: TextStyle(
            decoration: found ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}
