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
  // The game's own ids from the AdMob console ("ca-app-pub-…/…"); empty
  // until the AdMob account is ready.
  static const String _androidRewarded = '';
  static const String _androidInterstitial = '';
  static const String _iosRewarded = '';
  static const String _iosInterstitial = '';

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

  static String _pick({required String real, required String test}) =>
      kReleaseMode && real.isNotEmpty ? real : test;
}
