import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../progress/application/progress_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/ad_service.dart';
import '../domain/interstitial_policy.dart';
import '../domain/purchase_service.dart';
import '../domain/store_products.dart';

/// Ads; none unless the app overrides this at start (see main.dart).
final adServiceProvider = Provider<AdService>((_) => const NoAdService());

/// The app store; none unless the app overrides this at start.
final purchaseServiceProvider = Provider<PurchaseService>(
  (_) => const UnavailablePurchaseService(),
);

/// When full-screen ads may follow a level, for the whole run of the app.
final interstitialPolicyProvider = Provider<InterstitialPolicy>(
  (_) => InterstitialPolicy(),
);

/// Whether "remove ads" was bought.
final adsRemovedProvider = Provider<bool>(
  (ref) => ref.watch(settingsProvider).adsRemoved,
);

/// Delivers what the store reports as paid: gold, or no more ads. Kept
/// alive by the app from the start, so a purchase paid while the game was
/// closed is delivered too.
final purchaseFulfillmentProvider = Provider<PurchaseFulfillment>((ref) {
  final fulfillment = PurchaseFulfillment(ref);
  ref.onDispose(fulfillment.dispose);
  return fulfillment;
});

class PurchaseFulfillment {
  PurchaseFulfillment(this._ref) {
    _subscription = _ref
        .read(purchaseServiceProvider)
        .purchases
        .listen((purchase) => unawaited(_deliver(purchase)));
  }

  final Ref _ref;
  late final StreamSubscription<CompletedPurchase> _subscription;
  final _delivered = StreamController<CompletedPurchase>.broadcast();

  /// Purchases whose gold or unlock has just been saved, for a message.
  Stream<CompletedPurchase> get delivered => _delivered.stream;

  Future<void> _deliver(CompletedPurchase purchase) async {
    try {
      final product = purchase.product;
      if (product.gold > 0) {
        // The purchase id makes the gift unique: a purchase the store
        // reports twice is paid once.
        await _ref
            .read(progressRepositoryProvider)
            .claimGift(
              Gift(
                reason: LedgerReason.purchase,
                referenceId: purchase.purchaseId,
                gold: product.gold,
              ),
              at: _ref.read(clockProvider)(),
            );
      }
      if (product == StoreProduct.removeAds) {
        await _ref
            .read(settingsRepositoryProvider)
            .setFlag(SettingKeys.adsRemoved, enabled: true);
      }
      await _ref.read(purchaseServiceProvider).complete(purchase);
      _delivered.add(purchase);
    } catch (error) {
      // Not completed: the store sends it again next time.
      debugPrint('Purchase not delivered: $error');
    }
  }

  void dispose() {
    unawaited(_subscription.cancel());
    unawaited(_delivered.close());
  }
}

/// Rewarded ads for gold already watched in the store today.
final adGoldWatchedTodayProvider = FutureProvider.autoDispose<int>((ref) async {
  final now = ref.read(clockProvider)();
  final progress = ref.watch(progressRepositoryProvider);
  var watched = 0;
  for (var watch = 1; watch <= Gift.adGoldPerDay; watch++) {
    if (!await progress.watchGiftClaimed(Gift.adGold(now, watch)).first) {
      break;
    }
    watched = watch;
  }
  return watched;
});

/// Shows a rewarded ad and pays its gold; the gold paid, or null if no ad
/// was watched to the end or today's ads are used up.
Future<int?> watchAdForGold(WidgetRef ref) async {
  final watched = await ref.read(adGoldWatchedTodayProvider.future);
  if (watched >= Gift.adGoldPerDay) return null;
  if (!await ref.read(adServiceProvider).showRewarded()) return null;
  final now = ref.read(clockProvider)();
  final gift = Gift.adGold(now, watched + 1);
  await ref.read(progressRepositoryProvider).claimGift(gift, at: now);
  ref.invalidate(adGoldWatchedTodayProvider);
  return gift.gold;
}
