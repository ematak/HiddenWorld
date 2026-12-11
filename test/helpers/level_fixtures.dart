import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/level/domain/level_exceptions.dart';

const testWorldId = 'world_test';
const testLevelId = 'lvl_test';

HiddenObject testObject(String id, {String? name}) => HiddenObject(
  id: id,
  name: name ?? 'Object $id',
  hitArea: const [
    NormalizedPoint(x: 0.1, y: 0.1),
    NormalizedPoint(x: 0.2, y: 0.1),
    NormalizedPoint(x: 0.2, y: 0.2),
  ],
);

Level testLevel({String id = testLevelId, List<HiddenObject>? objects}) =>
    Level(
      schemaVersion: 1,
      id: id,
      worldId: testWorldId,
      title: 'Test Level',
      scene: const SceneImage(asset: 'scene.webp', width: 100, height: 50),
      objects:
          objects ?? [testObject('cup', name: 'Fincan'), testObject('key')],
    );

LevelCatalog testCatalog() => const LevelCatalog(
  worlds: [
    WorldEntry(
      id: testWorldId,
      title: 'Test World',
      levels: [
        LevelEntry(
          id: testLevelId,
          title: 'Test Level',
          asset: 'levels/lvl_test.json',
        ),
      ],
    ),
  ],
);

/// In-memory repository for widget tests.
class FakeLevelRepository implements LevelRepository {
  FakeLevelRepository({LevelCatalog? catalog, List<Level>? levels})
    : catalog = catalog ?? testCatalog(),
      levels = {
        for (final l in levels ?? [testLevel()]) l.id: l,
      };

  final LevelCatalog catalog;
  final Map<String, Level> levels;

  @override
  Future<LevelCatalog> loadCatalog() async => catalog;

  @override
  Future<Level> loadLevel(String levelId) async =>
      levels[levelId] ?? (throw LevelNotFoundException(levelId));
}
