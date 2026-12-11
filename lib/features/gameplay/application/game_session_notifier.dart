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

  @override
  GameSession build() =>
      GameSession.start(level, startedAt: ref.read(clockProvider)());

  TapOutcome tap(ScenePoint point, {required double tolerance}) {
    final (next, outcome) = state.tap(
      point,
      tolerance: tolerance,
      at: ref.read(clockProvider)(),
    );
    state = next;
    return outcome;
  }
}
