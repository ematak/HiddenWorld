import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/sound.dart';

/// One music, loaded and ready to go on where it was paused.
abstract interface class MusicTrack {
  Future<void> resume();

  Future<void> pause();
}

/// Lets one music play at a time, whatever order the wishes and the loading
/// come in.
///
/// A music that loads slowly never holds up the others, and starts only if
/// it is still the wanted one by then. Failures and hangs are logged and
/// ignored: music must never stop the game.
class MusicSwitch {
  MusicSwitch(this._load, {this.timeout = const Duration(seconds: 5)});

  final Future<MusicTrack> Function(Music music) _load;

  /// How long one command to a track may take.
  final Duration timeout;

  final Map<Music, MusicTrack> _tracks = {};
  final Set<Music> _loading = {};

  /// Told to play and not told to pause since, also if that has not come
  /// back yet: what has to be paused before another one plays.
  final Set<Music> _started = {};

  Music? _wanted;

  /// The commands go one after another, so quick changes apply in order.
  Future<void> _queue = Future.value();

  /// Plays [music] and nothing else; null is silence.
  Future<void> want(Music? music) {
    _wanted = music;
    return _queue = _queue.then((_) => _apply());
  }

  Future<void> _apply() async {
    for (final music in _started.toList()) {
      if (music == _wanted) continue;
      _started.remove(music);
      await _guard('pause ${music.name}', _tracks[music]!.pause());
    }
    // Read again: it may have changed during the pause.
    final wanted = _wanted;
    if (wanted == null || _started.contains(wanted)) return;
    final track = _tracks[wanted];
    if (track == null) {
      unawaited(_fetch(wanted));
      return;
    }
    if (_started.isNotEmpty) return;
    _started.add(wanted);
    await _guard('play ${wanted.name}', track.resume());
  }

  Future<void> _fetch(Music music) async {
    if (!_loading.add(music)) return;
    try {
      _tracks[music] = await _load(music);
      unawaited(want(_wanted));
    } on Object catch (error) {
      debugPrint('Audio load ${music.name} failed: $error');
    } finally {
      _loading.remove(music);
    }
  }

  Future<void> _guard(String what, Future<void> action) => action
      .timeout(timeout)
      .then<void>(
        (_) {},
        onError: (Object error) => debugPrint('Audio $what failed: $error'),
      );
}
