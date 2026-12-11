import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  void missed() => _emit(Sound.miss, HapticFeedback.lightImpact);

  void hint() => _emit(Sound.hint, null);

  void levelComplete() => _emit(Sound.complete, HapticFeedback.mediumImpact);

  void timeUp() => _emit(Sound.timeUp, HapticFeedback.heavyImpact);

  void _emit(Sound sound, Future<void> Function()? haptic) {
    if (settings.soundEffects) player.play(sound);
    if (settings.haptics && haptic != null) unawaited(haptic());
  }
}
