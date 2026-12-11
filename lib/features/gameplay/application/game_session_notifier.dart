import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../level/domain/level.dart';
import '../domain/game_mode.dart';
import '../domain/game_session.dart';
import '../domain/mode_rules.dart';
import '../domain/scene_hit_tester.dart';

/// A level and the mode it is played in.
typedef GameSetup = ({Level level, GameMode mode});

final timedModeRulesProvider = Provider<TimedModeRules>(
  (ref) => const TimedModeRules(),
);

/// Holds the running [GameSession] of a level. Auto-disposed when the player
/// leaves; invalidate it to restart the level.
final gameSessionProvider = NotifierProvider.autoDispose
    .family<GameSessionNotifier, GameSession, GameSetup>(
      GameSessionNotifier.new,
    );

class GameSessionNotifier extends Notifier<GameSession> {
  GameSessionNotifier(this.setup);

  final GameSetup setup;

  DateTime _now() => ref.read(clockProvider)();

  @override
  GameSession build() {
    final (:level, :mode) = setup;
    final rules = ref.read(timedModeRulesProvider);
    final timed = mode == GameMode.timed;
    return GameSession.start(
      level,
      mode: mode,
      startedAt: _now(),
      timeLimit: timed ? rules.timeLimitFor(level) : null,
      missPenalty: timed ? rules.missPenalty : Duration.zero,
      // The story intro is read before the search (and its clock) starts.
      paused: mode == GameMode.story && level.story != null,
    );
  }

  TapOutcome tap(ScenePoint point, {required double tolerance}) {
    final (next, outcome) = state.tap(point, tolerance: tolerance, at: _now());
    state = next;
    return outcome;
  }

  /// Ends the level if its clock ran out; call regularly while playing.
  void tick() => state = state.expireIfDue(_now());

  void pause() => state = state.pause(_now());

  void resume() => state = state.resume(_now());

  void recordHint() => state = state.withHintUsed();
}
