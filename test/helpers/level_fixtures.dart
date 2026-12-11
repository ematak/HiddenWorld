import 'dart:ui' as ui;

import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/level/domain/level_exceptions.dart';

const testWorldId = 'world_test';
const testLevelId = 'lvl_test';

/// Test scenes are [testSceneWidth] x [testSceneHeight] pixels.
const testSceneWidth = 100;
const testSceneHeight = 50;

/// An object whose hit area is the square starting at ([left], [top]) with
/// side [size], in normalized scene units.
HiddenObject testObject(
  String id, {
  String? name,
  double left = 0.1,
  double top = 0.1,
  double size = 0.1,
}) => HiddenObject(
  id: id,
  name: name ?? 'Object $id',
  hitArea: [
    NormalizedPoint(x: left, y: top),
    NormalizedPoint(x: left + size, y: top),
    NormalizedPoint(x: left + size, y: top + size),
    NormalizedPoint(x: left, y: top + size),
  ],
);

/// Default objects: "Fincan" around the scene centre, "key" on the left;
/// both visible when the scene is fully zoomed out.
Level testLevel({String id = testLevelId, List<HiddenObject>? objects}) =>
    Level(
      schemaVersion: 1,
      id: id,
      worldId: testWorldId,
      title: 'Test Level',
      scene: const SceneImage(
        asset: 'scene.png',
        width: testSceneWidth,
        height: testSceneHeight,
      ),
      objects:
          objects ??
          [
            testObject('cup', name: 'Fincan', left: 0.4, top: 0.4, size: 0.2),
            testObject('key', left: 0.2, top: 0.4, size: 0.1),
          ],
    );

/// A blank image of the test scene's size, created synchronously so widget
/// and game tests need no asset decoding.
ui.Image testSceneImage() {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF334455), ui.BlendMode.src);
  return recorder.endRecording().toImageSync(testSceneWidth, testSceneHeight);
}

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
