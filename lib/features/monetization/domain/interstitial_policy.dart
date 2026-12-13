/// When a full-screen ad may follow a finished level.
///
/// Pure rules, so they are unit-testable: no ad in the first levels, one
/// after every few finished levels at most, and never two close together.
class InterstitialPolicy {
  InterstitialPolicy({
    this.freeLevels = 5,
    this.levelsBetween = 3,
    this.minGap = const Duration(minutes: 3),
  });

  /// Levels up to this number never show an ad.
  final int freeLevels;

  /// Finished levels needed between two ads.
  final int levelsBetween;

  /// Shortest time between two ads.
  final Duration minGap;

  int _finishedSinceAd = 0;
  DateTime? _lastShown;

  /// Counts a finished level; [levelNumber] is its place in the game (from 1).
  void recordFinished(int levelNumber) {
    if (levelNumber > freeLevels) _finishedSinceAd++;
  }

  /// Whether an ad may be shown now.
  bool shouldShow(DateTime now) {
    if (_finishedSinceAd < levelsBetween) return false;
    final last = _lastShown;
    return last == null || now.difference(last) >= minGap;
  }

  /// Starts the count again after an ad was shown.
  void recordShown(DateTime now) {
    _finishedSinceAd = 0;
    _lastShown = now;
  }
}
