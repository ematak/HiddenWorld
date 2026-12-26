import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../../settings/application/settings_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../data/audio_player.dart';
import '../domain/sound.dart';

final audioPlayerProvider = Provider<AudioPlayer>((ref) => FlameAudioPlayer());

/// Rebuilt whenever settings change. Screens that give feedback watch it,
/// which also keeps the settings loaded before the first sound.
final gameFeedbackProvider = Provider<GameFeedback>(
  (ref) => GameFeedback(
    settings: ref.watch(settingsProvider),
    player: ref.watch(audioPlayerProvider),
  ),
);

/// Sound and vibration for game events, honouring the player's settings.
class GameFeedback {
  const GameFeedback({required this.settings, required this.player});

  final AppSettings settings;
  final AudioPlayer player;

  void found() => _emit(Sound.find, HapticFeedback.selectionClick);

  /// A tile goes to the tray.
  void tileTaken() => _emit(Sound.tile, HapticFeedback.selectionClick);

  /// Two tiles of a kind meet.
  void matched() => _emit(Sound.match, HapticFeedback.lightImpact);

  void missed() => _emit(Sound.miss, _buzz);

  void hint() => _emit(Sound.hint, null);

  void levelComplete() => _emit(Sound.complete, HapticFeedback.mediumImpact);

  void timeUp() => _emit(Sound.timeUp, HapticFeedback.heavyImpact);

  /// The time to find something is running low: a soft double note and a
  /// light buzz, once.
  void hurry() => _emit(Sound.hurry, () => _buzz(duration: 70, amplitude: 90));

  /// One of the last seconds before a life goes: a quiet tick, barely felt.
  void lastSeconds() =>
      _emit(Sound.tick, () => _buzz(duration: 25, amplitude: 80));

  void _emit(Sound sound, Future<void> Function()? haptic) {
    if (settings.soundEffects) player.play(sound);
    if (settings.haptics && haptic != null) unawaited(haptic());
  }

  /// A short buzz that is felt: the system's light tap is too faint on
  /// many phones, or off with their touch feedback.
  static Future<void> _buzz({int duration = 45, int amplitude = 140}) async {
    try {
      await Vibration.vibrate(duration: duration, amplitude: amplitude);
    } on Object {
      // No vibrator, or none in tests: nothing to feel.
    }
  }
}
