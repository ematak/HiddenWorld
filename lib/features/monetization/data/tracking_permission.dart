import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('kayip_eser/tracking');

/// Shows Apple's "Allow this app to track you?" window the first time the
/// game opens on an iPhone or iPad, and waits for the answer.
///
/// The game asks by itself instead of leaving it to an AdMob message: the
/// window must come up before any ad is requested, whatever the state of the
/// ad account. iOS keeps the answer and gives it to the ad SDK; the game
/// plays the same either way.
Future<void> askTrackingPermission() async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    await _channel.invokeMethod<void>('ask');
  } on Object catch (error) {
    debugPrint('Tracking permission: $error');
  }
}
