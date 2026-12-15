import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:hidden_world/features/monetization/domain/ad_service.dart';
import 'package:hidden_world/features/monetization/domain/purchase_service.dart';
import 'package:hidden_world/features/monetization/domain/store_products.dart';

/// Ads that "show" at once; [rewards] says whether the player watches to
/// the end.
class FakeAdService implements AdService {
  FakeAdService({this.rewards = true, this.privacyRequired = false});

  bool rewards;
  bool privacyRequired;
  int rewardedShown = 0;

  @override
  final ValueNotifier<bool> rewardedReady = ValueNotifier(true);
  int interstitialsShown = 0;
  int privacyFormsShown = 0;

  @override
  Future<void> start() async {}

  @override
  Future<bool> showRewarded() async {
    rewardedShown++;
    return rewards;
  }

  @override
  Future<bool> showInterstitial() async {
    interstitialsShown++;
    return true;
  }

  @override
  Future<bool> privacyOptionsRequired() async => privacyRequired;

  @override
  Future<void> showPrivacyOptions() async => privacyFormsShown++;
}

/// A store whose purchases the test sends through [pay].
class FakePurchaseService implements PurchaseService {
  FakePurchaseService({this.available = StoreProduct.values});

  final List<StoreProduct> available;
  final _purchases = StreamController<CompletedPurchase>.broadcast();
  final List<StoreProduct> bought = [];
  final List<String> completed = [];
  int restores = 0;

  void pay(CompletedPurchase purchase) => _purchases.add(purchase);

  @override
  Stream<CompletedPurchase> get purchases => _purchases.stream;

  @override
  Future<List<StoreOffer>> offers() async => [
    for (final product in available)
      StoreOffer(product: product, price: '₺${product.index + 1}9,99'),
  ];

  @override
  Future<bool> buy(StoreProduct product) async {
    bought.add(product);
    return true;
  }

  @override
  Future<void> restore() async => restores++;

  @override
  Future<void> complete(CompletedPurchase purchase) async =>
      completed.add(purchase.purchaseId);
}
