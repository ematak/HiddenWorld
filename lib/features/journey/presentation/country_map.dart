import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../../city_packs/application/city_pack_providers.dart';
import '../../city_packs/presentation/ask_for_city.dart';
import '../application/journey_providers.dart';
import '../domain/journey.dart';
import 'map_plate.dart';
import 'relief_map.dart';

/// The country with its cities, to choose where to go. Cities still to come
/// lie in mist.
class CountryMapView extends ConsumerWidget {
  const CountryMapView({
    super.key,
    required this.journey,
    required this.finished,
    required this.onCity,
    this.entering,
  });

  final Journey journey;

  /// The finished levels.
  final Set<String> finished;
  final ValueChanged<JourneyPlace> onCity;

  /// The city chosen: the map goes down to it.
  final JourneyPlace? entering;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final art = ref.watch(mapArtProvider(journey.map!)).value;
    if (art == null) return const SizedBox.shrink();
    // The next city can be downloaded, or is on its way.
    final packs = ref.watch(cityPacksProvider);
    bool offered(JourneyPlace city) =>
        city.map == null &&
        packs.step != PackStep.none &&
        packs.offer?.title == city.title;
    final states = journey.statesFor(finished);
    final cities = [
      for (final (i, city) in journey.places.indexed)
        if (city.sign case final sign?)
          (city: city, sign: sign, state: states[i]),
    ];
    return ReliefMap(
      art: art,
      // The west, where the cities are.
      start: const Offset(0.42, 0.5),
      dive: entering != null,
      target: entering?.sign?.middle,
      spots: [for (final c in cities) c.sign],
      states: [for (final c in cities) c.state],
      mists: [
        for (final c in cities)
          if (c.state == LandmarkState.coming)
            (middle: c.sign.middle, clearing: false),
      ],
      signs: [
        for (final (:city, :sign, :state) in cities)
          MapSign(
            point: sign.marker,
            below: sign.markerBelow,
            child: MapPlate(
              state: state,
              title: city.title,
              label: offered(city)
                  ? '${city.title}, ${cityLine(packs)}'
                  : state == LandmarkState.coming
                  ? '${city.title}, yakında'
                  : '${city.title} haritasını aç',
              detail: Text(
                offered(city)
                    ? cityLine(packs)
                    : state == LandmarkState.coming
                    ? 'Yakında'
                    : '${city.doneCount(finished)} / '
                          '${city.landmarks.length} yer',
                style: gameLettering(12, color: GameArt.gold),
              ),
              onTap: () {
                if (state != LandmarkState.coming) return onCity(city);
                if (!offered(city)) {
                  return sayOnMap(context, '${city.title} yakında açılacak.');
                }
                if (packs.step case PackStep.downloading || PackStep.ready) {
                  return sayOnMap(context, '${city.title}: ${cityLine(packs)}');
                }
                unawaited(askForCity(context, ref));
              },
            ),
          ),
      ],
    );
  }
}
