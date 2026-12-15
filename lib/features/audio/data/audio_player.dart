import 'dart:async';

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

import '../domain/sound.dart';

/// Plays sounds and music. Game code goes through `GameFeedback`, which
/// applies the player's settings; widget tests use a silent fake.
abstract interface class AudioPlayer {
  /// Loads every sound so the first play has no delay.
  Future<void> preload();

  void play(Sound sound);

  /// Starts the looping music, or stops it.
  Future<void> setMusicPlaying(bool playing);

  /// Holds the music while the app is in the background, without changing
  /// whether it should play.
  Future<void> setInBackground(bool inBackground);
}

/// [AudioPlayer] on top of flame_audio / audioplayers. Audio must never
/// crash or block the game, so failures and hangs are logged and ignored.
class FlameAudioPlayer implements AudioPlayer {
  static const double _effectsVolume = 0.8;
  static const double _musicVolume = 0.35;
  static const Duration _timeout = Duration(seconds: 5);

  /// Players kept for each sound effect, so the same sound can overlap
  /// itself (quick finds) this many times.
  static const int _playersPerSound = 2;

  /// Sound effects mix with the music instead of pausing it.
  static final ap.AudioContext _effectsContext = ap.AudioContextConfig(
    focus: ap.AudioContextConfigFocus.mixWithOthers,
  ).build();

  /// A fixed set of players for each sound effect, made once and used
  /// again and again. A new player for each sound (what FlameAudio.play
  /// does) is never released, and a low-latency player never reports that
  /// it finished, so each one went on asking the platform for its position
  /// on every frame: after a few levels hundreds of them flooded the main
  /// thread until the game froze and Android closed it.
  final Map<Sound, Future<List<ap.AudioPlayer>>> _effects = {};
  final Map<Sound, int> _nextEffect = {};

  /// One long-lived music player. Its source is set once; afterwards music
  /// is paused and resumed, never reloaded (reloading the same file stalls
  /// on some Android devices).
  final ap.AudioPlayer _music = ap.AudioPlayer()
    ..audioCache = FlameAudio.audioCache
    // Its position is never shown; asking for it every frame costs a
    // platform call per frame for as long as the music plays.
    ..positionUpdater = null;
  bool _musicLoaded = false;
  bool _wantMusic = false;
  bool _inBackground = false;

  /// Serializes music commands so quick toggles apply in order.
  Future<void> _musicQueue = Future.value();

  @override
  Future<void> preload() => _guard('preload', () async {
    await FlameAudio.audioCache.loadAll([
      for (final sound in Sound.values) sound.file,
      musicFile,
    ]);
    await Future.wait([for (final sound in Sound.values) _playersFor(sound)]);
  });

  @override
  void play(Sound sound) => unawaited(
    _guard('sound ${sound.name}', () async {
      final players = await _playersFor(sound);
      final i = _nextEffect[sound] ?? 0;
      _nextEffect[sound] = (i + 1) % players.length;
      // From the start, also if it is still playing.
      final player = players[i];
      await player.stop();
      await player.resume();
    }),
  );

  Future<List<ap.AudioPlayer>> _playersFor(Sound sound) =>
      _effects[sound] ??= _newEffectPlayers(sound);

  /// One after another, never together: on Android a low-latency player
  /// takes the loaded sound of the first player of the same file. Made
  /// together, the second came before the first had loaded, took nothing,
  /// and stayed silent: every other find made no sound.
  static Future<List<ap.AudioPlayer>> _newEffectPlayers(Sound sound) async => [
    for (var i = 0; i < _playersPerSound; i++) await _newEffectPlayer(sound),
  ];

  static Future<ap.AudioPlayer> _newEffectPlayer(Sound sound) async {
    final player = ap.AudioPlayer()
      ..audioCache = FlameAudio.audioCache
      // Nothing needs the position of a sound effect; without this it is
      // asked for on every frame while the player thinks it is playing.
      ..positionUpdater = null;
    await player.setAudioContext(_effectsContext);
    await player.setPlayerMode(ap.PlayerMode.lowLatency);
    // Kept loaded after playing, ready for the next time.
    await player.setReleaseMode(ap.ReleaseMode.stop);
    await player.setVolume(_effectsVolume);
    await player.setSource(ap.AssetSource(sound.file));
    return player;
  }

  @override
  Future<void> setMusicPlaying(bool playing) {
    _wantMusic = playing;
    return _applyMusic();
  }

  @override
  Future<void> setInBackground(bool inBackground) {
    _inBackground = inBackground;
    return _applyMusic();
  }

  Future<void> _applyMusic() => _musicQueue = _musicQueue.then(
    (_) => _guard('music', () async {
      final shouldPlay = _wantMusic && !_inBackground;
      if (!shouldPlay) {
        if (_music.state == ap.PlayerState.playing) await _music.pause();
        return;
      }
      if (!_musicLoaded) {
        await _music.setReleaseMode(ap.ReleaseMode.loop);
        await _music.setVolume(_musicVolume);
        await _music.setSource(ap.AssetSource(musicFile));
        _musicLoaded = true;
      }
      if (_music.state != ap.PlayerState.playing) await _music.resume();
    }),
  );

  static Future<void> _guard(String what, Future<void> Function() action) {
    return action()
        .timeout(_timeout)
        .then<void>(
          (_) {},
          onError: (Object error) => debugPrint('Audio $what failed: $error'),
        );
  }
}
