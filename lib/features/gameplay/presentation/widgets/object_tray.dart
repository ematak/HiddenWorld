import 'package:material_ui/material_ui.dart';

import '../../domain/game_session.dart';

/// Strip listing the objects to find; found ones are ticked and dimmed.
class ObjectTray extends StatelessWidget {
  const ObjectTray({super.key, required this.session, this.useClues = false});

  final GameSession session;

  /// Describe objects by their story clue (where they have one) instead of
  /// their name; found objects always show their name.
  final bool useClues;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainer,
      child: SizedBox(
        height: 56,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: session.targets.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final object = session.targets[index];
            final found = session.isFound(object);
            return AnimatedOpacity(
              opacity: found ? 0.45 : 1,
              duration: const Duration(milliseconds: 250),
              child: Chip(
                key: ValueKey(object.id),
                avatar: found ? Icon(Icons.check, color: colors.primary) : null,
                label: Text(
                  useClues && !found ? object.clue ?? object.name : object.name,
                  style: TextStyle(
                    decoration: found ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
