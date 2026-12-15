import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/event_button.dart';
import '../../../core/widgets/game_ui.dart';
import '../application/mini_games_providers.dart';
import '../domain/memory_game.dart';
import '../domain/mini_games.dart';
import '../domain/word_game.dart';
import 'mini_game_ui.dart';

/// Pictures of the games, from the game's own objects.
const String _magnifier = 'assets/images/objects/s01_magnifier.webp';
const String _dice = 'assets/images/objects/s01_dice.webp';
const String _postcard = 'assets/images/objects/s03_postcard.webp';

/// The games corner: the daily puzzle with its streak, and the small games
/// that pay a few times a day.
class MiniGamesScreen extends ConsumerWidget {
  const MiniGamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(miniGamesStatusProvider).value;
    return MiniGamePage(
      title: 'Oyunlar',
      subtitle: 'Her gün oyna, serini büyüt, ödülleri topla!',
      child: status == null
          ? const SizedBox.shrink()
          // Few enough to build all at once.
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StreakBanner(status: status),
                  const SizedBox(height: 14),
                  _GameCard(
                    picture: _magnifier,
                    title: MiniGame.dailyPuzzle.title,
                    text:
                        'Her gün yeni bir sahne: $dailyPuzzleObjects nesneyi '
                        '${dailyPuzzleSeconds ~/ 60} dakikada bul.',
                    prize: dailyPuzzlePrize.text,
                    done: status.dailyDone,
                    doneText: 'Bugün bitti ✓',
                    onTap: () => context.go(AppRoutes.dailyPuzzle),
                  ),
                  const SizedBox(height: 12),
                  _GameCard(
                    picture: _dice,
                    title: MiniGame.memory.title,
                    text: 'Kartları çevir, aynı resimleri eşleştir.',
                    prize:
                        '${MemoryGame.prizeFor(1).gold}–'
                        '${MemoryGame.prizeFor(3).gold} altın',
                    done: status.paidLeft(MiniGame.memory) == 0,
                    doneText: 'Bugünkü ödüller alındı ✓',
                    left: _left(status, MiniGame.memory),
                    onTap: () => context.go(AppRoutes.memoryGame),
                  ),
                  const SizedBox(height: 12),
                  _GameCard(
                    picture: _postcard,
                    title: MiniGame.words.title,
                    text:
                        'Resimdeki nesnenin adını harflerden kur. '
                        'Bir turda ${WordPuzzle.perRound} kelime.',
                    prize:
                        '${WordPuzzle.prizeFor(0).gold}–'
                        '${WordPuzzle.prizeFor(WordPuzzle.perRound).gold} altın',
                    done: status.paidLeft(MiniGame.words) == 0,
                    doneText: 'Bugünkü ödüller alındı ✓',
                    left: _left(status, MiniGame.words),
                    onTap: () => context.go(AppRoutes.wordGame),
                  ),
                ],
              ),
            ),
    );
  }

  static String _left(MiniGamesStatus status, MiniGame game) =>
      'Bugün ${status.paidLeft(game)}/${game.paidPlaysPerDay} ödüllü oyun';
}

/// The days in a row and the rewards of this week of the streak.
class _StreakBanner extends StatelessWidget {
  const _StreakBanner({required this.status});

  final MiniGamesStatus status;

  @override
  Widget build(BuildContext context) {
    final streak = status.streak;
    // The day of the week the next finish (or today's) stands on.
    final current = status.dailyDone ? streak : streak + 1;
    final weekDay = (current - 1) % Streak.week.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xCC2B1A0E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0B84E), width: 2),
      ),
      child: Column(
        children: [
          Row(
            spacing: 8,
            children: [
              const GameIcon(GameArt.flame, size: 34),
              Expanded(
                child: Text(
                  streak == 0
                      ? 'Seri başlat: bugün Günün Bulmacası\'nı bitir!'
                      : '$streak gün üst üste! '
                            '${status.dailyDone ? 'Yarın da gel.' : 'Bugün de bitir, seri sürsün.'}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFFF1D0),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var day = 0; day < Streak.week.length; day++)
                Expanded(
                  child: _StreakDay(
                    day: day + 1,
                    prize: Streak.week[day],
                    done: day < weekDay || (day == weekDay && status.dailyDone),
                    today: day == weekDay,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreakDay extends StatelessWidget {
  const _StreakDay({
    required this.day,
    required this.prize,
    required this.done,
    required this.today,
  });

  final int day;
  final Prize prize;
  final bool done;
  final bool today;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$day. gün: ${prize.text}${done ? ', alındı' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: AspectRatio(
          aspectRatio: 0.8,
          child: Container(
            decoration: BoxDecoration(
              color: done
                  ? const Color(0xFF2E7D32)
                  : today
                  ? const Color(0xFFFFE9A8)
                  : const Color(0xFFF3E3C0),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: today
                    ? const Color(0xFFFFB300)
                    : const Color(0xFF8A5A14),
                width: today ? 2.5 : 1.5,
              ),
            ),
            padding: const EdgeInsets.all(3),
            child: FittedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: done ? Colors.white : GameArt.ink,
                    ),
                  ),
                  if (done)
                    const GameIcon(GameArt.check, size: 26)
                  else
                    GameIcon(
                      prize.hints > 0 ? GameArt.hint : GameArt.coin,
                      size: 26,
                    ),
                  Text(
                    prize.hints > 0 && prize.gold > 0
                        ? '${prize.gold}+${prize.hints}'
                        : prize.hints > 0
                        ? '×${prize.hints}'
                        : '${prize.gold}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: done ? Colors.white : GameArt.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One game: its picture, what it is, what it pays, and today's state.
class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.picture,
    required this.title,
    required this.text,
    required this.prize,
    required this.done,
    required this.doneText,
    required this.onTap,
    this.left,
  });

  final String picture;
  final String title;
  final String text;
  final String prize;
  final bool done;
  final String doneText;
  final String? left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF8E6), Color(0xFFEBD8B0)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF8A5A14), width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x88000000), offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 76,
                height: 76,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE9A8),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE0B84E), width: 3),
                ),
                child: Image.asset(
                  picture,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: GameArt.ink,
                      ),
                    ),
                    Text(
                      text,
                      style: const TextStyle(fontSize: 14, color: GameArt.ink),
                    ),
                    Row(
                      spacing: 4,
                      children: [
                        const GameIcon(GameArt.coin, size: 18),
                        Flexible(
                          child: Text(
                            done ? doneText : (left ?? prize),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: done
                                  ? const Color(0xFF2E7D32)
                                  : const Color(0xFF8A5A14),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!done && left != null)
                      Text(
                        'Ödül: $prize',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6D4C2E),
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: GameArt.ink, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

/// The games corner's button on the home screen; a dot while a game still
/// pays today.
class MiniGamesButton extends ConsumerWidget {
  const MiniGamesButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(miniGamesStatusProvider).value;
    final waiting = status?.anythingLeft ?? false;
    return EventButton(
      label: 'Oyunlar',
      caption: status == null || status.streak == 0
          ? 'Oyna!'
          : 'Seri ${status.streak}',
      waiting: waiting,
      onPressed: () => context.go(AppRoutes.games),
      picture: Padding(
        padding: const EdgeInsets.all(4),
        child: Image.asset(
          _magnifier,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
