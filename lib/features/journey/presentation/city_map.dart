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
import '../../level/domain/level_catalog.dart';
import '../../progress/domain/level_progress.dart';
import '../application/journey_providers.dart';
import '../domain/journey.dart';
import 'map_plate.dart';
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
    final finished = progress.keys.toSet();
    final states = city.statesFor(finished, nextLevel);
    // Once found, a place stays so: only what is new lies in mist.
    final found = [
      for (final landmark in city.landmarks)
        landmark.levels.any(finished.contains),
    ];
    final next = states.indexOf(LandmarkState.next);
    final last = found.lastIndexOf(true);
    final target = next != -1 ? next : last;
    return ReliefMap(
      art: art,
      spots: city.landmarks,
      states: states,
      held: held,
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
            child: MapPlate(
              state: states[i],
              // The name of a place is a surprise until it is found.
              title: found[i] ? landmark.title : landmark.era,
              label: switch (states[i]) {
                LandmarkState.done => '${landmark.title}, tamamlandı',
                LandmarkState.next =>
                  'Sıradaki durak, '
                      '${found[i] ? landmark.title : landmark.era}',
                LandmarkState.visited =>
                  '${landmark.title}, ${_played(landmark)} bölüm bitti',
                LandmarkState.locked => 'Kilitli, ${landmark.era}',
                LandmarkState.coming => 'Yakında, ${landmark.era}',
              },
              detail: states[i] == LandmarkState.done
                  ? StarRating(stars: _stars(landmark, progress), size: 15)
                  : found[i]
                  ? Text(
                      _played(landmark),
                      style: gameLettering(12, color: GameArt.gold),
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

  /// How many of the landmark's levels are finished.
  String _played(Landmark landmark) =>
      '${landmark.levels.where(progress.containsKey).length}'
      ' / ${landmark.levels.length}';

  /// The fewest stars of the landmark's levels.
  static int _stars(Landmark landmark, Map<String, LevelProgress> progress) =>
      landmark.levels
          .map((id) => progress[id]?.bestStars ?? 0)
          .fold(StarRating.maxStars, math.min);

  /// The finished levels of [landmark]: what they told, to read again, and
  /// each to be played again. The next level, when it is here too, is one
  /// tap away.
  Future<void> _openPlace(
    BuildContext context,
    WidgetRef ref,
    Landmark landmark,
  ) async {
    final repository = ref.read(levelRepositoryProvider);
    final catalog = ref.read(levelCatalogProvider).value;
    final levels = await Future.wait([
      for (final id in landmark.levels)
        if (progress.containsKey(id)) repository.loadLevel(id),
    ]);
    if (!context.mounted) return;
    final goesOnHere = landmark.levels.contains(nextLevel);
    final chosen = await showDialog<String>(
      context: context,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (context) => Material(
        type: MaterialType.transparency,
        child: GameOverlayCard(
          title: landmark.title,
          secondaryLabel: goesOnHere ? 'Tamam' : null,
          onSecondary: () => Navigator.of(context).pop(),
          primaryLabel: goesOnHere ? 'Sıradaki Bölüm' : 'Tamam',
          onPrimary: () =>
              Navigator.of(context).pop(goesOnHere ? nextLevel : null),
          children: [
            Text(landmark.era, style: gameLettering(24, color: GameArt.gold)),
            if (levels.firstOrNull?.story?.builder case final builder?)
              Text(
                builder,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            for (final level in levels) ...[
              if (level.story case final story?) ...[
                const SizedBox(height: 10),
                Text(story.outro, textAlign: TextAlign.center),
                if (story.more case final more?) ...[
                  const SizedBox(height: 10),
                  _LittleKnown(more),
                ],
              ],
              const SizedBox(height: 10),
              _PlayAgain(
                number: catalog?.numberOf(level.id),
                kind: catalog?.levelById(level.id)?.kind,
                stars: progress[level.id]?.bestStars ?? 0,
                onPressed: () => Navigator.of(context).pop(level.id),
              ),
            ],
          ],
        ),
      ),
    );
    if (chosen != null && context.mounted) {
      context.go(AppRoutes.level(chosen));
    }
  }
}

/// A finished level: its number, its best stars, and the way back into it.
class _PlayAgain extends StatelessWidget {
  const _PlayAgain({
    required this.number,
    required this.kind,
    required this.stars,
    required this.onPressed,
  });

  final int? number;
  final LevelKind? kind;
  final int stars;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 14,
    runSpacing: 6,
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (number case final number?)
            Text(
              'Bölüm $number',
              style: gameLettering(17, color: GameArt.gold),
            ),
          if (kind case final kind?) Text(kind.label, style: gameLettering(13)),
          StarRating(stars: stars, size: 20),
        ],
      ),
      ArtButton(
        label: 'Yeniden Oyna',
        icon: GameArt.replay,
        onPressed: onPressed,
        color: ArtButtonColor.blue,
        height: 46,
        minWidth: 150,
      ),
    ],
  );
}

/// "Az bilinen": something extra, only for those who look the place up.
class _LittleKnown extends StatelessWidget {
  const _LittleKnown(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0x66FFF3C4),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFB98A3A), width: 1.5),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              const GameIcon(GameArt.hint, size: 22),
              Flexible(
                child: Text(
                  'Az bilinen',
                  style: gameLettering(17, color: GameArt.gold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
