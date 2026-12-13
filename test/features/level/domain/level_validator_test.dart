import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/level/domain/level_validator.dart';

import '../../../helpers/level_fixtures.dart';

void main() {
  const validator = LevelValidator();

  group('validateLevel', () {
    test('accepts a well-formed level', () {
      expect(validator.validateLevel(testLevel()), isEmpty);
    });

    test('accepts a level with story, clues and a time limit', () {
      final level =
          testLevel(objects: [testObject('cup').copyWith(clue: 'Çayın evi')])
              .copyWith(
                timeLimitSeconds: 90,
                story: const LevelStory(intro: 'Başlangıç', outro: 'Son'),
              );
      expect(validator.validateLevel(level), isEmpty);
    });

    test('accepts scene effects', () {
      final level = testLevel().copyWith(
        effects: const SceneEffects(
          motes: 20,
          glows: [SceneGlow(x: 0.5, y: 0.4, radius: 0.03, color: '#ffaa33')],
        ),
      );
      expect(validator.validateLevel(level), isEmpty);
    });

    test('rejects glows off the scene, oversized or with a bad color', () {
      final level = testLevel().copyWith(
        effects: const SceneEffects(
          motes: -1,
          glows: [
            SceneGlow(x: 1.5, y: 0.4, radius: 0.03, color: '#ffaa33'),
            SceneGlow(x: 0.5, y: 0.4, radius: 0, color: '#ffaa33'),
            SceneGlow(x: 0.5, y: 0.4, radius: 0.03, color: 'orange'),
          ],
        ),
      );
      expect(validator.validateLevel(level), [
        contains('motes'),
        contains('glows[0] is outside'),
        contains('glows[1] radius'),
        contains('glows[2] color'),
      ]);
    });

    test('rejects a non-positive time limit', () {
      final level = testLevel().copyWith(timeLimitSeconds: 0);
      expect(validator.validateLevel(level), [contains('timeLimitSeconds')]);
    });

    test('rejects empty story text and empty clues', () {
      final level = testLevel(objects: [testObject('cup').copyWith(clue: ' ')])
          .copyWith(
            story: const LevelStory(intro: '', outro: 'Son'),
          );
      expect(validator.validateLevel(level), [
        contains('story.intro'),
        contains('empty clue'),
      ]);
    });

    test('rejects an unsupported schema version', () {
      final level = testLevel().copyWith(schemaVersion: 99);
      expect(validator.validateLevel(level), [contains('schemaVersion 99')]);
    });

    test('rejects ids that are not slugs', () {
      final level = testLevel(id: 'Bad Id');
      expect(validator.validateLevel(level), [contains('level id "Bad Id"')]);
    });

    test('rejects a level without objects', () {
      expect(validator.validateLevel(testLevel(objects: [])), [
        contains('no hidden objects'),
      ]);
    });

    test('rejects a non-positive scene size', () {
      final level = testLevel().copyWith(
        scene: const SceneImage(asset: 'a.webp', width: 0, height: 10),
      );
      expect(validator.validateLevel(level), [contains('scene size')]);
    });

    test('rejects duplicate object ids', () {
      final level = testLevel(objects: [testObject('key'), testObject('key')]);
      expect(validator.validateLevel(level), [contains('duplicated')]);
    });

    test('rejects a hit area with fewer than 3 points', () {
      final object = testObject('key').copyWith(
        hitArea: const [
          NormalizedPoint(x: 0, y: 0),
          NormalizedPoint(x: 1, y: 1),
        ],
      );
      expect(validator.validateLevel(testLevel(objects: [object])), [
        contains('at least 3 points'),
      ]);
    });

    test('rejects points outside the normalized range', () {
      final object = testObject('key').copyWith(
        hitArea: const [
          NormalizedPoint(x: 0, y: 0),
          NormalizedPoint(x: 1.2, y: 0),
          NormalizedPoint(x: 0, y: -0.1),
        ],
      );
      expect(
        validator.validateLevel(testLevel(objects: [object])),
        hasLength(2),
      );
    });
  });

  group('validateCatalog', () {
    test('accepts a well-formed catalog', () {
      expect(validator.validateCatalog(testCatalog()), isEmpty);
    });

    test('rejects an empty catalog', () {
      expect(validator.validateCatalog(const LevelCatalog(worlds: [])), [
        contains('no worlds'),
      ]);
    });

    test('rejects level ids repeated across worlds', () {
      final world = testCatalog().worlds.single;
      final catalog = LevelCatalog(
        worlds: [
          world,
          world.copyWith(id: 'world_two'),
        ],
      );
      expect(validator.validateCatalog(catalog), [
        contains('level "$testLevelId" duplicated'),
      ]);
    });
  });
}
