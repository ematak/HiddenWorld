import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/game_ui.dart';
import '../../economy/domain/gifts.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../monetization/presentation/rewarded_ad_button.dart';
import '../../progress/application/progress_providers.dart';
import '../domain/mini_games.dart';

/// The page of a game of the games corner: the menu picture blurred and
/// darkened, the way back and the gold on top, then the title.
class MiniGamePage extends ConsumerWidget {
  const MiniGamePage({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // A tiny copy stretched out: a blur that costs nothing to draw.
          Image.asset(
            GameArt.background,
            fit: BoxFit.cover,
            cacheWidth: 36,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          const ColoredBox(color: Color(0xB8140C06)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      const ArtBackButton(),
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
                const SizedBox(height: 4),
                FittedBox(child: Text(title, style: gameLettering(32))),
                if (subtitle case final subtitle?) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFFFF1D0),
                      ),
                    ),
                  ),
                ],
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The end of a game: its stars, what it paid, the offer to double the
/// gold for an ad, and the ways on.
Future<void> showMiniGameResult(
  BuildContext context, {
  required String title,
  required int stars,
  required String text,
  required Gift? paid,
  required VoidCallback onAgain,
  String unpaidText = 'Bugünkü ödüllü oyunların bitti. Yarın yine gel!',
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0xA6000000),
  builder: (_) => _Result(
    title: title,
    stars: stars,
    text: text,
    paid: paid,
    onAgain: onAgain,
    unpaidText: unpaidText,
  ),
);

class _Result extends ConsumerStatefulWidget {
  const _Result({
    required this.title,
    required this.stars,
    required this.text,
    required this.paid,
    required this.onAgain,
    required this.unpaidText,
  });

  final String title;
  final String unpaidText;
  final int stars;
  final String text;
  final Gift? paid;
  final VoidCallback onAgain;

  @override
  ConsumerState<_Result> createState() => _ResultState();
}

class _ResultState extends ConsumerState<_Result> {
  bool _doubled = false;

  Future<void> _double(Gift paid) async {
    final watched = await ref.read(adServiceProvider).showRewarded();
    if (!mounted) return;
    if (!watched) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(adUnavailableMessage)));
      return;
    }
    await ref
        .read(progressRepositoryProvider)
        .claimGift(doubleGift(paid), at: ref.read(clockProvider)());
    if (mounted) setState(() => _doubled = true);
  }

  @override
  Widget build(BuildContext context) {
    final paid = widget.paid;
    return Material(
      type: MaterialType.transparency,
      child: FitOnScreen(
        maxWidth: 420,
        child: ArtPanel(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 26),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: GameArt.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Semantics(
                  label: '${widget.stars} yıldız',
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      for (var i = 0; i < 3; i++)
                        GameIcon(
                          i < widget.stars ? GameArt.star : GameArt.starEmpty,
                          size: i == 1 ? 58 : 46,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, color: GameArt.ink),
                ),
                const SizedBox(height: 8),
                if (paid == null)
                  Text(
                    widget.unpaidText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: GameArt.ink),
                  )
                else ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      const GameIcon(GameArt.coin, size: 30),
                      Text(
                        '+${_doubled ? paid.gold * 2 : paid.gold}',
                        style: embossedLettering(28, edge: woodEdge),
                      ),
                    ],
                  ),
                  if (!_doubled && paid.gold > 0) ...[
                    const SizedBox(height: 10),
                    RewardedAdButton(
                      label: 'Reklam İzle: +${paid.gold} Altın',
                      icon: GameArt.coin,
                      height: 48,
                      minWidth: 220,
                      onWatch: () => _double(paid),
                    ),
                  ],
                ],
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    ArtButton(
                      label: 'Oyunlar',
                      icon: GameArt.home,
                      color: ArtButtonColor.blue,
                      height: 50,
                      minWidth: 140,
                      onPressed: () {
                        // The game's page goes too, back to the corner.
                        final navigator = Navigator.of(context)..pop();
                        unawaited(navigator.maybePop());
                      },
                    ),
                    ArtButton(
                      label: 'Tekrar Oyna',
                      icon: GameArt.replay,
                      height: 50,
                      minWidth: 160,
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onAgain();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
