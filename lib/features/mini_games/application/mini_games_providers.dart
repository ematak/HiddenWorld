import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/retry_policies.dart';
import '../../level/application/level_providers.dart';
import '../../level/data/level_repository.dart';
import '../../level/domain/level.dart';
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
const int dailyPuzzleSeconds = 60;

/// The daily puzzle of the day [day] (a [dayNumber]): a scene of the game
/// picked by the date, with [dailyPuzzleObjects] of its objects to find
/// against the clock. The same all day, another one tomorrow.
final dailyPuzzleProvider = FutureProvider.autoDispose.family<Level, int>((
  ref,
  day,
) async {
  final catalog = await ref.watch(levelCatalogProvider.future);
  final entries = [for (final world in catalog.worlds) ...world.levels];
  final random = math.Random(day);
  final entry = entries[random.nextInt(entries.length)];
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
    timeLimitSeconds: dailyPuzzleSeconds,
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

/// Each scene picture of the game once, for the treasure hunt.
final scenePicturesProvider = FutureProvider<List<SceneImage>>((ref) async {
  final repository = ref.watch(levelRepositoryProvider);
  final catalog = await ref.watch(levelCatalogProvider.future);
  final byAsset = <String, String>{};
  for (final world in catalog.worlds) {
    for (final level in world.levels) {
      byAsset.putIfAbsent(level.asset, () => level.id);
    }
  }
  return [
    for (final id in byAsset.values) (await repository.loadLevel(id)).scene,
  ];
}, retry: noRetry);
