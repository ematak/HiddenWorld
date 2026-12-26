import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/retry_policies.dart';
import '../../level/application/level_providers.dart';
import '../../level/data/level_repository.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_catalog.dart';
import '../../progress/application/progress_providers.dart';
import '../domain/mini_games.dart';

/// A picture of an object with its name, for the memory and word games.
typedef ObjectPicture = ({String name, String icon});

/// Every object of the game with a picture, once per name.
final objectPicturesProvider = FutureProvider<List<ObjectPicture>>((ref) async {
  final repository = ref.watch(levelRepositoryProvider);
  final catalog = await ref.watch(levelCatalogProvider.future);
  // One level of each scene file holds all of its objects.
  final byAsset = <String, String>{};
  for (final world in catalog.worlds) {
    for (final level in world.levels) {
      byAsset.putIfAbsent(level.asset, () => level.id);
    }
  }
  final pictures = <String, ObjectPicture>{};
  for (final id in byAsset.values) {
    final level = await repository.loadLevel(id);
    for (final object in [...level.objects, ...level.decor]) {
      final icon = object.icon;
      if (icon == null) continue;
      pictures.putIfAbsent(
        object.name.trim(),
        () => (name: object.name.trim(), icon: icon),
      );
    }
  }
  return pictures.values.toList();
}, retry: noRetry);

/// Objects the daily puzzle asks for.
const int dailyPuzzleObjects = 8;

/// Seconds the daily puzzle gives.
const int dailyPuzzleSeconds = 120;

/// The levels the small games may show the scenes of: the finished ones, so
/// that no place is given away before the journey gets there; the first
/// one until then.
final knownLevelsProvider = FutureProvider<List<LevelEntry>>((ref) async {
  final catalog = await ref.watch(levelCatalogProvider.future);
  final finished = await ref.watch(
    levelProgressProvider.selectAsync((progress) => progress.keys.toSet()),
  );
  final levels = [for (final world in catalog.worlds) ...world.levels];
  final known = [
    for (final level in levels)
      if (finished.contains(level.id)) level,
  ];
  if (known.isEmpty) return levels.take(1).toList();
  // The game comes to a place several times: its scene counts once.
  return {for (final level in known.reversed) level.asset: level}.values
      .toList()
      .reversed
      .toList();
}, retry: noRetry);

/// The daily puzzle of the day [day] (a [dayNumber]): the known scenes take
/// turns day by day, each time with another [dailyPuzzleObjects] of its
/// objects to find against the clock.
final dailyPuzzleProvider = FutureProvider.autoDispose.family<Level, int>((
  ref,
  day,
) async {
  // Read once: a puzzle under way does not change its scene.
  final entries = await ref.read(knownLevelsProvider.future);
  final random = math.Random(day);
  final entry = entries[day % entries.length];
  final level = await ref.watch(levelRepositoryProvider).loadLevel(entry.id);
  final ids = [for (final object in level.objects) object.id]..shuffle(random);
  final find = ids.take(dailyPuzzleObjects).toList();
  final daily = sceneLevel(
    // Every object of the scene can be asked for, and only those.
    level.copyWith(objects: level.objects, decor: const []),
    id: 'daily_$day',
    title: 'Günün Bulmacası',
    find: find,
  );
  return daily.copyWith(
    decor: [...level.decor, ...daily.decor],
    // One clock is enough: no time to find each object in.
    timeLimitSeconds: dailyPuzzleSeconds,
    searchSeconds: null,
  );
}, retry: noRetry);

/// Plays of today's rounds already opened with an ad, by the reference
/// of their reward ([MiniGame.gift]): leaving one before its end does not
/// cost another ad. Kept while the app runs.
final unlockedPlaysProvider = NotifierProvider<UnlockedPlays, Set<String>>(
  UnlockedPlays.new,
);

class UnlockedPlays extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void add(String reference) => state = {...state, reference};
}

/// Today in the games corner. Invalidate it after a play.
final miniGamesStatusProvider = FutureProvider.autoDispose<MiniGamesStatus>(
  (ref) => MiniGamesStatus.load(
    ref.watch(progressRepositoryProvider),
    ref.read(clockProvider)(),
  ),
  retry: noRetry,
);

/// The pictures of the known scenes, for the treasure hunt.
final scenePicturesProvider = FutureProvider<List<SceneImage>>((ref) async {
  final repository = ref.watch(levelRepositoryProvider);
  return [
    for (final level in await ref.watch(knownLevelsProvider.future))
      (await repository.loadLevel(level.id)).scene,
  ];
}, retry: noRetry);
