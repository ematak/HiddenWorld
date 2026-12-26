/// Every sound effect in the game, mapped to its file in `assets/audio/`.
enum Sound {
  find('find.wav'),
  miss('miss.wav'),
  hint('hint.wav'),
  complete('complete.wav'),
  timeUp('time_up.wav'),
  hurry('hurry.wav'),
  tick('tick.wav'),

  /// A tile taken, and two of a kind that meet.
  tile('tile.wav'),
  match('match.wav');

  const Sound(this.file);

  final String file;
}

/// The background music, mapped to its file in `assets/audio/`: every kind
/// of play has its own.
enum Music {
  /// The map and everything else that is not a play.
  map('music.wav'),
  search('music_search.mp3'),
  differences('music_differences.mp3'),
  puzzle('music_puzzle.mp3'),
  mahjong('music_mahjong.mp3');

  const Music(this.file);

  final String file;
}
