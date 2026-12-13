/// What the store sells. The ids must match the products set up in Google
/// Play Console and App Store Connect.
enum StoreProduct {
  removeAds('remove_ads', gold: 0, consumable: false),
  goldSmall('gold_500', gold: 500),
  goldMedium('gold_1500', gold: 1500),
  goldLarge('gold_4000', gold: 4000);

  const StoreProduct(this.id, {required this.gold, this.consumable = true});

  /// The store's product id.
  final String id;

  /// Gold the purchase adds; 0 for a product that unlocks something.
  final int gold;

  /// Bought again and again (gold), or once for good (no ads).
  final bool consumable;

  static StoreProduct? byId(String id) {
    for (final product in values) {
      if (product.id == id) return product;
    }
    return null;
  }
}

/// A product as the store offers it to this player, with its local price.
class StoreOffer {
  const StoreOffer({required this.product, required this.price});

  final StoreProduct product;

  /// Formatted by the store, in the player's currency ("₺49,99").
  final String price;
}

/// A purchase the store reports as paid, bought now or restored.
class CompletedPurchase {
  const CompletedPurchase({
    required this.product,
    required this.purchaseId,
    this.restored = false,
  });

  final StoreProduct product;

  /// The store's id for this purchase; the gold for it is paid only once.
  final String purchaseId;

  /// Found again by "restore purchases" rather than bought now.
  final bool restored;
}
