/// How a level is played. Every mode uses the same level data; the mode only
/// changes the rules around it.
enum GameMode {
  /// Find everything at your own pace; wrong taps cost stars.
  classic('classic', 'Klasik'),

  /// Find everything before the clock runs out; wrong taps cost time.
  timed('timed', 'Zamanlı'),

  /// The level's story frames the search, and objects are described by
  /// clues instead of names. Plays like classic on levels without a story.
  story('story', 'Hikâye');

  const GameMode(this.id, this.label);

  /// Stable value for URLs and saves; never rename.
  final String id;

  /// Name shown to the player.
  final String label;

  /// The mode with [id], or null for an unknown value.
  static GameMode? fromId(String? id) {
    for (final mode in values) {
      if (mode.id == id) return mode;
    }
    return null;
  }
}
