import 'package:flutter/foundation.dart';

/// AdMob ad unit ids.
///
/// These are Google's public TEST ids: they always fill with a sample ad and
/// never pay. Before release, replace them with the game's own ids (and the
/// app id in AndroidManifest.xml and Info.plist). Showing real ads with test
/// ids is impossible, and testing with real ids risks the AdMob account.
abstract final class AdUnits {
  static String get rewarded => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ca-app-pub-3940256099942544/1712485313',
    _ => 'ca-app-pub-3940256099942544/5224354917',
  };

  static String get interstitial => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ca-app-pub-3940256099942544/4411468910',
    _ => 'ca-app-pub-3940256099942544/1033173712',
  };
}
