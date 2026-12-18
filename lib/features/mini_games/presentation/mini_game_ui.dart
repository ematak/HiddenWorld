import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/game_ui.dart';
import '../../economy/domain/gifts.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../monetization/presentation/rewarded_ad_button.dart';
import '../../progress/application/progress_providers.dart';
import '../application/mini_games_providers.dart';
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

/// Whether the [play]th play (from 1) of [game] today may start. The
/// first is free; the 2nd and 3rd are opened with an ad, asked for here
/// unless it was already watched for this play. Completes with false when
/// the player turned it down or no ad could be shown.
Future<bool> unlockPlay(
  BuildContext context,
  WidgetRef ref,
  MiniGame game,
  int play,
) async {
  if (!game.needsAdFor(play)) return true;
  final reference = game.gift(ref.read(clockProvider)(), play).referenceId;
  if (ref.read(unlockedPlaysProvider).contains(reference)) return true;
  final opened = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xA6000000),
    builder: (_) => _UnlockPlay(game: game, play: play, reference: reference),
  );
  return opened ?? false;
}

/// Asks for an ad before the [play]th play of today's round.
class _UnlockPlay extends ConsumerWidget {
  const _UnlockPlay({
    required this.game,
    required this.play,
    required this.reference,
  });

  final MiniGame game;
  final int play;
  final String reference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = game.paidPlaysPerDay;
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
                  '$play. Bölüm',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: GameArt.ink,
                  ),
                ),
                const SizedBox(height: 10),
                RoundProgress(played: play - 1, total: total),
                const SizedBox(height: 10),
                Text(
                  '${game.title}: bugünkü $play. bölümü açmak için kısa bir '
                  'reklam izle. Bitirince ödülünü al!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, color: GameArt.ink),
                ),
                const SizedBox(height: 18),
                RewardedAdButton(
                  label: 'Reklam İzle ve Oyna',
                  color: ArtButtonColor.green,
                  height: 52,
                  minWidth: 240,
                  adBadge: true,
                  onWatch: () async {
                    final watched = await ref
                        .read(adServiceProvider)
                        .showRewarded();
                    if (!context.mounted) return;
                    if (!watched) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(content: Text(adUnavailableMessage)),
                        );
                      return;
                    }
                    ref.read(unlockedPlaysProvider.notifier).add(reference);
                    Navigator.of(context).pop(true);
                  },
                ),
                const SizedBox(height: 12),
                ArtButton(
                  label: 'Vazgeç',
                  color: ArtButtonColor.blue,
                  height: 46,
                  minWidth: 160,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The end of a game: its stars, what it paid, the offer to double the
/// gold for an ad, how far today's round of [game] has come, and the ways
/// on.
Future<void> showMiniGameResult(
  BuildContext context, {
  required MiniGame game,
  required String title,
  required int stars,
  required String text,
  required ({Gift gift, int play})? paid,
  required VoidCallback onAgain,
  String? unpaidText,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0xA6000000),
  builder: (_) => _Result(
    game: game,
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
    required this.game,
    required this.title,
    required this.stars,
    required this.text,
    required this.paid,
    required this.onAgain,
    required this.unpaidText,
  });

  final MiniGame game;
  final String title;
  final String? unpaidText;
  final int stars;
  final String text;
  final ({Gift gift, int play})? paid;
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
    final paid = widget.paid?.gift;
    final total = widget.game.paidPlaysPerDay;
    // The play just paid, or else today's count, once it has loaded.
    final played =
        widget.paid?.play ??
        ref.watch(miniGamesStatusProvider).value?.playedOf(widget.game);
    final roundDone = played != null && played >= total;
    final more = played != null && !roundDone;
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
                if (played != null) ...[
                  RoundProgress(played: played, total: total),
                  const SizedBox(height: 6),
                  Text(
                    roundText(
                      played: played,
                      total: total,
                      justPaid: paid != null,
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: GameArt.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (paid == null) ...[
                  if (widget.unpaidText case final unpaid? when !roundDone)
                    Text(
                      unpaid,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, color: GameArt.ink),
                    ),
                ] else ...[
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
                      label: more ? 'Sıradaki Bölüm' : 'Tekrar Oyna',
                      icon: more ? GameArt.back : GameArt.replay,
                      flipIcon: more,
                      height: 50,
                      minWidth: 160,
                      onPressed: () async {
                        // The next paid play of the round is opened with
                        // an ad first.
                        if (more &&
                            !await unlockPlay(
                              context,
                              ref,
                              widget.game,
                              played + 1,
                            )) {
                          return;
                        }
                        if (!context.mounted) return;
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

/// What today's round of a game has come to, after [played] of its [total]
/// paid plays; [justPaid] when the last of them was this play.
String roundText({
  required int played,
  required int total,
  required bool justPaid,
}) {
  if (played < total) {
    return played == 0
        ? 'Bugünkü görev: 0/$total. Bitirince ilk bölüm tamam!'
        : '$played/$total tamamlandı. Sıradaki bölüm seni bekliyor!';
  }
  final now = total == 1 ? 'Bugünkü görev tamam!' : '$total/$total tamamlandı!';
  return justPaid
      ? '$now Yarın yine bekleriz.'
      : '$now Şimdi ödülsüz oynuyorsun, yarın yine bekleriz.';
}

/// Today's paid plays of a game as a row of marks, the played ones ticked.
class RoundProgress extends StatelessWidget {
  const RoundProgress({super.key, required this.played, required this.total});

  final int played;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$total bölümden $played tanesi tamam',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          for (var i = 0; i < total; i++)
            i < played
                ? const GameIcon(GameArt.check, size: 30)
                : Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: GameArt.ink, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: GameArt.ink,
                      ),
                    ),
                  ),
        ],
      ),
    );
  }
}
