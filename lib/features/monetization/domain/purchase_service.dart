import 'store_products.dart';

/// Talks to the app store. The game talks only to this, so tests and
/// builds without a store use [UnavailablePurchaseService].
abstract interface class PurchaseService {
  /// Purchases the store reports as paid: bought now, restored, or paid
  /// while the game was closed. Each must be handed to [complete] once its
  /// gold or unlock is saved.
  Stream<CompletedPurchase> get purchases;

  /// The products on sale with their prices; empty when the store cannot
  /// be reached or has none of them.
  Future<List<StoreOffer>> offers();

  /// Starts buying [product]; the result arrives on [purchases]. False if
  /// the store would not start it.
  Future<bool> buy(StoreProduct product);

  /// Asks the store to send earlier one-time purchases again.
  Future<void> restore();

  /// Tells the store the purchase is delivered (and uses up gold packs, so
  /// they can be bought again).
  Future<void> complete(CompletedPurchase purchase);
}

/// No store: in tests, and before the products exist in the stores.
class UnavailablePurchaseService implements PurchaseService {
  const UnavailablePurchaseService();

  @override
  Stream<CompletedPurchase> get purchases => const Stream.empty();

  @override
  Future<List<StoreOffer>> offers() async => const [];

  @override
  Future<bool> buy(StoreProduct product) async => false;

  @override
  Future<void> restore() async {}

  @override
  Future<void> complete(CompletedPurchase purchase) async {}
}
