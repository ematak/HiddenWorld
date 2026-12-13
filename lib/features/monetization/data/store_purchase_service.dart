import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../domain/purchase_service.dart';
import '../domain/store_products.dart';

/// Google Play and App Store purchases through `in_app_purchase`.
class StorePurchaseService implements PurchaseService {
  StorePurchaseService({InAppPurchase? store})
    : _store = store ?? InAppPurchase.instance;

  final InAppPurchase _store;

  /// The store's own records of paid purchases not yet completed, by id.
  final Map<String, PurchaseDetails> _pending = {};
  final Map<StoreProduct, ProductDetails> _details = {};

  @override
  late final Stream<CompletedPurchase> purchases = _store.purchaseStream
      .expand(_paid)
      .handleError((Object error) => debugPrint('Store: $error'))
      .asBroadcastStream();

  Iterable<CompletedPurchase> _paid(List<PurchaseDetails> updates) sync* {
    for (final update in updates) {
      final product = StoreProduct.byId(update.productID);
      final paid =
          update.status == PurchaseStatus.purchased ||
          update.status == PurchaseStatus.restored;
      if (product == null || !paid) {
        // Failed or cancelled: nothing to deliver, but the store still
        // waits for it to be closed.
        if (update.pendingCompletePurchase) {
          unawaited(_store.completePurchase(update));
        }
        continue;
      }
      final id =
          update.purchaseID ?? '${update.productID}@${update.transactionDate}';
      _pending[id] = update;
      yield CompletedPurchase(
        product: product,
        purchaseId: id,
        restored: update.status == PurchaseStatus.restored,
      );
    }
  }

  @override
  Future<List<StoreOffer>> offers() async {
    try {
      if (!await _store.isAvailable()) return const [];
      final response = await _store.queryProductDetails({
        for (final product in StoreProduct.values) product.id,
      });
      final offers = <StoreOffer>[];
      for (final product in StoreProduct.values) {
        for (final details in response.productDetails) {
          if (details.id == product.id) {
            _details[product] = details;
            offers.add(StoreOffer(product: product, price: details.price));
            break;
          }
        }
      }
      return offers;
    } catch (error) {
      debugPrint('Store offers: $error');
      return const [];
    }
  }

  @override
  Future<bool> buy(StoreProduct product) async {
    final details = _details[product];
    if (details == null) return false;
    final param = PurchaseParam(productDetails: details);
    try {
      return product.consumable
          ? await _store.buyConsumable(purchaseParam: param)
          : await _store.buyNonConsumable(purchaseParam: param);
    } catch (error) {
      debugPrint('Store buy: $error');
      return false;
    }
  }

  @override
  Future<void> restore() async {
    try {
      await _store.restorePurchases();
    } catch (error) {
      debugPrint('Store restore: $error');
    }
  }

  @override
  Future<void> complete(CompletedPurchase purchase) async {
    final details = _pending.remove(purchase.purchaseId);
    if (details != null && details.pendingCompletePurchase) {
      await _store.completePurchase(details);
    }
  }
}
