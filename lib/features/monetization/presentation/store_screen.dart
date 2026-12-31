import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../../economy/domain/gifts.dart';
import '../../progress/application/progress_providers.dart';
import '../application/monetization_providers.dart';
import '../domain/store_products.dart';
import 'rewarded_ad_button.dart';

/// What the store offers now; reloaded each time the store opens.
final storeOffersProvider = FutureProvider.autoDispose<List<StoreOffer>>(
  (ref) => ref.watch(purchaseServiceProvider).offers(),
);

/// Gold packs and "remove ads", with prices from the app store.
class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key, this.showBack = false});

  /// Opened over a level: a back button leads back to it. As a tab, the
  /// bottom bar leads away instead.
  final bool showBack;

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  StreamSubscription<CompletedPurchase>? _delivered;

  @override
  void initState() {
    super.initState();
    _delivered = ref.read(purchaseFulfillmentProvider).delivered.listen(_thank);
  }

  @override
  void dispose() {
    unawaited(_delivered?.cancel());
    super.dispose();
  }

  void _thank(CompletedPurchase purchase) {
    if (!mounted) return;
    final product = purchase.product;
    final text = product == StoreProduct.removeAds
        ? 'Bölüm arası reklamlar kaldırıldı. Teşekkürler!'
        : '+${product.gold} altın eklendi. Teşekkürler!';
    _say(text);
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _buy(StoreProduct product) async {
    final started = await ref.read(purchaseServiceProvider).buy(product);
    if (!started && mounted) _say('Satın alma başlatılamadı.');
  }

  Future<void> _watchAd() async {
    final gold = await watchAdForGold(ref);
    if (!mounted) return;
    _say(gold == null ? adUnavailableMessage : '+$gold altın kazandın!');
  }

  Future<void> _restore() async {
    await ref.read(purchaseServiceProvider).restore();
    if (mounted) _say('Önceki satın alımlar kontrol edildi.');
  }

  @override
  Widget build(BuildContext context) {
    final offers = ref.watch(storeOffersProvider);
    final adsRemoved = ref.watch(adsRemovedProvider);
    // Google Play sells nothing until its merchant account and products are
    // set up: there only what can be bought is shown, not a broken shop.
    final sells =
        Theme.of(context).platform != TargetPlatform.android ||
        (offers.value?.isNotEmpty ?? false);

    return Scaffold(
      body: MenuBackground(
        dim: 0.35,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
                child: Row(
                  children: [
                    if (widget.showBack) const ArtBackButton(),
                    const Spacer(),
                    ArtCounter(
                      icon: GameArt.coin,
                      child: Text(
                        '${ref.watch(goldBalanceProvider).value ?? 0}',
                      ),
                    ),
                  ],
                ),
              ),
              const ArtRibbon('Mağaza'),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        children: [
                          _AdGoldPanel(
                            watched:
                                ref.watch(adGoldWatchedTodayProvider).value ??
                                Gift.adGoldPerDay,
                            onWatch: _watchAd,
                          ),
                          if (sells) const SizedBox(height: 12),
                          if (sells)
                            ArtPanel(
                              padding: const EdgeInsets.fromLTRB(
                                30,
                                36,
                                30,
                                36,
                              ),
                              child: offers.when(
                                loading: () => const Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                                error: (_, _) => const _Unavailable(),
                                data: (offers) => offers.isEmpty
                                    ? const _Unavailable()
                                    : Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (final offer in offers)
                                            _OfferRow(
                                              offer: offer,
                                              owned:
                                                  offer.product ==
                                                      StoreProduct.removeAds &&
                                                  adsRemoved,
                                              onBuy: () => _buy(offer.product),
                                            ),
                                        ],
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (sells)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: ArtButton(
                    label: 'Satın alımları geri yükle',
                    color: ArtButtonColor.blue,
                    height: 50,
                    minWidth: 260,
                    onPressed: _restore,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferRow extends StatelessWidget {
  const _OfferRow({
    required this.offer,
    required this.owned,
    required this.onBuy,
  });

  final StoreOffer offer;
  final bool owned;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final product = offer.product;
    final removeAds = product == StoreProduct.removeAds;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          GameIcon(removeAds ? GameArt.check : GameArt.coin, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  removeAds ? 'Reklamları kaldır' : '${product.gold} altın',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (removeAds)
                  const Text(
                    'Bölüm arası reklamlar çıkmaz. Ödüllü reklamlar '
                    'isteğe bağlı kalır.',
                    style: TextStyle(fontSize: 13),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ArtButton(
            label: owned ? 'Alındı' : offer.price,
            color: removeAds ? ArtButtonColor.orange : ArtButtonColor.green,
            height: 46,
            minWidth: 110,
            onPressed: owned ? null : onBuy,
          ),
        ],
      ),
    );
  }
}

/// Free gold for a rewarded ad, a few times a day.
class _AdGoldPanel extends StatelessWidget {
  const _AdGoldPanel({required this.watched, required this.onWatch});

  final int watched;
  final Future<void> Function() onWatch;

  @override
  Widget build(BuildContext context) {
    final left = Gift.adGoldPerDay - watched;
    final gold = Gift.adGold(DateTime(0), 1).gold;
    return ArtPanel(
      padding: const EdgeInsets.fromLTRB(30, 30, 30, 30),
      child: Row(
        children: [
          const GameIcon(GameArt.gift, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ücretsiz $gold altın',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  left > 0
                      ? 'Kısa bir reklam izle. Bugün kalan: '
                            '$left/${Gift.adGoldPerDay}'
                      : 'Bugünlük bitti, yarın yine gel!',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (left > 0)
            RewardedAdButton(
              label: 'İzle',
              waitingLabel: 'Hazırlanıyor…',
              height: 46,
              minWidth: 90,
              onWatch: onWatch,
            ),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Satın alma şu an kullanılamıyor',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'İnternet bağlantını kontrol edip daha sonra tekrar dene.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
