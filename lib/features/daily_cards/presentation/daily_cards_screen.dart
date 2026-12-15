import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/game_ui.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../monetization/presentation/rewarded_ad_button.dart';
import '../../progress/application/progress_providers.dart';
import '../domain/daily_cards.dart';

/// Opens today's cards over the whole screen.
Future<void> showDailyCards(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, _, _) => const DailyCardsScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );

enum _Phase { loading, pick, shuffling, browse }

/// The daily cards: face down, the player picks one free card; then, for an
/// ad, the cards are shuffled and two more are picked.
class DailyCardsScreen extends ConsumerStatefulWidget {
  const DailyCardsScreen({super.key});

  @override
  ConsumerState<DailyCardsScreen> createState() => _DailyCardsScreenState();
}

class _DailyCardsScreenState extends ConsumerState<DailyCardsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  final _random = math.Random();

  _Phase _phase = _Phase.loading;

  /// Which reward lies in each place, place by place.
  final List<int> _order = List.generate(DailyCards.rewards.length, (i) => i);

  /// The rewards shown face up.
  final Set<int> _open = {};

  /// The rewards picked since the last shuffle.
  final Set<int> _picked = {};

  /// All cards drawn together in the middle, while shuffled.
  bool _gathered = false;

  /// The shuffle picks are for: 0 for the free pick of the day.
  int _round = 0;
  int _picksLeft = 0;
  int _roundsDone = 0;
  bool _busy = false;

  int _wonGold = 0;
  int _wonHints = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Still for players who turned animations down.
    if (MediaQuery.disableAnimationsOf(context)) {
      _bob
        ..stop()
        ..value = 0;
    } else if (!_bob.isAnimating) {
      _bob.repeat();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final status = await DailyCardsStatus.load(
      ref.read(progressRepositoryProvider),
      ref.read(clockProvider)(),
    );
    if (!mounted) return;
    setState(() {
      _roundsDone = status.roundsDone;
      if (!status.freePicked) {
        _startPicks(round: 0, picks: 1);
      } else if (status.picksTaken > 0 && status.roundsLeft > 0) {
        // A shuffle left half picked: its last picks are still owed.
        _startPicks(
          round: status.roundsDone + 1,
          picks: DailyCards.picksPerRound - status.picksTaken,
        );
      } else {
        _phase = _Phase.browse;
        _open.addAll(_order);
      }
    });
  }

  void _startPicks({required int round, required int picks}) {
    _order.shuffle(_random);
    _open.clear();
    _picked.clear();
    _round = round;
    _picksLeft = picks;
    _phase = _Phase.pick;
  }

  Future<void> _pick(int reward) async {
    if (_phase != _Phase.pick || _busy || _open.contains(reward)) return;
    final card = DailyCards.rewards[reward];
    final pick = DailyCards.picksPerRound - _picksLeft + 1;
    setState(() {
      _busy = true;
      _open.add(reward);
      _picked.add(reward);
      _picksLeft--;
    });
    final now = ref.read(clockProvider)();
    final paid = await ref
        .read(progressRepositoryProvider)
        .claimGift(DailyCards.gift(now, _round, pick, card), at: now);
    if (!mounted) return;
    if (paid) {
      _wonGold += card.gold;
      _wonHints += card.hints;
    }
    if (_picksLeft > 0) {
      setState(() => _busy = false);
      return;
    }
    // All picked: the rest turn over too, to show what was there.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      if (_round > 0) _roundsDone++;
      _open.addAll(_order);
      _phase = _Phase.browse;
      _busy = false;
    });
  }

  Future<void> _shuffle() async {
    if (_busy || _roundsDone >= DailyCards.rounds) return;
    setState(() => _busy = true);
    final earned = await ref.read(adServiceProvider).showRewarded();
    if (!mounted) return;
    if (!earned) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(adUnavailableMessage)));
      return;
    }
    // Face down, together in the middle, then out again in a new order.
    setState(() {
      _phase = _Phase.shuffling;
      _open.clear();
      _picked.clear();
    });
    await Future<void>.delayed(_flipTime);
    if (!mounted) return;
    setState(() => _gathered = true);
    await Future<void>.delayed(_moveTime + const Duration(milliseconds: 150));
    if (!mounted) return;
    setState(() {
      _startPicks(round: _roundsDone + 1, picks: DailyCards.picksPerRound);
      _phase = _Phase.shuffling;
      _gathered = false;
    });
    await Future<void>.delayed(_moveTime);
    if (!mounted) return;
    setState(() {
      _phase = _Phase.pick;
      _busy = false;
    });
  }

  static const _flipTime = Duration(milliseconds: 380);
  static const _moveTime = Duration(milliseconds: 420);

  String get _subtitle => switch (_phase) {
    _Phase.pick when _round == 0 => 'Bir kart seç, ödülü senin!',
    _Phase.pick || _Phase.shuffling => 'Kartlar karıştırıldı, ödüllerini seç!',
    _ => 'Karıştır ve ödüllerini seç!',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // The menu picture, blurred: a tiny copy stretched out costs
          // nothing to draw, unlike a blur filter.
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
                const SizedBox(height: 6),
                Text('Günlük Ödüller', style: gameLettering(34)),
                const SizedBox(height: 6),
                Text(
                  _phase == _Phase.loading ? '' : _subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFFF1D0),
                  ),
                ),
                Expanded(
                  child: _phase == _Phase.loading
                      ? const SizedBox.shrink()
                      : LayoutBuilder(builder: _cards),
                ),
                _bottom(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cards(BuildContext context, BoxConstraints box) {
    const gap = 14.0;
    final width = math.min((box.maxWidth - 48 - 2 * gap) / 3, 112.0);
    final height = math.min(width * 1.32, (box.maxHeight - 2 * gap) / 3);
    final cardWidth = height / 1.32;
    final top = (box.maxHeight - (3 * height + 2 * gap)) / 2;
    Offset place(int slot) {
      final row = slot ~/ 3;
      final inRow = row < 2 ? 3 : DailyCards.rewards.length - 6;
      final left = (box.maxWidth - (inRow * cardWidth + (inRow - 1) * gap)) / 2;
      return Offset(
        left + (slot % 3) * (cardWidth + gap),
        top + row * (height + gap),
      );
    }

    final middle = place(4);
    return Stack(
      children: [
        for (var reward = 0; reward < DailyCards.rewards.length; reward++)
          () {
            final slot = _order.indexOf(reward);
            final at = _gathered ? middle : place(slot);
            return AnimatedPositioned(
              key: ValueKey(reward),
              duration: _moveTime,
              curve: Curves.easeInOutCubic,
              left: at.dx,
              top: at.dy,
              width: cardWidth,
              height: height,
              child: AnimatedBuilder(
                animation: _bob,
                builder: (context, child) {
                  // Each card drifts a little, out of step with the rest.
                  final t = _bob.value * 2 * math.pi + slot * 0.9;
                  return Transform.translate(
                    offset: Offset(0, math.sin(t) * 3),
                    child: Transform.rotate(
                      angle: _gathered
                          ? (reward - 3.5) * 0.03
                          : math.sin(t + 1) * 0.018,
                      child: child,
                    ),
                  );
                },
                child: _FlipCard(
                  reward: DailyCards.rewards[reward],
                  open: _open.contains(reward),
                  picked: _picked.contains(reward),
                  onTap: _phase == _Phase.pick && !_open.contains(reward)
                      ? () => _pick(reward)
                      : null,
                ),
              ),
            );
          }(),
      ],
    );
  }

  Widget _bottom() {
    final won = [
      if (_wonGold > 0) '+$_wonGold altın',
      if (_wonHints > 0) '+$_wonHints ipucu',
    ];
    final left = DailyCards.rounds - _roundsDone;
    return SizedBox(
      height: 150,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (won.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'Kazandığın: ${won.join(' · ')}',
                style: gameLettering(18, color: GameArt.gold),
              ),
            ),
          switch (_phase) {
            _Phase.pick when _picksLeft > 0 => Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$_picksLeft ',
                    style: gameLettering(30, color: GameArt.gold),
                  ),
                  TextSpan(text: 'Kart Seç', style: gameLettering(28)),
                ],
              ),
            ),
            _Phase.browse when left > 0 => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    for (var i = 0; i < DailyCards.rounds; i++)
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < left
                              ? const Color(0xFFFFD45A)
                              : const Color(0x55FFFFFF),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ArtButton(
                      label: 'Karıştır',
                      height: 64,
                      minWidth: 240,
                      onPressed: _busy ? null : _shuffle,
                    ),
                    const Positioned(
                      left: 18,
                      top: 0,
                      bottom: 6,
                      child: Center(child: PlayBadge(size: 30)),
                    ),
                  ],
                ),
              ],
            ),
            _Phase.browse => Text(
              'Yarın yeni kartlar gelecek!',
              style: gameLettering(20),
            ),
            _ => const SizedBox.shrink(),
          },
        ],
      ),
    );
  }
}

/// One card: its back, or turned over, its reward.
class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.reward,
    required this.open,
    required this.picked,
    required this.onTap,
  });

  final CardReward reward;
  final bool open;

  /// Picked by the player since the last shuffle: lit.
  final bool picked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: open ? reward.text : 'Kapalı kart',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: open ? 1 : 0),
          duration: _DailyCardsScreenState._flipTime,
          curve: Curves.easeInOut,
          builder: (context, turn, _) {
            final front = turn >= 0.5;
            final angle = front ? (turn - 1) * math.pi : turn * math.pi;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(angle),
              child: front
                  ? _Front(reward: reward, picked: picked)
                  : const _Back(),
            );
          },
        ),
      ),
    );
  }
}

BoxDecoration _cardFrame({required Gradient fill, required Color edge}) =>
    BoxDecoration(
      gradient: fill,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: edge, width: 3),
      boxShadow: const [
        BoxShadow(color: Color(0x88000000), offset: Offset(0, 4)),
      ],
    );

class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) => Container(
    decoration: _cardFrame(
      fill: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3E8E41), Color(0xFF1B5E20)],
      ),
      edge: const Color(0xFFE0B84E),
    ),
    child: Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0x66FFE08A), width: 1.5),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            '?',
            style: embossedLettering(54, edge: const Color(0xFF0F3A12)),
          ),
        ),
      ),
    ),
  );
}

class _Front extends StatelessWidget {
  const _Front({required this.reward, required this.picked});

  final CardReward reward;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final featured = reward.featured;
    final card = Container(
      decoration: _cardFrame(
        fill: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: featured
              ? const [Color(0xFFFFF3C4), Color(0xFFFFC94A)]
              : const [Color(0xFFFFF8E6), Color(0xFFEBD8B0)],
        ),
        edge: picked
            ? const Color(0xFF43A047)
            : featured
            ? const Color(0xFFFFB300)
            : const Color(0xFF8A5A14),
      ),
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GameIcon(reward.gold > 0 ? GameArt.coin : GameArt.hint, size: 48),
            const SizedBox(height: 4),
            Text(
              reward.gold > 0 ? '${reward.gold}' : '×${reward.hints}',
              style: embossedLettering(26, edge: woodEdge),
            ),
          ],
        ),
      ),
    );
    if (!picked) return card;
    // Picked: lit in green, with a tick.
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Color(0xAA66BB6A), blurRadius: 14),
            ],
          ),
        ),
        card,
        const Positioned(
          right: -8,
          top: -8,
          child: GameIcon(GameArt.check, size: 28),
        ),
      ],
    );
  }
}
