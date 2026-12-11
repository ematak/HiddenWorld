import '../../level/domain/level.dart';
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

/// The tap came after the level was finished and was ignored.
final class SessionOver extends TapOutcome {
  const SessionOver();
}

/// Immutable state of one play-through of a level. Pure Dart: every rule of
/// the game lives here, not in Flame, so it is unit-testable.
///
/// Game modes (timed, story), hints and penalties build on this in Phase 4.
class GameSession {
  /// Times come from the caller, never `DateTime.now()`, so rules stay
  /// deterministic in tests.
  GameSession.start(this.level, {required this.startedAt})
    : _hitTester = SceneHitTester(level),
      foundIds = const {},
      misses = 0,
      completedAt = null;

  const GameSession._(
    this.level,
    this._hitTester,
    this.foundIds,
    this.misses,
    this.startedAt,
    this.completedAt,
  );

  final Level level;
  final SceneHitTester _hitTester;
  final Set<String> foundIds;
  final int misses;
  final DateTime startedAt;

  /// Set by the tap that finds the last object.
  final DateTime? completedAt;

  List<HiddenObject> get targets => level.objects;

  int get foundCount => foundIds.length;

  bool get isComplete => foundIds.length == targets.length;

  /// Time from start to the last find; null while still playing.
  Duration? get elapsed => completedAt?.difference(startedAt);

  bool isFound(HiddenObject object) => foundIds.contains(object.id);

  /// Applies a tap at [point] (scene pixels) made at time [at]. [tolerance]
  /// is how far, in scene pixels, a tap may land outside an object and
  /// still hit it.
  (GameSession, TapOutcome) tap(
    ScenePoint point, {
    required double tolerance,
    required DateTime at,
  }) {
    if (isComplete) return (this, const SessionOver());

    final newObject = _hitTester.objectAt(
      point,
      tolerance: tolerance,
      where: (object) => !isFound(object),
    );
    if (newObject != null) {
      final found = Set<String>.unmodifiable({...foundIds, newObject.id});
      final completes = found.length == targets.length;
      final next = GameSession._(
        level,
        _hitTester,
        found,
        misses,
        startedAt,
        completes ? at : null,
      );
      return (next, ObjectFound(newObject, completesLevel: completes));
    }

    final oldObject = _hitTester.objectAt(point, tolerance: tolerance);
    if (oldObject != null) return (this, AlreadyFound(oldObject));

    return (
      GameSession._(
        level,
        _hitTester,
        foundIds,
        misses + 1,
        startedAt,
        completedAt,
      ),
      const Miss(),
    );
  }
}
