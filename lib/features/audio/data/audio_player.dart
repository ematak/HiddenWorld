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

  /// One long-lived music player. Its source is set once; afterwards music
  /// is paused and resumed, never reloaded (reloading the same file stalls
  /// on some Android devices).
  final ap.AudioPlayer _music = ap.AudioPlayer()
    ..audioCache = FlameAudio.audioCache;
  bool _musicLoaded = false;
  bool _wantMusic = false;
  bool _inBackground = false;

  /// Serializes music commands so quick toggles apply in order.
  Future<void> _musicQueue = Future.value();

  @override
  Future<void> preload() => _guard(
    'preload',
    () => FlameAudio.audioCache.loadAll([
      for (final sound in Sound.values) sound.file,
      musicFile,
    ]),
  );

  @override
  void play(Sound sound) => unawaited(
    _guard(
      'sound ${sound.name}',
      () => FlameAudio.play(sound.file, volume: _effectsVolume),
    ),
  );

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
