/// Shows ads. The game talks only to this, so tests and builds without ads
/// use [NoAdService].
abstract interface class AdService {
  /// Asks for privacy consent where the law needs it, then prepares ads.
  /// Safe to call once at start; never throws.
  Future<void> start();

  /// Shows a rewarded ad; true once the player has earned the reward,
  /// false if no ad could be shown or it was closed early.
  Future<bool> showRewarded();

  /// Shows a full-screen ad if one is ready; true if it was shown.
  Future<bool> showInterstitial();

  /// Whether the player must be offered a way to change their privacy
  /// choices (in the settings).
  Future<bool> privacyOptionsRequired();

  /// Opens the privacy choices form.
  Future<void> showPrivacyOptions();
}

/// No ads at all: in tests, and where ads are not supported.
class NoAdService implements AdService {
  const NoAdService();

  @override
  Future<void> start() async {}

  @override
  Future<bool> showRewarded() async => false;

  @override
  Future<bool> showInterstitial() async => false;

  @override
  Future<bool> privacyOptionsRequired() async => false;

  @override
  Future<void> showPrivacyOptions() async {}
}
