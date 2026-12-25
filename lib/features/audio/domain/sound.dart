/// Every sound effect in the game, mapped to its file in `assets/audio/`.
enum Sound {
  find('find.wav'),
  miss('miss.wav'),
  hint('hint.wav'),
  complete('complete.wav'),
  timeUp('time_up.wav'),
  hurry('hurry.wav'),
  tick('tick.wav');

  const Sound(this.file);

  final String file;
}

/// The background music file in `assets/audio/`.
const String musicFile = 'music.wav';
