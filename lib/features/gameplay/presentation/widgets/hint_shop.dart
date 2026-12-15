import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../economy/domain/prices.dart';
import '../../../monetization/presentation/rewarded_ad_button.dart';

/// How the player chose to get a hint when they had none.
enum HintChoice {
  /// One hint for gold, used at once.
  single,

  /// A pack of hints for gold, one used at once.
  pack,

  /// One hint for watching an ad.
  ad,

  /// Too little gold: to the store for more.
  store,
}

/// Out of hints: offers one hint or a pack for gold, or one for an ad; with
/// too little gold, the store. Completes with the choice, or null if the
/// window was closed.
Future<HintChoice?> showHintShop(BuildContext context, {required int gold}) =>
    showDialog<HintChoice>(
      context: context,
      barrierColor: const Color(0xA6000000),
      builder: (context) => _HintShop(gold: gold),
    );

class _HintShop extends StatefulWidget {
  const _HintShop({required this.gold});

  final int gold;

  @override
  State<_HintShop> createState() => _HintShopState();
}

class _HintShopState extends State<_HintShop> {
  /// A price the gold does not cover was tapped: the way to more is shown.
  late bool _short = widget.gold < Prices.hint;

  void _choose(HintChoice choice, {int price = 0}) {
    if (widget.gold < price) {
      setState(() => _short = true);
      return;
    }
    Navigator.of(context).pop(choice);
  }

  @override
  Widget build(BuildContext context) {
    final gold = widget.gold;
    return Material(
      type: MaterialType.transparency,
      child: FitOnScreen(
        maxWidth: 440,
        minWidth: 320,
        child: ArtPanel(
          padding: const EdgeInsets.fromLTRB(30, 26, 30, 16),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'İpucun kalmadı',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: GameArt.ink,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 12,
                  children: [
                    Flexible(
                      child: _Card(
                        count: 1,
                        label: 'Altınla al',
                        enabled: gold >= Prices.hint,
                        onTap: () =>
                            _choose(HintChoice.single, price: Prices.hint),
                        foot: const _Price(Prices.hint),
                      ),
                    ),
                    Flexible(
                      child: _Card(
                        count: Prices.hintPackSize,
                        label: 'Paket al',
                        enabled: gold >= Prices.hintPack,
                        onTap: () =>
                            _choose(HintChoice.pack, price: Prices.hintPack),
                        foot: const _Price(Prices.hintPack),
                      ),
                    ),
                    Flexible(
                      child: _Card(
                        count: 1,
                        label: 'Reklam izle',
                        ad: true,
                        enabled: true,
                        onTap: () => _choose(HintChoice.ad),
                        foot: const PlayBadge(size: 24),
                      ),
                    ),
                  ],
                ),
                if (_short) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Altının yetmiyor, sende $gold var. Mağazadan altın '
                    'alabilir ya da reklam izleyip ipucunu ücretsiz '
                    'alabilirsin.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9A3A20),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ArtButton(
                    label: 'Mağazaya Git',
                    icon: GameArt.coin,
                    color: ArtButtonColor.orange,
                    height: 44,
                    minWidth: 180,
                    onPressed: () =>
                        Navigator.of(context).pop(HintChoice.store),
                  ),
                ],
                const SizedBox(height: 4),
                const SizedBox(height: 14),
                ArtButton(
                  label: 'Vazgeç',
                  color: ArtButtonColor.blue,
                  height: 44,
                  minWidth: 150,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A price in gold, on a card's foot.
class _Price extends StatelessWidget {
  const _Price(this.gold);

  final int gold;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text('$gold', style: gameLettering(17, color: GameArt.gold)),
        const GameIcon(GameArt.coin, size: 20),
      ],
    ),
  );
}

/// One offer: the hints it gives on a light face, how to pay on its foot.
class _Card extends StatelessWidget {
  const _Card({
    required this.count,
    required this.label,
    required this.enabled,
    required this.onTap,
    required this.foot,
    this.ad = false,
  });

  final int count;

  /// Read out by screen readers.
  final String label;

  /// The ad's card, green; the gold's cards, wooden.
  final bool ad;

  /// Affordable: a card the gold does not cover is shown faded, and a tap
  /// on it tells how to get more.
  final bool enabled;
  final VoidCallback onTap;
  final Widget foot;

  @override
  Widget build(BuildContext context) {
    final edge = ad ? const Color(0xFF2E7D32) : const Color(0xFF8A5A14);
    final card = Container(
      constraints: const BoxConstraints(maxWidth: 86),
      decoration: BoxDecoration(
        color: ad ? const Color(0xFFEFF8E6) : const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: edge, width: 2.5),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), offset: Offset(0, 3)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
            child: SizedBox(
              height: 50,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  const GameIcon(GameArt.hint, size: 34),
                  Positioned(
                    right: 0,
                    bottom: -2,
                    child: Text(
                      '×$count',
                      style: embossedLettering(
                        17,
                        edge: ad ? const Color(0xFF14501C) : woodEdge,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 32,
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            color: ad ? const Color(0xFF43A047) : const Color(0xFF5A3A22),
            child: foot,
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      label: '$label: $count ipucu',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(opacity: enabled ? 1 : 0.55, child: card),
      ),
    );
  }
}
