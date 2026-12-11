import '../../level/domain/level_catalog.dart';
import 'level_progress.dart';

/// Within a world, the first level is always open and each later level
/// opens once the one before it has been completed.
bool isLevelUnlocked(
  WorldEntry world,
  int levelIndex,
  Map<String, LevelProgress> progress,
) {
  if (levelIndex == 0) return true;
  return progress.containsKey(world.levels[levelIndex - 1].id);
}
