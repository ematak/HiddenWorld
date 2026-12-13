import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../level/domain/level.dart';
import '../../domain/game_session.dart';
import '../../domain/tray_order.dart';

/// Strip listing the objects to find: a picture of each, as it looks in
/// the scene, with its name under it.
/// Objects next to each other in the scene are not next to each other here
/// (see [trayOrder]); the order is fixed for the whole play. Found ones are
/// ticked, dimmed and moved to the end, so what is left to find stays in
/// view.
class ObjectTray extends StatelessWidget {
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
  static const double height = 100;

  final GameSession session;

  /// Found objects still on their way to the list: shown as not found
  /// until they land.
  final Set<String> pending;

  /// Keys for the items, by object id, so a flying object can find its
  /// card. Objects without one get a plain key.
  final Map<String, GlobalKey> itemKeys;

  bool _isDone(HiddenObject object) =>
      session.isFound(object) && !pending.contains(object.id);

  @override
  Widget build(BuildContext context) {
    // Seeded by the play's start, so every rebuild keeps the same order.
    final listed = trayOrder(
      session.level,
      math.Random(session.startedAt.microsecondsSinceEpoch),
    );
    final targets = [
      ...listed.where((object) => !_isDone(object)),
      ...listed.where(_isDone),
    ];
    return SizedBox(
      height: height,
      child: ListView.separated(
        controller: controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        itemCount: targets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final object = targets[index];
          final found = _isDone(object);
          final icon = object.icon;
          return AnimatedOpacity(
            key: itemKeys[object.id] ?? ValueKey(object.id),
            opacity: found ? 0.45 : 1,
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

const _cardColor = Color(0xFFF6EEDF);
const _cardWidth = 76.0;

/// Dark warm brown: reads on the light card.
const _nameColor = Color(0xFF4A3524);
const _cardEdge = Color(0xFFD8C3A0);

class _PictureItem extends StatelessWidget {
  const _PictureItem({
    required this.object,
    required this.icon,
    required this.found,
  });

  final HiddenObject object;
  final String icon;
  final bool found;

  Widget _picture() => Image.asset(
    icon,
    fit: BoxFit.contain,
    semanticLabel: object.name,
    // A missing picture must not break the tray: the name still shows.
    errorBuilder: (_, _, _) => const SizedBox.expand(),
  );

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: object.name,
      triggerMode: TooltipTriggerMode.longPress,
      child: Container(
        width: _cardWidth,
        padding: const EdgeInsets.fromLTRB(5, 5, 5, 3),
        // A light card on the dark bar, like a sticker: the picture stands
        // out whatever its colours.
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _cardEdge, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                Expanded(child: _picture()),
                const SizedBox(height: 2),
                ExcludeSemantics(
                  child: Text(
                    object.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                      color: _nameColor,
                    ),
                  ),
                ),
              ],
            ),
            if (found)
              Align(
                alignment: Alignment.bottomRight,
                child: const GameIcon(GameArt.check, size: 24),
              ),
          ],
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
