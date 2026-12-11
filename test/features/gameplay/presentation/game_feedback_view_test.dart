import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/audio/domain/sound.dart';
import 'package:hidden_world/features/gameplay/domain/game_mode.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';

import '../../../helpers/fake_audio_and_settings.dart';
import '../../../helpers/gameplay_harness.dart';
import '../../../helpers/level_fixtures.dart';

void main() {
  late ManualClock clock;
  late FakeAudioPlayer audio;

  setUp(() {
    clock = ManualClock();
    audio = FakeAudioPlayer();
  });

  Future<void> tap(WidgetTester tester, ({double x, double y}) at) =>
      tapScene(tester, at.x, at.y);

  testWidgets('finds, misses and the finish each have their sound', (
    tester,
  ) async {
    await pumpGameplay(
      tester,
      level: testLevel(),
      clock: clock.call,
      audio: audio,
    );

    await tap(tester, onNothing);
    await tap(tester, onCup);
    await tap(tester, onKey);

    // The last find plays the fanfare instead of the find chime.
    expect(audio.played, [Sound.miss, Sound.find, Sound.complete]);
  });

  testWidgets('a bought hint plays its sound', (tester) async {
    await pumpGameplay(
      tester,
      level: testLevel(),
      clock: clock.call,
      audio: audio,
      gold: 100,
    );

    await tester.tap(find.text('İpucu'));
    await pumpFrames(tester);

    expect(audio.played, [Sound.hint]);
  });

  testWidgets('running out of time plays its sound once', (tester) async {
    await pumpGameplay(
      tester,
      level: testLevel(),
      mode: GameMode.timed,
      clock: clock.call,
      audio: audio,
    );

    clock.advance(const Duration(minutes: 1));
    await pumpFrames(tester, 4);

    expect(audio.played, [Sound.timeUp]);
  });

  testWidgets('turning sound effects off silences the game', (tester) async {
    await pumpGameplay(
      tester,
      level: testLevel(),
      clock: clock.call,
      audio: audio,
      settings: FakeSettingsRepository({SettingKeys.soundEffects: 'false'}),
    );

    await tap(tester, onNothing);
    await tap(tester, onCup);

    expect(audio.played, isEmpty);
  });
}
