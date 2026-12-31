import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../journey/domain/journey.dart';

/// The stolen treasures of the whole journey. All of them are made up for
/// the game.
class Treasures {
  const Treasures(this.stories);

  /// One story for each of [jsons]: the game's own
  /// (`assets/levels/treasures.json`), then the downloaded cities'.
  factory Treasures.fromJson(
    List<Map<String, dynamic>> jsons,
    Journey journey,
  ) => Treasures([
    for (final json in jsons) TreasureStory.fromJson(json, journey),
  ]);

  final List<TreasureStory> stories;

  Iterable<Treasure> get all => stories.expand((story) => story.all);

  /// The treasure [level] holds a piece of.
  Treasure? of(String level) =>
      all.where((treasure) => treasure.levels.contains(level)).firstOrNull;

  /// How many are put together.
  int countComplete(Set<String> finished) =>
      all.where((treasure) => treasure.isComplete(finished)).length;

  /// See [TreasureStory.findAt].
  TreasureFind? findAt(String level, Set<String> before) =>
      stories.map((story) => story.findAt(level, before)).nonNulls.firstOrNull;
}

/// The treasures of one story: one for each landmark of its city, and the
/// broken medallion whose slices they hide.
class TreasureStory {
  const TreasureStory(this.all, {required this.medallion});

  /// The levels come from [journey]: a treasure has a piece in each level of
  /// its place.
  factory TreasureStory.fromJson(Map<String, dynamic> json, Journey journey) {
    final levels = {
      for (final place in journey.places)
        for (final landmark in place.landmarks) landmark.title: landmark.levels,
    };
    return TreasureStory(
      [
        for (final raw
            in (json['treasures'] as List).cast<Map<String, dynamic>>())
          if (levels[raw['place']] case final levels?)
            Treasure.fromJson(raw, levels),
      ],
      medallion: Medallion.fromJson(json['medallion'] as Map<String, dynamic>),
    );
  }

  final List<Treasure> all;
  final Medallion medallion;

  /// The treasures put together, by place in [all]: each gives its slice of
  /// the medallion.
  Set<int> completeAmong(Set<String> finished) => {
    for (final (i, treasure) in all.indexed)
      if (treasure.isComplete(finished)) i,
  };

  /// What finishing [level] brings to a player who had finished [before];
  /// null when its piece was found already, or it has none.
  TreasureFind? findAt(String level, Set<String> before) {
    final treasure = all.where((t) => t.levels.contains(level)).firstOrNull;
    if (treasure == null || before.contains(level)) return null;
    final finished = {...before, level};
    return TreasureFind(
      treasure: treasure,
      piece: treasure.levels.indexOf(level),
      pieces: treasure.piecesAmong(finished),
      slices: completeAmong(finished),
      sliceCount: all.length,
      slice: all.indexOf(treasure),
      medallion: medallion,
    );
  }
}

/// One stolen treasure, broken into a piece for each of its [levels].
class Treasure {
  const Treasure({
    required this.place,
    required this.title,
    required this.picture,
    required this.about,
    required this.clues,
    required this.levels,
  });

  factory Treasure.fromJson(Map<String, dynamic> json, List<String> levels) =>
      Treasure(
        place: json['place'] as String,
        title: json['title'] as String,
        picture: json['picture'] as String,
        about: json['about'] as String,
        clues: (json['clues'] as List).cast<String>(),
        levels: levels,
      );

  final String place;
  final String title;
  final String picture;
  final String about;

  /// The story, told a sentence with each piece, in the order the pieces are
  /// found; the last one points to the next place.
  final List<String> clues;
  final List<String> levels;

  /// The pieces found, by the place of their level.
  Set<int> piecesAmong(Set<String> finished) => {
    for (final (i, level) in levels.indexed)
      if (finished.contains(level)) i,
  };

  /// One whose place is still to come has no levels, and is not complete.
  bool isComplete(Set<String> finished) =>
      levels.isNotEmpty && levels.every(finished.contains);

  /// The last level of the place is its finale.
  bool isFinale(String level) => levels.last == level;

  /// Paid once, when the last piece is found: what the level paid ([gold])
  /// once more, and a chest.
  Gift prize(int gold) => Gift(
    reason: LedgerReason.treasure,
    referenceId: levels.last,
    gold: gold + chestGold,
    hints: chestHints,
  );

  static const int chestGold = 100;
  static const int chestHints = 2;
}

/// The old medallion of the game's icon: each treasure hides a slice.
class Medallion {
  const Medallion({
    required this.title,
    required this.picture,
    required this.ending,
  });

  factory Medallion.fromJson(Map<String, dynamic> json) => Medallion(
    title: json['title'] as String,
    picture: json['picture'] as String,
    ending: json['ending'] as String,
  );

  final String title;
  final String picture;

  /// Told once it is whole.
  final String ending;
}

/// A piece just found.
class TreasureFind {
  const TreasureFind({
    required this.treasure,
    required this.piece,
    required this.pieces,
    required this.slices,
    required this.sliceCount,
    required this.slice,
    required this.medallion,
    this.prize,
  });

  final Treasure treasure;

  /// The new piece, and all found with it.
  final int piece;
  final Set<int> pieces;

  /// The medallion's slices found by now, of [sliceCount]; [slice] is this
  /// treasure's.
  final Set<int> slices;
  final int sliceCount;
  final int slice;
  final Medallion medallion;

  /// Paid for the last piece.
  final Gift? prize;

  bool get completesTreasure => pieces.length == treasure.levels.length;

  bool get completesMedallion =>
      completesTreasure && slices.length == sliceCount;

  /// The clues come in the order of the story, whichever piece is found.
  String get clue => treasure.clues[pieces.length - 1];

  TreasureFind paid(Gift prize) => TreasureFind(
    treasure: treasure,
    piece: piece,
    pieces: pieces,
    slices: slices,
    sliceCount: sliceCount,
    slice: slice,
    medallion: medallion,
    prize: prize,
  );
}
