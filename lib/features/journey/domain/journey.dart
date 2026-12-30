import 'dart:ui' show Offset;

/// The game's places, read from `assets/levels/journey.json`: a country with
/// its cities, each with a map and its landmarks along the road, from the
/// foot of the map up.
class Journey {
  const Journey(this.places, {this.title = '', this.map, this.coming});

  /// The downloaded [cities] take the places of those still to come under
  /// their titles; one that has none comes last.
  factory Journey.fromJson(
    Map<String, dynamic> json, {
    List<Map<String, dynamic>> cities = const [],
  }) {
    final map = json['map'] as Map<String, dynamic>;
    final places = (json['places'] as List).cast<Map<String, dynamic>>();
    final titles = {for (final place in places) place['title']};
    return Journey(
      [
        for (final place in [
          for (final place in places)
            cities.where((c) => c['title'] == place['title']).firstOrNull ??
                place,
          ...cities.where((city) => !titles.contains(city['title'])),
        ])
          JourneyPlace.fromJson(place, _sizeOf(map)),
      ],
      title: json['title'] as String,
      map: CityMap.fromJson(map),
      coming: json['coming'] as String?,
    );
  }

  /// The country, and the map its cities are chosen on.
  final String title;
  final CityMap? map;

  /// What the next version brings, told once every level is finished.
  final String? coming;

  final List<JourneyPlace> places;

  /// The city the journey begins in.
  JourneyPlace? get home =>
      places.where((place) => place.map != null).firstOrNull;

  /// The city [level] is played in; the first one for a level that is on no
  /// map.
  JourneyPlace? homeFor(String? level) =>
      places
          .where(
            (place) => place.landmarks.any((l) => l.levels.contains(level)),
          )
          .firstOrNull ??
      home;

  /// How far the player is with each city. Only one is the way on: those
  /// after it are locked until it is finished.
  List<LandmarkState> statesFor(Set<String> finished) {
    var reached = true;
    return [
      for (final place in places)
        () {
          final state = place.stateFor(finished);
          if (state != LandmarkState.next) return state;
          final open = reached || openAllLevels;
          reached = false;
          return open ? state : LandmarkState.locked;
        }(),
    ];
  }

  /// Every level on the maps, in order.
  Iterable<String> get levelIds => [
    for (final place in places)
      for (final landmark in place.landmarks) ...landmark.levels,
  ];
}

/// One city. Without a [map] it is still to come.
class JourneyPlace {
  const JourneyPlace({
    required this.title,
    this.map,
    this.landmarks = const [],
    this.sign,
  });

  /// [country] is the size of the map the city's sign stands on.
  factory JourneyPlace.fromJson(Map<String, dynamic> json, Offset country) {
    final sign = MapSpot.fromJson(
      json['sign'] as Map<String, dynamic>,
      country,
    );
    final map = json['map'] as Map<String, dynamic>?;
    if (map == null) {
      return JourneyPlace(title: json['title'] as String, sign: sign);
    }
    return JourneyPlace(
      title: json['title'] as String,
      sign: sign,
      map: CityMap.fromJson(map),
      landmarks: [
        for (final landmark in json['landmarks'] as List)
          Landmark.fromJson(landmark as Map<String, dynamic>, _sizeOf(map)),
      ],
    );
  }

  final String title;
  final CityMap? map;
  final List<Landmark> landmarks;

  /// Where it is on the country's map.
  final MapSpot? sign;

  /// How far the player is with the city. One with a map is open: its
  /// levels are played in the game's order, whichever city is looked at.
  LandmarkState stateFor(Set<String> finished) {
    if (map == null) return LandmarkState.coming;
    final states = statesFor(finished, null);
    return states.every((state) => state == LandmarkState.done)
        ? LandmarkState.done
        : LandmarkState.next;
  }

  /// How many of its landmarks are finished.
  int doneCount(Set<String> finished) => statesFor(
    finished,
    null,
  ).where((state) => state == LandmarkState.done).length;

  /// The landmark [level] is played at.
  Landmark? landmarkOf(String? level) =>
      landmarks.where((l) => l.levels.contains(level)).firstOrNull;

  /// How far the player is with each landmark, see [landmarkState].
  List<LandmarkState> statesFor(Set<String> finished, String? nextLevel) => [
    for (final landmark in landmarks)
      landmarkState(landmark, finished: finished, nextLevel: nextLevel),
  ];
}

/// The pictures of a city's map (see `tool/scenes/build_map.py`).
class CityMap {
  const CityMap({required this.picture, required this.depth});

  factory CityMap.fromJson(Map<String, dynamic> json) => CityMap(
    picture: json['picture'] as String,
    depth: json['depth'] as String,
  );

  final String picture;
  final String depth;
}

/// The size a map's points are given in.
Offset _sizeOf(Map<String, dynamic> map) =>
    Offset((map['width'] as num).toDouble(), (map['height'] as num).toDouble());

/// Where something is on a map. Its points are in parts of the map's width
/// and height, 0..1.
class MapSpot {
  const MapSpot({
    required this.marker,
    required this.middle,
    this.road = const [],
    this.markerBelow = false,
  });

  factory MapSpot.fromJson(Map<String, dynamic> json, Offset size) {
    Offset point(Object? raw) {
      final [x as num, y as num] = raw! as List;
      return Offset(x / size.dx, y / size.dy);
    }

    return MapSpot(
      marker: point(json['marker']),
      middle: point(json['middle']),
      road: [for (final p in json['road'] as List) point(p)],
      markerBelow: json['below'] as bool? ?? false,
    );
  }

  /// Where its sign stands: over it, or under it when [markerBelow].
  final Offset marker;
  final bool markerBelow;

  /// The middle of the building, where the mist lies.
  final Offset middle;

  /// The way here from the spot before it.
  final List<Offset> road;
}

/// A building on a city's map, with the levels played there one after
/// another, each in another way.
class Landmark extends MapSpot {
  const Landmark({
    required this.title,
    required this.era,
    required super.marker,
    required super.middle,
    this.levels = const [],
    super.road,
    super.markerBelow,
  });

  factory Landmark.fromJson(Map<String, dynamic> json, Offset size) {
    final spot = MapSpot.fromJson(json, size);
    return Landmark(
      title: json['title'] as String,
      era: json['era'] as String,
      marker: spot.marker,
      middle: spot.middle,
      road: spot.road,
      markerBelow: spot.markerBelow,
      levels: (json['levels'] as List).cast<String>(),
    );
  }

  final String title;
  final String era;
  final List<String> levels;
}

/// A test build can open every level at once, to look them all through: built
/// with `--dart-define=OPEN_ALL=true`, no place and no level is locked, and
/// each level leads on to the one after it. What the player has finished is
/// left as it is. Off, and so without effect, in a normal build.
const bool openAllLevels = bool.fromEnvironment('OPEN_ALL');

/// How far the player is with a landmark.
enum LandmarkState {
  /// All its levels are finished.
  done,

  /// The level the game opens next is here.
  next,

  /// Some of its levels are finished; the others come later on.
  visited,

  /// Behind levels not yet finished.
  locked,

  /// Its levels are not in the game yet.
  coming,
}

/// The state of [landmark], with the levels in [finished] done and
/// [nextLevel] the one the game opens next.
LandmarkState landmarkState(
  Landmark landmark, {
  required Set<String> finished,
  required String? nextLevel,
}) {
  if (landmark.levels.contains(nextLevel)) return LandmarkState.next;
  final done = landmark.levels.where(finished.contains).length;
  if (landmark.levels.isEmpty) return LandmarkState.coming;
  if (done == landmark.levels.length) return LandmarkState.done;
  return done > 0 || openAllLevels
      ? LandmarkState.visited
      : LandmarkState.locked;
}
