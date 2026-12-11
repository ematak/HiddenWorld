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
  GameSession.start(this.level)
    : _hitTester = SceneHitTester(level),
      foundIds = const {},
      misses = 0;

  const GameSession._(this.level, this._hitTester, this.foundIds, this.misses);

  final Level level;
  final SceneHitTester _hitTester;
  final Set<String> foundIds;
  final int misses;

  List<HiddenObject> get targets => level.objects;

  int get foundCount => foundIds.length;

  bool get isComplete => foundIds.length == targets.length;

  bool isFound(HiddenObject object) => foundIds.contains(object.id);

  /// Applies a tap at [point] (scene pixels). [tolerance] is how far, in
  /// scene pixels, a tap may land outside an object and still hit it.
  (GameSession, TapOutcome) tap(ScenePoint point, {required double tolerance}) {
    if (isComplete) return (this, const SessionOver());

    final newObject = _hitTester.objectAt(
      point,
      tolerance: tolerance,
      where: (object) => !isFound(object),
    );
    if (newObject != null) {
      final next = GameSession._(
        level,
        _hitTester,
        Set.unmodifiable({...foundIds, newObject.id}),
        misses,
      );
      return (next, ObjectFound(newObject, completesLevel: next.isComplete));
    }

    final oldObject = _hitTester.objectAt(point, tolerance: tolerance);
    if (oldObject != null) return (this, AlreadyFound(oldObject));

    return (
      GameSession._(level, _hitTester, foundIds, misses + 1),
      const Miss(),
    );
  }
}
