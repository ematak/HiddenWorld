import '../../level/domain/level.dart';
import 'game_mode.dart';
import 'scene_hit_tester.dart';

/// What a tap on the scene did.
sealed class TapOutcome {
  const TapOutcome();
}

/// A new object was found.
final class ObjectFound extends TapOutcome {
  const ObjectFound(this.object, {required this.completesLevel});

  final HiddenObject object;
  final bool completesLevel;
}

/// The tap hit an object that was found earlier: neither reward nor penalty.
final class AlreadyFound extends TapOutcome {
  const AlreadyFound(this.object);

  final HiddenObject object;
}

/// The tap hit nothing.
final class Miss extends TapOutcome {
  const Miss();
}

/// The tap was ignored: the level is over (finished or out of time) or
/// paused.
final class SessionOver extends TapOutcome {
  const SessionOver();
}

/// Immutable state of one play-through of a level. Pure Dart: every rule of
/// the game lives here, not in Flame or widgets, so it is unit-testable.
///
/// Times always come from the caller, never `DateTime.now()`, so rules stay
/// deterministic in tests. Play time is "active" time: pauses don't count.
class GameSession {
  /// Starts a play of [level]. A [timeLimit] makes it a race against the
  /// clock, and each miss takes [missPenalty] off it. A session started
  /// [paused] (e.g. behind the story intro) waits for [resume].
  GameSession.start(
    this.level, {
    required this.startedAt,
    this.mode = GameMode.classic,
    this.timeLimit,
    this.missPenalty = Duration.zero,
    bool paused = false,
  }) : _hitTester = SceneHitTester(level),
       foundIds = const {},
       misses = 0,
       hintsUsed = 0,
       pausedAt = paused ? startedAt : null,
       pausedTotal = Duration.zero,
       endedAt = null,
       isTimeUp = false;

  const GameSession._({
    required this.level,
    required this._hitTester,
    required this.mode,
    required this.timeLimit,
    required this.missPenalty,
    required this.foundIds,
    required this.misses,
    required this.hintsUsed,
    required this.startedAt,
    required this.pausedAt,
    required this.pausedTotal,
    required this.endedAt,
    required this.isTimeUp,
  });

  final Level level;
  final SceneHitTester _hitTester;
  final GameMode mode;

  /// Null when the mode has no clock.
  final Duration? timeLimit;
  final Duration missPenalty;

  final Set<String> foundIds;
  final int misses;
  final int hintsUsed;
  final DateTime startedAt;

  /// When the current pause began; null while playing.
  final DateTime? pausedAt;

  /// Sum of all finished pauses.
  final Duration pausedTotal;

  /// When the level ended, by the last find or by running out of time.
  final DateTime? endedAt;

  /// True when the clock ran out before everything was found.
  final bool isTimeUp;

  List<HiddenObject> get targets => level.objects;

  int get foundCount => foundIds.length;

  bool get isComplete => foundIds.length == targets.length;

  bool get isOver => isComplete || isTimeUp;

  bool get isPaused => pausedAt != null;

  /// Set by the tap that finds the last object.
  DateTime? get completedAt => isComplete ? endedAt : null;

  /// Play time from start to the end of the level; null while playing.
  Duration? get elapsed {
    final end = endedAt;
    return end == null ? null : activeTimeAt(end);
  }

  bool isFound(HiddenObject object) => foundIds.contains(object.id);

  /// Play time at [now], not counting pauses; it stops when the level ends.
  Duration activeTimeAt(DateTime now) {
    final end = endedAt ?? pausedAt ?? now;
    final active = end.difference(startedAt) - pausedTotal;
    return active.isNegative ? Duration.zero : active;
  }

  /// Time left on the clock at [now]; null when the mode has no clock.
  Duration? timeLeftAt(DateTime now) {
    final limit = timeLimit;
    if (limit == null) return null;
    final left = limit - missPenalty * misses - activeTimeAt(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// The object a hint should point at: the first one not yet found. Null
  /// when no hint can be given (level over or paused).
  HiddenObject? get hintTarget {
    if (isOver || isPaused) return null;
    for (final object in targets) {
      if (!isFound(object)) return object;
    }
    return null;
  }

  /// Counts a hint that was given (and paid for).
  GameSession withHintUsed() => _copy(hintsUsed: hintsUsed + 1);

  /// Ends the level if the clock has run out by [now]. Cheap to call often:
  /// returns this same session when nothing changes.
  GameSession expireIfDue(DateTime now) {
    if (isOver || isPaused) return this;
    final left = timeLeftAt(now);
    if (left == null || left > Duration.zero) return this;
    return _copy(endedAt: now, isTimeUp: true);
  }

  /// Stops the clock at [at]. Has no effect once the level is over.
  GameSession pause(DateTime at) {
    final live = expireIfDue(at);
    if (live.isOver || live.isPaused) return live;
    return live._copy(pausedAt: at);
  }

  /// Restarts the clock at [at] after a pause.
  GameSession resume(DateTime at) {
    final since = pausedAt;
    if (since == null) return this;
    return _copy(
      pausedAt: null,
      pausedTotal: pausedTotal + at.difference(since),
    );
  }

  /// Applies a tap at [point] (scene pixels) made at time [at]. [tolerance]
  /// is how far, in scene pixels, a tap may land outside an object and
  /// still hit it.
  (GameSession, TapOutcome) tap(
    ScenePoint point, {
    required double tolerance,
    required DateTime at,
  }) {
    final live = expireIfDue(at);
    if (live.isOver || live.isPaused) return (live, const SessionOver());

    final newObject = _hitTester.objectAt(
      point,
      tolerance: tolerance,
      where: (object) => !isFound(object),
    );
    if (newObject != null) {
      final found = Set<String>.unmodifiable({...foundIds, newObject.id});
      final completes = found.length == targets.length;
      final next = _copy(foundIds: found, endedAt: completes ? at : null);
      return (next, ObjectFound(newObject, completesLevel: completes));
    }

    final oldObject = _hitTester.objectAt(point, tolerance: tolerance);
    if (oldObject != null) return (this, AlreadyFound(oldObject));

    // A miss may use up the last of the clock.
    return (_copy(misses: misses + 1).expireIfDue(at), const Miss());
  }

  static const Object _unchanged = Object();

  GameSession _copy({
    Set<String>? foundIds,
    int? misses,
    int? hintsUsed,
    Object? pausedAt = _unchanged,
    Duration? pausedTotal,
    DateTime? endedAt,
    bool? isTimeUp,
  }) => GameSession._(
    level: level,
    hitTester: _hitTester,
    mode: mode,
    timeLimit: timeLimit,
    missPenalty: missPenalty,
    foundIds: foundIds ?? this.foundIds,
    misses: misses ?? this.misses,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    startedAt: startedAt,
    pausedAt: identical(pausedAt, _unchanged)
        ? this.pausedAt
        : pausedAt as DateTime?,
    pausedTotal: pausedTotal ?? this.pausedTotal,
    endedAt: endedAt ?? this.endedAt,
    isTimeUp: isTimeUp ?? this.isTimeUp,
  );
}
