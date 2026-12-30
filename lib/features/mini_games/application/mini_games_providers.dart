import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/retry_policies.dart';
import '../../journey/application/journey_providers.dart';
import '../../journey/domain/journey.dart';
import '../../level/application/level_providers.dart';
import '../../level/data/level_repository.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_catalog.dart';
import '../../level/domain/level_difficulty.dart';
import '../../progress/application/progress_providers.dart';
import '../domain/daily_program.dart';
import '../domain/mini_games.dart';

/// A picture of an object with its name, for the memory and word games.
typedef ObjectPicture = ({String name, String icon});

/// Every object of the game with a picture, once per name.
final objectPicturesProvider = FutureProvider<List<ObjectPicture>>((ref) async {
  final repository = ref.watch(levelRepositoryProvider);
  final catalog = await ref.watch(levelCatalogProvider.future);
  return _objectsOf(repository, [
    for (final world in catalog.worlds) ...world.levels,
  ]);
}, retry: noRetry);

Future<List<ObjectPicture>> _objectsOf(
  LevelRepository repository,
  List<LevelEntry> levels,
) async {
  // One level of each scene file holds all of its objects.
  final byAsset = <String, String>{};
  for (final level in levels) {
    byAsset.putIfAbsent(level.asset, () => level.id);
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
}

/// Places the player has to know before the small games take their things
/// from one of them a day.
const int placesForTheme = 3;

/// The place of the day [day]: those the player has been to take turns.
/// Null while there are too few of them.
final dayPlaceProvider = FutureProvider.autoDispose.family<Landmark?, int>((
  ref,
  day,
) async {
  final finished = await ref.watch(
    levelProgressProvider.selectAsync((progress) => progress.keys.toSet()),
  );
  if (finished.isEmpty) return null;
  final journey = await ref.watch(journeyProvider.future);
  final known = [
    for (final place in journey.places)
      for (final landmark in place.landmarks)
        if (landmark.levels.any(finished.contains)) landmark,
  ];
  return known.length < placesForTheme ? null : known[day % known.length];
}, retry: noRetry);

/// The pictures the small games play with today: the things of the place of
/// the day, or of the whole game when there is none.
final todayPicturesProvider = FutureProvider.autoDispose<List<ObjectPicture>>((
  ref,
) async {
  final day = dayNumber(ref.read(clockProvider)());
  final place = await ref.watch(dayPlaceProvider(day).future);
  final all = await ref.watch(objectPicturesProvider.future);
  if (place == null) return all;
  final catalog = await ref.watch(levelCatalogProvider.future);
  return _objectsOf(ref.watch(levelRepositoryProvider), [
    for (final id in place.levels) ?catalog.levelById(id),
  ]);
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
  // Before the first wait: the screen may be left while it loads.
  final repository = ref.watch(levelRepositoryProvider);
  // Read once: a puzzle under way does not change its scene.
  final entries = await ref.read(knownScenesProvider.future);
  final random = math.Random(day);
  final entry = entries[day % entries.length];
  final level = await repository.loadLevel(entry.id);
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

/// The finished levels that are searched, each scene once: a level of
/// another kind may show a picture of its own.
final knownScenesProvider = FutureProvider<List<LevelEntry>>((ref) async {
  final known = await ref.watch(knownLevelsProvider.future);
  final scenes = [
    for (final level in known)
      if (level.kind == LevelKind.search) level,
  ];
  if (scenes.isNotEmpty) return scenes;
  final catalog = await ref.watch(levelCatalogProvider.future);
  return [
    for (final world in catalog.worlds)
      for (final level in world.levels)
        if (level.kind == LevelKind.search) level,
  ].take(1).toList();
}, retry: noRetry);

/// The levels whose pictures can be a puzzle: the known scenes, and the
/// finished puzzles that have a picture of their own.
final _puzzleLevelsProvider = FutureProvider<List<LevelEntry>>((ref) async {
  final catalog = await ref.watch(levelCatalogProvider.future);
  final finished = await ref.watch(
    levelProgressProvider.selectAsync((progress) => progress.keys.toSet()),
  );
  return [
    ...await ref.watch(knownScenesProvider.future),
    for (final world in catalog.worlds)
      for (final level in world.levels)
        if (level.picture != null && finished.contains(level.id)) level,
  ];
}, retry: noRetry);

/// The places of "Farkı Bul" the player may see: their scenes were searched.
final _differencesProvider = FutureProvider<List<LevelEntry>>((ref) async {
  final catalog = await ref.watch(levelCatalogProvider.future);
  final finished = await ref.watch(
    levelProgressProvider.selectAsync((progress) => progress.keys.toSet()),
  );
  final known = {
    for (final world in catalog.worlds)
      for (final level in world.levels)
        if (level.kind == LevelKind.search && finished.contains(level.id))
          level.asset,
  };
  return [
    for (final world in catalog.worlds)
      for (final level in world.levels)
        if (level.differences != null && known.contains(level.asset)) level,
  ];
}, retry: noRetry);

/// The program of a day for this player: the kind of the daily puzzle, and
/// the small games.
final dayProgramProvider = FutureProvider.autoDispose
    .family<({LevelKind puzzle, List<MiniGame> games}), int>((ref, day) async {
      final DailyProgram(:puzzle, :spare, :games) = DailyProgram.of(day);
      if (spare == null) return (puzzle: puzzle, games: games);
      final some = await ref.watch(_differencesProvider.future);
      return (puzzle: some.isEmpty ? spare : puzzle, games: games);
    }, retry: noRetry);

/// The daily puzzle of a day: a level made for it, played the way of [kind].
/// [pictures] are set for [LevelKind.differences].
typedef DailyPlay = ({
  LevelKind kind,
  Level level,
  DifferencePictures? pictures,
});

final dailyPlayProvider = FutureProvider.autoDispose.family<DailyPlay, int>((
  ref,
  day,
) async {
  // Read once: a puzzle under way does not change. What is read here is kept
  // by its provider, or it would be gone before it is there.
  final DailyProgram(:puzzle, :spare) = DailyProgram.of(day);
  final kind =
      spare != null && (await ref.read(_differencesProvider.future)).isEmpty
      ? spare
      : puzzle;
  if (kind == LevelKind.search) {
    final level = await ref.watch(dailyPuzzleProvider(day).future);
    return (kind: kind, level: level, pictures: null);
  }
  final scenes = await ref.read(knownScenesProvider.future);
  final all = switch (kind) {
    LevelKind.puzzle => await ref.read(_puzzleLevelsProvider.future),
    LevelKind.differences => await ref.read(_differencesProvider.future),
    _ => scenes,
  };
  // Not the scene of a search the day before or after, if it can be helped.
  final near = {
    for (final other in [day - 1, day + 1]) scenes[other % scenes.length].asset,
  };
  final fresh = [
    for (final level in all)
      if (level.picture != null || !near.contains(level.asset)) level,
  ];
  final some = fresh.isEmpty ? all : fresh;
  final entry = some[day % some.length];
  final level = await ref.watch(levelRepositoryProvider).loadLevel(entry.id);
  return (
    kind: kind,
    level: _pictureOnly(level, id: 'daily_$day', title: 'Günün Bulmacası')
        .copyWith(
          searchSeconds: kind == LevelKind.differences
              ? LevelDifficulty.normal.searchSeconds
              : null,
        ),
    pictures: entry.differences,
  );
}, retry: noRetry);

/// [level] for a play with its picture alone: nothing to search, no story.
Level _pictureOnly(Level level, {required String id, required String title}) =>
    level.copyWith(
      id: id,
      title: title,
      objects: const [],
      decor: const [],
      story: null,
      effects: null,
      searchSeconds: null,
      timeLimitSeconds: null,
    );

/// The picture of the [turn]th play of [game], a small puzzle or mahjong.
/// They go through all the player knows before one comes back.
final miniPlayLevelProvider = FutureProvider.autoDispose
    .family<Level, ({MiniGame game, int turn})>((ref, play) async {
      final all = await ref.read(_puzzleLevelsProvider.future);
      final level = await ref
          .watch(levelRepositoryProvider)
          .loadLevel(all[play.turn % all.length].id);
      return _pictureOnly(
        level,
        id: '${play.game.key}_${play.turn}',
        title: play.game.title,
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
    for (final level in await ref.watch(knownScenesProvider.future))
      (await repository.loadLevel(level.id)).scene,
  ];
}, retry: noRetry);
