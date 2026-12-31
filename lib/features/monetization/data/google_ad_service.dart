import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../domain/ad_service.dart';
import '../domain/ad_units.dart';
import 'tracking_permission.dart';

/// AdMob ads behind Google's consent form (UMP).
///
/// Ads are requested only once consent allows it. One rewarded and one
/// full-screen ad are kept loaded, so they show without waiting.
class GoogleAdService implements AdService {
  GoogleAdService({this.debugEea = false, this.testDeviceIds = const []});

  /// Acts as if the player were in the EEA, so the consent form shows on a
  /// test device (`--dart-define=UMP_DEBUG_EEA=true`). Never in a release
  /// meant for players.
  final bool debugEea;

  /// Hashed ids of test devices for [debugEea] (printed in the device log).
  final List<String> testDeviceIds;

  static const _loadWait = Duration(seconds: 8);

  /// A loaded ad stops being shown after about an hour; one this old is
  /// swapped for a fresh one first.
  static const _adLife = Duration(minutes: 50);

  /// Waits before trying again after a rewarded ad failed to load: longer
  /// each time, up to the last.
  static const _retryWaits = [
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];

  Future<void>? _starting;
  bool _ready = false;
  RewardedAd? _rewarded;
  DateTime? _rewardedLoadedAt;
  int _rewardedFailures = 0;
  Timer? _rewardedRetry;
  final ValueNotifier<bool> _rewardedReady = ValueNotifier(false);

  /// The rewarded ad on screen now; a second tap joins it.
  Future<bool>? _showingRewarded;
  InterstitialAd? _interstitial;
  Future<RewardedAd?>? _loadingRewarded;
  Future<InterstitialAd?>? _loadingInterstitial;

  @override
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    try {
      // Apple's window first: nothing is asked of the ad network before it.
      await askTrackingPermission();
      await _updateConsent();
      if (await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        _ready = true;
        unawaited(_preloadRewarded());
        unawaited(_preloadInterstitial());
      }
    } catch (error) {
      debugPrint('Ads unavailable: $error');
    }
  }

  /// Refreshes what the player agreed to, and shows the form if it is
  /// needed (for example, the first time in the EEA).
  Future<void> _updateConsent() {
    final done = Completer<void>();
    final params = ConsentRequestParameters(
      consentDebugSettings: debugEea
          ? ConsentDebugSettings(
              debugGeography: DebugGeography.debugGeographyEea,
              testIdentifiers: testDeviceIds,
            )
          : null,
    );
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) debugPrint('Consent form: ${error.message}');
        });
        done.complete();
      },
      (error) {
        debugPrint('Consent info: ${error.message}');
        done.complete();
      },
    );
    return done.future;
  }

  @override
  ValueListenable<bool> get rewardedReady => _rewardedReady;

  @override
  Future<bool> showRewarded() => _showingRewarded ??= _showRewarded()
      .whenComplete(() => _showingRewarded = null);

  Future<bool> _showRewarded() async {
    await start();
    if (!_ready) return false;
    _dropStaleRewarded();
    final ad =
        _rewarded ??
        await _preloadRewarded().timeout(_loadWait, onTimeout: () => null);
    _rewarded = null;
    _rewardedReady.value = false;
    if (ad == null) return false;
    final closed = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!closed.isCompleted) closed.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!closed.isCompleted) closed.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    final result = await closed.future;
    unawaited(_preloadRewarded());
    return result;
  }

  @override
  Future<bool> showInterstitial() async {
    if (!_ready) return false;
    final ad = _interstitial;
    _interstitial = null;
    if (ad == null) {
      unawaited(_preloadInterstitial());
      return false;
    }
    final closed = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!closed.isCompleted) closed.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!closed.isCompleted) closed.complete(false);
      },
    );
    await ad.show();
    final result = await closed.future;
    unawaited(_preloadInterstitial());
    return result;
  }

  /// Throws away a loaded rewarded ad that is too old to show.
  void _dropStaleRewarded() {
    final loadedAt = _rewardedLoadedAt;
    if (_rewarded == null || loadedAt == null) return;
    if (DateTime.now().difference(loadedAt) < _adLife) return;
    _rewarded!.dispose();
    _rewarded = null;
    _rewardedReady.value = false;
  }

  Future<RewardedAd?> _preloadRewarded() {
    if (_rewarded != null) return Future.value(_rewarded);
    _rewardedRetry?.cancel();
    return _loadingRewarded ??= () {
      final loaded = Completer<RewardedAd?>();
      RewardedAd.load(
        adUnitId: AdUnits.rewarded,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: loaded.complete,
          onAdFailedToLoad: (error) {
            debugPrint('Rewarded ad: ${error.message}');
            loaded.complete(null);
          },
        ),
      );
      return loaded.future.then((ad) {
        _loadingRewarded = null;
        _rewarded = ad;
        _rewardedReady.value = ad != null;
        if (ad != null) {
          _rewardedLoadedAt = DateTime.now();
          _rewardedFailures = 0;
          // Fresh again before it would expire.
          _rewardedRetry = Timer(_adLife, () {
            _dropStaleRewarded();
            unawaited(_preloadRewarded());
          });
        } else {
          // No ad now (offline, none to fill): try again later, so the
          // offer comes back by itself.
          final wait =
              _retryWaits[math.min(_rewardedFailures, _retryWaits.length - 1)];
          _rewardedFailures++;
          _rewardedRetry = Timer(wait, () => unawaited(_preloadRewarded()));
        }
        return ad;
      });
    }();
  }

  Future<InterstitialAd?> _preloadInterstitial() {
    if (_interstitial != null) return Future.value(_interstitial);
    return _loadingInterstitial ??= () {
      final loaded = Completer<InterstitialAd?>();
      InterstitialAd.load(
        adUnitId: AdUnits.interstitial,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: loaded.complete,
          onAdFailedToLoad: (error) {
            debugPrint('Interstitial ad: ${error.message}');
            loaded.complete(null);
          },
        ),
      );
      return loaded.future.then((ad) {
        _loadingInterstitial = null;
        return _interstitial = ad;
      });
    }();
  }

  @override
  Future<bool> privacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    await ConsentForm.showPrivacyOptionsForm((error) {
      if (error != null) debugPrint('Privacy options: ${error.message}');
      if (!done.isCompleted) done.complete();
    });
    await done.future;
    // The player may have allowed ads only now.
    if (!_ready && await ConsentInformation.instance.canRequestAds()) {
      _starting = null;
      await start();
    }
  }
}
