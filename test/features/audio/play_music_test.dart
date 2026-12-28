import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/audio/domain/sound.dart';
import 'package:hidden_world/features/audio/presentation/play_music.dart';
import 'package:hidden_world/features/gameplay/presentation/gameplay_screen.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';

void main() {
  test('every sound and music has its file', () {
    for (final file in [
      for (final sound in Sound.values) sound.file,
      for (final music in Music.values) music.file,
    ]) {
      expect(File('assets/audio/$file').existsSync(), isTrue, reason: file);
    }
  });

  testWidgets('a play has its music, then the map its own again', (
    tester,
  ) async {
    final audio = FakeAudioPlayer();
    Future<void> show(List<Music> plays) => tester.pumpWidget(
      ProviderScope(
        overrides: [audioPlayerProvider.overrideWithValue(audio)],
        child: Column(
          children: [
            for (final music in plays)
              PlayMusic(
                key: ValueKey(music),
                music: music,
                child: const SizedBox(),
              ),
          ],
        ),
      ),
    );

    await show([]);
    expect(audio.music, Music.map);
    await show([Music.search]);
    expect(audio.music, Music.search);
    // The next level comes before the last one goes.
    await show([Music.search, Music.mahjong]);
    expect(audio.music, Music.mahjong);
    await show([Music.mahjong]);
    expect(audio.music, Music.mahjong);
    await show([]);
    expect(audio.music, Music.map);
  });

  testWidgets('a search has its music while it still loads', (tester) async {
    final audio = FakeAudioPlayer();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPlayerProvider.overrideWithValue(audio),
          levelProvider.overrideWith((ref, id) => Completer<Level>().future),
        ],
        child: const MaterialApp(home: GameplayScreen(levelId: 'any')),
      ),
    );
    expect(audio.music, Music.search);
  });
}
