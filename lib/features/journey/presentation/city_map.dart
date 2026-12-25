import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/game_ui.dart';
import '../../../core/widgets/star_rating.dart';
import '../../gameplay/presentation/widgets/game_overlay_card.dart';
import '../../level/application/level_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../application/journey_providers.dart';
import '../domain/journey.dart';
import 'map_plate.dart';
import 'relief_map.dart';

/// A city as a living map: finished places carry a tick and tell their story
/// again, the next one calls, the rest lie in mist. A road joins them from
/// the oldest to the newest. When a level has been finished, its place is
/// stamped and the map flies on to the next.
class CityMapView extends ConsumerWidget {
  const CityMapView({
    super.key,
    required this.city,
    required this.progress,
    required this.nextLevel,
    this.held = false,
  });

  final JourneyPlace city;
  final Map<String, LevelProgress> progress;

  /// The level the game opens next; it need not be in this city.
  final String? nextLevel;

  /// Waits on the whole city, while something is read over it.
  final bool held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The game goes on without its map, should a picture not load.
    final art = ref.watch(mapArtProvider(city.map!)).value;
    if (art == null) return const SizedBox.shrink();
    final states = city.statesFor(progress.keys.toSet(), nextLevel);
    final next = states.indexOf(LandmarkState.next);
    final last = states.lastIndexOf(LandmarkState.done);
    final target = next != -1 ? next : last;
    return ReliefMap(
      art: art,
      spots: city.landmarks,
      states: states,
      held: held,
      target: target == -1 ? null : city.landmarks[target].middle,
      mists: [
        for (final (i, landmark) in city.landmarks.indexed)
          if (states[i] != LandmarkState.done)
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
            child: MapPlate(
              state: states[i],
              // The name of a place is a surprise until it is found.
              title: states[i] == LandmarkState.done
                  ? landmark.title
                  : landmark.era,
              label: switch (states[i]) {
                LandmarkState.done => '${landmark.title}, tamamlandı',
                LandmarkState.next => 'Sıradaki durak, ${landmark.era}',
                LandmarkState.locked => 'Kilitli, ${landmark.era}',
                LandmarkState.coming => 'Yakında, ${landmark.era}',
              },
              detail: states[i] == LandmarkState.done
                  ? StarRating(stars: _stars(landmark, progress), size: 15)
                  : null,
              onTap: () => switch (states[i]) {
                LandmarkState.done => unawaited(
                  _tellAgain(context, ref, landmark),
                ),
                LandmarkState.next => context.go(AppRoutes.level(nextLevel!)),
                LandmarkState.locked => sayOnMap(
                  context,
                  '${landmark.era}: önce sıradaki yeri tamamla.',
                ),
                LandmarkState.coming => sayOnMap(
                  context,
                  '${landmark.era}: bu yer yakında açılacak.',
                ),
              },
            ),
          ),
      ],
    );
  }

  /// The fewest stars of the landmark's levels.
  static int _stars(Landmark landmark, Map<String, LevelProgress> progress) =>
      landmark.levels
          .map((id) => progress[id]?.bestStars ?? 0)
          .fold(StarRating.maxStars, math.min);

  /// What the levels of a finished landmark told, to read again.
  static Future<void> _tellAgain(
    BuildContext context,
    WidgetRef ref,
    Landmark landmark,
  ) async {
    final repository = ref.read(levelRepositoryProvider);
    final levels = await Future.wait([
      for (final id in landmark.levels) repository.loadLevel(id),
    ]);
    if (!context.mounted) return;
    final stories = [for (final level in levels) ?level.story];
    await showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (context) => Material(
        type: MaterialType.transparency,
        child: GameOverlayCard(
          title: landmark.title,
          primaryLabel: 'Tamam',
          onPrimary: () => Navigator.of(context).pop(),
          children: [
            Text(landmark.era, style: gameLettering(24, color: GameArt.gold)),
            if (stories.firstOrNull?.builder case final builder?)
              Text(
                builder,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            for (final story in stories) ...[
              const SizedBox(height: 10),
              Text(story.outro, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
