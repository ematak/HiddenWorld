import 'package:hidden_world/features/gameplay/domain/object_distance.dart';
import 'package:hidden_world/features/level/domain/level.dart';

/// Pairs in [order] that are next to each other and near each other in the
/// scene, both still to find.
List<String> sideBySide(
  Level level,
  NearObjects near,
  List<HiddenObject> order,
  Iterable<String> found,
) {
  final place = {for (final (i, o) in level.objects.indexed) o.id: i};
  return [
    for (var i = 1; i < order.length; i++)
      if (!found.contains(order[i - 1].id) &&
          !found.contains(order[i].id) &&
          near(place[order[i - 1].id]!, place[order[i].id]!))
        '${order[i - 1].id} - ${order[i].id}',
  ];
}
