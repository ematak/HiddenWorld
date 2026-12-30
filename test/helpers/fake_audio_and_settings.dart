import 'dart:async';

import 'package:hidden_world/features/audio/data/audio_player.dart';
import 'package:hidden_world/features/audio/domain/sound.dart';
import 'package:hidden_world/features/settings/data/settings_repository.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';

/// Silent [AudioPlayer] that records what would have played.
class FakeAudioPlayer implements AudioPlayer {
  final List<Sound> played = [];
  bool musicPlaying = false;
  Music music = Music.map;
  bool inBackground = false;
  int preloads = 0;

  @override
  Future<void> preload() async => preloads++;

  @override
  void play(Sound sound) => played.add(sound);

  @override
  Future<void> setMusicPlaying(bool playing) async => musicPlaying = playing;

  @override
  Future<void> setMusic(Music music) async => this.music = music;

  @override
  Future<void> setInBackground(bool inBackground) async =>
      this.inBackground = inBackground;
}

/// In-memory [SettingsRepository].
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([Map<String, String>? stored]) : stored = {...?stored};

  final Map<String, String> stored;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<AppSettings> watch() async* {
    yield AppSettings.fromStored(stored);
    yield* _changes.stream.map((_) => AppSettings.fromStored(stored));
  }

  @override
  Future<void> setFlag(String key, {required bool enabled}) async {
    stored[key] = '$enabled';
    _changes.add(null);
  }
}
