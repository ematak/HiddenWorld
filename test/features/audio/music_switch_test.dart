import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/audio/data/music_switch.dart';
import 'package:hidden_world/features/audio/domain/sound.dart';

class _Track implements MusicTrack {
  bool playing = false;

  @override
  Future<void> resume() async => playing = true;

  @override
  Future<void> pause() async => playing = false;
}

void main() {
  late Map<Music, _Track> tracks;
  late Map<Music, Completer<void>> slow;
  late List<Music> loads;
  late MusicSwitch music;

  List<Music> playing() => [
    for (final MapEntry(:key, :value) in tracks.entries)
      if (value.playing) key,
  ];

  setUp(() {
    tracks = {};
    slow = {};
    loads = [];
    music = MusicSwitch((which) async {
      loads.add(which);
      await slow[which]?.future;
      return tracks[which] = _Track();
    });
  });

  test('one music at a time, and each is loaded once', () async {
    for (final which in [...Music.values, ...Music.values]) {
      await music.want(which);
      await pumpEventQueue();
      expect(playing(), [which]);
    }
    expect(loads, Music.values);
    await music.want(null);
    expect(playing(), isEmpty);
  });

  test('a music that loads late does not come over the next one', () async {
    slow[Music.search] = Completer();
    await music.want(Music.search);
    await music.want(Music.mahjong);
    await pumpEventQueue();
    expect(playing(), [Music.mahjong]);
    slow[Music.search]!.complete();
    await pumpEventQueue();
    expect(playing(), [Music.mahjong]);
    await music.want(Music.search);
    expect(playing(), [Music.search]);
    expect(loads, [Music.search, Music.mahjong]);
  });

  test('a music that loads late still starts when it is wanted', () async {
    slow[Music.search] = Completer();
    await music.want(Music.map);
    await pumpEventQueue();
    await music.want(Music.search);
    await pumpEventQueue();
    expect(playing(), isEmpty);
    slow[Music.search]!.complete();
    await pumpEventQueue();
    expect(playing(), [Music.search]);
  });

  test('quick changes end with the last wish alone', () async {
    for (final which in Music.values) {
      unawaited(music.want(which));
    }
    unawaited(music.want(null));
    unawaited(music.want(Music.puzzle));
    await pumpEventQueue();
    expect(playing(), [Music.puzzle]);
  });
}
