import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/mini_games/application/mini_games_providers.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';

import '../../helpers/fake_progress_repository.dart';
import '../../helpers/level_fixtures.dart';

class _Levels implements LevelRepository {
  @override
  Future<LevelCatalog> loadCatalog() async => LevelCatalog(
    worlds: [
      WorldEntry(
        id: testWorldId,
        title: 'Dünya',
        levels: [
          for (final id in ['a', 'b', 'c'])
            LevelEntry(id: id, title: id, asset: '$id.json'),
        ],
      ),
    ],
  );

  @override
  Future<Level> loadLevel(String id) async {
    final level = testLevel(id: id);
    return level.copyWith(
      scene: level.scene.copyWith(asset: '$id.webp'),
      searchSeconds: 30,
    );
  }
}

void main() {
  ProviderContainer container(List<String> finished) {
    final container = ProviderContainer(
      overrides: [
        levelRepositoryProvider.overrideWithValue(_Levels()),
        progressRepositoryProvider.overrideWithValue(
          FakeProgressRepository(
            progress: {
              for (final id in finished)
                id: LevelProgress(levelId: id, bestStars: 1, completions: 1),
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<List<String>> scenes(List<String> finished) async => [
    for (final scene in await container(
      finished,
    ).read(scenePicturesProvider.future))
      scene.asset,
  ];

  test('the small games show no place before it is found', () async {
    expect(await scenes([]), ['a.webp']);
    expect(await scenes(['a', 'b']), ['a.webp', 'b.webp']);
  });

  test('the daily puzzle takes turns among the known scenes', () async {
    final games = container(['a', 'b']);
    Future<Level> on(int day) => games.read(dailyPuzzleProvider(day).future);
    final today = await on(100);
    final tomorrow = await on(101);
    expect({today.scene.asset, tomorrow.scene.asset}, {'a.webp', 'b.webp'});
    expect((await on(102)).scene.asset, today.scene.asset);
    expect(today.timeLimitSeconds, dailyPuzzleSeconds);
    // One clock at a time.
    expect(today.searchSeconds, isNull);
  });
}
