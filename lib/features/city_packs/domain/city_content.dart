import '../../level/domain/level_catalog.dart';

/// What a downloaded city adds to the game, from its `content.json`.
class CityContent {
  const CityContent({required this.world, required this.place, this.treasures});

  factory CityContent.fromJson(String id, Map<String, dynamic> json) {
    final place = json['place'] as Map<String, dynamic>;
    return CityContent(
      world: WorldEntry(
        id: id,
        title: place['title'] as String,
        levels: [
          for (final level in json['levels'] as List)
            LevelEntry.fromJson(level as Map<String, dynamic>),
        ],
      ),
      place: place,
      treasures: json['treasures'] as Map<String, dynamic>?,
    );
  }

  /// Its levels, played after those of the cities before it.
  final WorldEntry world;

  /// Its map and landmarks, in the form of `assets/levels/journey.json`. It
  /// takes the place of the city that was still to come under its title.
  final Map<String, dynamic> place;

  /// In the form of `assets/levels/treasures.json`.
  final Map<String, dynamic>? treasures;
}
