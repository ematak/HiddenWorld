import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/star_rating.dart';
import '../../level/application/level_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../application/journey_providers.dart';
import '../domain/journey.dart';
import 'map_plate.dart';
import 'place_card.dart';
import 'relief_map.dart';

/// A city as a living map: finished places carry a tick, tell their story
/// again and can be played again, the next one calls, the rest lie in mist.
/// One road joins them, up the map. When a level has been finished, its place is
/// stamped and the map flies on to the next.
class CityMapView extends ConsumerWidget {
  const CityMapView({
    super.key,
    required this.city,
    required this.progress,
    required this.nextLevel,
    this.held = false,
    this.covers = const [],
  });

  final JourneyPlace city;
  final Map<String, LevelProgress> progress;

  /// The level the game opens next; it need not be in this city.
  final String? nextLevel;

  /// Waits on the whole city, while something is read over it.
  final bool held;

  /// What lies over the map (see [ReliefMap.covers]).
  final List<GlobalKey> covers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The game goes on without its map, should a picture not load.
    final art = ref.watch(mapArtProvider(city.map!)).value;
    if (art == null) return const SizedBox.shrink();
    final finished = progress.keys.toSet();
    final states = city.statesFor(finished, nextLevel);
    // Once found, a place stays so: only what is new lies in mist.
    final found = [
      for (final landmark in city.landmarks)
        landmark.levels.any((id) => openAllLevels || finished.contains(id)),
    ];
    final next = states.indexOf(LandmarkState.next);
    final last = found.lastIndexOf(true);
    final target = next != -1 ? next : last;
    return ReliefMap(
      art: art,
      spots: city.landmarks,
      states: states,
      held: held,
      covers: covers,
      target: target == -1 ? null : city.landmarks[target].middle,
      mists: [
        for (final (i, landmark) in city.landmarks.indexed)
          if (!found[i])
            (
              middle: landmark.middle,
              clearing: states[i] == LandmarkState.next,
            ),
      ],
      signs: [
        for (final (i, landmark) in city.landmarks.indexed)
          MapSign(
            point: landmark.marker,
            below: landmark.markerBelow,
            calls: i == target,
            child: MapPlate(
              state: states[i],
              // The name of a place is a surprise until the road leads there.
              title: _known(found[i], states[i])
                  ? landmark.title
                  : landmark.era,
              label: switch (states[i]) {
                LandmarkState.done => '${landmark.title}, tamamlandı',
                LandmarkState.next =>
                  'Sıradaki durak, ${landmark.title}, '
                      '${_played(landmark)} bölüm bitti',
                LandmarkState.visited =>
                  '${landmark.title}, ${_played(landmark)} bölüm bitti',
                LandmarkState.locked => 'Kilitli, ${landmark.era}',
                LandmarkState.coming => 'Yakında, ${landmark.era}',
              },
              detail: states[i] == LandmarkState.done
                  ? StarRating(stars: _stars(landmark, progress), size: 15)
                  : _known(found[i], states[i])
                  ? LevelDots(
                      done: [
                        for (final id in landmark.levels)
                          progress.containsKey(id),
                      ],
                    )
                  : null,
              onTap: () => switch (states[i]) {
                // Whatever has been finished here can be played again.
                _ when found[i] => unawaited(
                  _openPlace(context, ref, landmark),
                ),
                LandmarkState.next => context.go(AppRoutes.level(nextLevel!)),
                LandmarkState.locked => sayOnMap(
                  context,
                  '${landmark.era}: önce sıradaki yeri tamamla.',
                ),
                _ => sayOnMap(
                  context,
                  '${landmark.era}: bu yer yakında açılacak.',
                ),
              },
            ),
          ),
      ],
    );
  }

  static bool _known(bool found, LandmarkState state) =>
      found || state == LandmarkState.next;

  /// How many of the landmark's levels are finished.
  String _played(Landmark landmark) =>
      '${landmark.levels.where(progress.containsKey).length}'
      ' / ${landmark.levels.length}';

  /// The fewest stars of the landmark's levels.
  static int _stars(Landmark landmark, Map<String, LevelProgress> progress) =>
      landmark.levels
          .map((id) => progress[id]?.bestStars ?? 0)
          .fold(StarRating.maxStars, math.min);

  /// All levels of [landmark]: what the finished ones told, to read again,
  /// and each to be played again; the next one, when it is here, to be
  /// started, and those still locked.
  Future<void> _openPlace(
    BuildContext context,
    WidgetRef ref,
    Landmark landmark,
  ) async {
    final repository = ref.read(levelRepositoryProvider);
    final catalog = ref.read(levelCatalogProvider).value;
    final levels = await Future.wait([
      for (final id in landmark.levels) repository.loadLevel(id),
    ]);
    if (!context.mounted) return;
    final chosen = await showPlaceCard(
      context,
      PlaceCard(
        title: landmark.title,
        era: landmark.era,
        nextLevel: landmark.levels.contains(nextLevel) ? nextLevel : null,
        levels: [
          for (final level in levels)
            (
              level: level,
              number: catalog?.numberOf(level.id),
              kind: catalog?.levelById(level.id)?.kind.label,
              stars: progress[level.id]?.bestStars,
              tiles: catalog?.levelById(level.id)?.tiles?.keys.toList(),
            ),
        ],
      ),
    );
    if (chosen != null && context.mounted) {
      context.go(AppRoutes.level(chosen));
    }
  }
}
