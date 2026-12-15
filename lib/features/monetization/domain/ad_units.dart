import 'package:flutter/foundation.dart';

/// AdMob ad unit ids.
///
/// Debug and profile builds always use Google's public TEST ids: they fill
/// with a sample ad and never pay, so testing can never harm the AdMob
/// account. Release builds use the game's own ids once they are filled in
/// below; until then they use the test ids too.
///
/// The AdMob app id lives in android/gradle.properties (admobAppId) and
/// ios/Runner/Info.plist (GADApplicationIdentifier).
abstract final class AdUnits {
  // The game's own ids from the AdMob console ("ca-app-pub-…/…").
  static const String _androidRewarded =
      'ca-app-pub-6425907894199062/4782658895';
  static const String _androidInterstitial =
      'ca-app-pub-6425907894199062/2483798612';
  static const String _iosRewarded = 'ca-app-pub-6425907894199062/9644600777';
  static const String _iosInterstitial =
      'ca-app-pub-6425907894199062/1297180772';

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get rewarded => _pick(
    real: _ios ? _iosRewarded : _androidRewarded,
    test: _ios
        ? 'ca-app-pub-3940256099942544/1712485313'
        : 'ca-app-pub-3940256099942544/5224354917',
  );

  static String get interstitial => _pick(
    real: _ios ? _iosInterstitial : _androidInterstitial,
    test: _ios
        ? 'ca-app-pub-3940256099942544/4411468910'
        : 'ca-app-pub-3940256099942544/1033173712',
  );

  /// A release build for testing on our own phones: built with
  /// `--dart-define=TEST_ADS=true`, it shows Google's test ads, never real
  /// ones, which we must not see or tap ourselves.
  static const bool _testAds = bool.fromEnvironment('TEST_ADS');

  static String _pick({required String real, required String test}) =>
      kReleaseMode && !_testAds && real.isNotEmpty ? real : test;
}
