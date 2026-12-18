/// When a full-screen ad may follow a finished level.
///
/// Pure rules, so they are unit-testable: the first after the second
/// finished level, then one every second level at most, and never two
/// close together.
class InterstitialPolicy {
  InterstitialPolicy({
    this.freeLevels = 0,
    this.levelsBetween = 2,
    this.minGap = const Duration(seconds: 90),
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
