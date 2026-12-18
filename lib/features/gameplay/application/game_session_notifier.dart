import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../level/domain/level.dart';
import '../domain/game_session.dart';
import '../domain/scene_hit_tester.dart';

/// Holds the running [GameSession] of a level. Auto-disposed when the player
/// leaves; invalidate it to restart the level.
final gameSessionProvider = NotifierProvider.autoDispose
    .family<GameSessionNotifier, GameSession, Level>(GameSessionNotifier.new);

class GameSessionNotifier extends Notifier<GameSession> {
  GameSessionNotifier(this.level);

  final Level level;

  DateTime _now() => ref.read(clockProvider)();

  /// Wrong taps a play allows: the next one after the last life ends it.
  static const int lives = 3;

  /// Seconds a wrong tap takes off the clock of a timed level.
  static const Duration missPenalty = Duration(seconds: 5);

  @override
  GameSession build() {
    final seconds = level.timeLimitSeconds;
    return GameSession.start(
      level,
      startedAt: _now(),
      lives: lives,
      timeLimit: seconds == null ? null : Duration(seconds: seconds),
      missPenalty: seconds == null ? Duration.zero : missPenalty,
    );
  }

  /// Ends a timed play whose clock has run out.
  void expire() {
    final next = state.expireIfDue(_now());
    if (!identical(next, state)) state = next;
  }

  TapOutcome tap(ScenePoint point, {required double tolerance}) {
    final (next, outcome) = state.tap(point, tolerance: tolerance, at: _now());
    state = next;
    return outcome;
  }

  void pause() => state = state.pause(_now());

  void resume() => state = state.resume(_now());

  void recordHint() => state = state.withHintUsed();

  /// Gives back a life after the last one went (paid for with an ad).
  void extraLife() => state = state.withExtraLife(_now());

  /// Clock time given back after it ran out (paid for with an ad).
  static const Duration extraTime = Duration(seconds: 60);

  /// Puts [extraTime] on the clock after it ran out.
  void addExtraTime() => state = state.withExtraTime(extraTime, _now());
}
