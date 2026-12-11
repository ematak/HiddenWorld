import '../../level/domain/level.dart';

/// Tunable numbers of the timed mode, in one place.
class TimedModeRules {
  const TimedModeRules({
    this.secondsPerObject = 12,
    this.missPenalty = const Duration(seconds: 5),
  });

  /// Time allowed per object when a level does not set its own limit.
  final int secondsPerObject;

  /// Time taken off the clock by each wrong tap, so tapping everywhere
  /// does not pay.
  final Duration missPenalty;

  Duration timeLimitFor(Level level) => Duration(
    seconds: level.timeLimitSeconds ?? level.objects.length * secondsPerObject,
  );
}
