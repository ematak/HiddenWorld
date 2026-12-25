import 'dart:math' as math;

import '../../level/domain/level.dart';
import 'mode_rules.dart';
import 'scene_hit_tester.dart';

/// What a tap on the scene did.
sealed class TapOutcome {
  const TapOutcome();
}

/// A new object was found.
final class ObjectFound extends TapOutcome {
  const ObjectFound(
    this.object, {
    required this.completesLevel,
    this.combo = 1,
    this.points = 0,
    this.timeBonus = Duration.zero,
  });

  final HiddenObject object;
  final bool completesLevel;

  /// Place of this find in the current combo: 1 for a find on its own.
  final int combo;

  /// Points the find scored.
  final int points;

  /// Time added to the clock by the find.
  final Duration timeBonus;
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
  /// clock, and each miss takes [missPenalty] off it. With [lives], that
  /// many misses end the play, and a [searchLimit] without a find counts
  /// as a miss. A session started [paused] (e.g. behind the
  /// story intro) waits for [resume].
  GameSession.start(
    this.level, {
    required this.startedAt,
    this.timeLimit,
    this.lives,
    this.searchLimit,
    this.missPenalty = Duration.zero,
    this.comboRules = const ComboRules(),
    bool paused = false,
  }) : _hitTester = SceneHitTester(level),
       foundIds = const {},
       score = 0,
       combo = 0,
       bestCombo = 0,
       lastFindAt = null,
       timeBonus = Duration.zero,
       searchFrom = Duration.zero,
       lapses = 0,
       misses = 0,
       hintsUsed = 0,
       pausedAt = paused ? startedAt : null,
       pausedTotal = Duration.zero,
       endedAt = null,
       isTimeUp = false;

  const GameSession._({
    required this.level,
    required this._hitTester,
    required this.timeLimit,
    required this.lives,
    required this.searchLimit,
    required this.missPenalty,
    required this.comboRules,
    required this.foundIds,
    required this.score,
    required this.combo,
    required this.bestCombo,
    required this.lastFindAt,
    required this.timeBonus,
    required this.searchFrom,
    required this.lapses,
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

  /// Null when the play has no clock.
  final Duration? timeLimit;
  final Duration missPenalty;

  /// How many misses end the play; null for no limit.
  final int? lives;

  /// How long the player may go without a find before it counts as a
  /// miss; null for no limit.
  final Duration? searchLimit;
  final ComboRules comboRules;

  final Set<String> foundIds;

  /// Points scored so far; finds in a combo score more.
  final int score;

  /// Length of the running combo; 0 after a miss.
  final int combo;

  /// Longest combo of the play.
  final int bestCombo;

  /// Play time (see [activeTimeAt]) of the latest find.
  final Duration? lastFindAt;

  /// Time added to the clock by combos.
  final Duration timeBonus;

  /// Play time the running [searchLimit] counts from: the start, the
  /// latest find or the latest lapse.
  final Duration searchFrom;

  /// How many times [searchLimit] ran out.
  final int lapses;

  /// Taps that hit nothing, and [lapses].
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

  bool get isOver => isComplete || isTimeUp || isOutOfLives;

  /// Lives not yet lost; null when the play has no lives.
  int? get livesLeft {
    final lives = this.lives;
    return lives == null ? null : math.max(0, lives - misses);
  }

  /// True when the last life went before everything was found.
  bool get isOutOfLives => livesLeft == 0 && !isComplete;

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

  /// Time left on the clock at [now]; null when the play has no clock.
  Duration? timeLeftAt(DateTime now) {
    final limit = timeLimit;
    if (limit == null) return null;
    final left = limit + timeBonus - missPenalty * misses - activeTimeAt(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// Time left at [now] to find something before a life is lost; null when
  /// the play has no such limit.
  Duration? searchLeftAt(DateTime now) {
    final limit = searchLimit;
    if (limit == null) return null;
    final left = limit - (activeTimeAt(now) - searchFrom);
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

  /// Ends the level if the clock has run out by [now], and takes a life if
  /// the time to find something has. Cheap to call often:
  /// returns this same session when nothing changes.
  GameSession expireIfDue(DateTime now) {
    if (isOver || isPaused) return this;
    final left = timeLeftAt(now);
    if (left != null && left <= Duration.zero) {
      return _copy(endedAt: now, isTimeUp: true);
    }
    final search = searchLeftAt(now);
    if (search == null || search > Duration.zero) return this;
    final lapsed = _copy(
      misses: misses + 1,
      lapses: lapses + 1,
      combo: 0,
      searchFrom: activeTimeAt(now),
    );
    return lapsed.isOutOfLives ? lapsed._copy(endedAt: now) : lapsed;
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
      final now = live.activeTimeAt(at);
      final last = live.lastFindAt;
      final chained = last != null && now - last <= comboRules.window;
      final combo = chained ? live.combo + 1 : 1;
      final points =
          comboRules.pointsPerFind *
          math.min<int>(combo, comboRules.maxMultiplier);
      final bonus = chained && timeLimit != null && !completes
          ? comboRules.timeBonusPerCombo
          : Duration.zero;
      final next = live._copy(
        foundIds: found,
        endedAt: completes ? at : null,
        score: score + points,
        combo: combo,
        bestCombo: math.max(bestCombo, combo),
        lastFindAt: now,
        searchFrom: now,
        timeBonus: timeBonus + bonus,
      );
      final outcome = ObjectFound(
        newObject,
        completesLevel: completes,
        combo: combo,
        points: points,
        timeBonus: bonus,
      );
      return (next, outcome);
    }

    final oldObject = _hitTester.objectAt(point, tolerance: tolerance);
    if (oldObject != null) return (live, AlreadyFound(oldObject));

    // A miss may use up the last life, or the last of the clock.
    final missed = live._copy(misses: live.misses + 1, combo: 0);
    if (missed.isOutOfLives) return (missed._copy(endedAt: at), const Miss());
    return (missed.expireIfDue(at), const Miss());
  }

  /// One more life after the last one went, at [at]: play goes on, and the
  /// time spent out of lives does not count.
  GameSession withExtraLife(DateTime at) {
    final ended = endedAt;
    if (!isOutOfLives || ended == null) return this;
    return GameSession._(
      level: level,
      hitTester: _hitTester,
      timeLimit: timeLimit,
      lives: lives! + 1,
      searchLimit: searchLimit,
      missPenalty: missPenalty,
      comboRules: comboRules,
      foundIds: foundIds,
      score: score,
      combo: combo,
      bestCombo: bestCombo,
      lastFindAt: lastFindAt,
      timeBonus: timeBonus,
      // The new life starts with the whole search time.
      searchFrom: activeTimeAt(ended),
      lapses: lapses,
      misses: misses,
      hintsUsed: hintsUsed,
      startedAt: startedAt,
      pausedAt: pausedAt,
      pausedTotal: pausedTotal + at.difference(ended),
      endedAt: null,
      isTimeUp: isTimeUp,
    );
  }

  static const Object _unchanged = Object();

  GameSession _copy({
    Set<String>? foundIds,
    int? score,
    int? combo,
    int? bestCombo,
    Duration? lastFindAt,
    Duration? timeBonus,
    Duration? searchFrom,
    int? lapses,
    int? misses,
    int? hintsUsed,
    Object? pausedAt = _unchanged,
    Duration? pausedTotal,
    DateTime? endedAt,
    bool? isTimeUp,
  }) => GameSession._(
    level: level,
    hitTester: _hitTester,
    timeLimit: timeLimit,
    lives: lives,
    searchLimit: searchLimit,
    missPenalty: missPenalty,
    comboRules: comboRules,
    foundIds: foundIds ?? this.foundIds,
    score: score ?? this.score,
    combo: combo ?? this.combo,
    bestCombo: bestCombo ?? this.bestCombo,
    lastFindAt: lastFindAt ?? this.lastFindAt,
    timeBonus: timeBonus ?? this.timeBonus,
    searchFrom: searchFrom ?? this.searchFrom,
    lapses: lapses ?? this.lapses,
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
