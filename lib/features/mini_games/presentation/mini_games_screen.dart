import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/event_button.dart';
import '../../../core/widgets/game_ui.dart';
import '../../plays/presentation/play_shell.dart';
import '../../plays/presentation/trial_plays.dart';
import '../application/mini_games_providers.dart';
import '../domain/memory_game.dart';
import '../domain/mini_games.dart';
import '../domain/missing_object.dart';
import '../domain/picture_sudoku.dart';
import '../domain/shadow_match.dart';
import '../domain/treasure_hunt.dart';
import '../domain/word_game.dart';
import 'mini_game_ui.dart';

/// Pictures of the games, from the game's own objects.
const String _binoculars = 'assets/images/objects/t02b_binoculars.webp';
const String _dice = 'assets/images/objects/t02a_white_die.webp';
const String _envelope = 'assets/images/objects/t01b_envelope.webp';
const String _puzzlePiece = 'assets/images/objects/t04b_puzzle_piece.webp';
const String _eyeglasses = 'assets/images/objects/t04b_eyeglasses.webp';
const String _goldRing = 'assets/images/objects/t01b_gold_ring.webp';
const String _mask = 'assets/images/objects/t02a_theater_mask.webp';

/// The games corner: the daily puzzle with its streak, and the small games
/// that pay a few times a day.
class MiniGamesScreen extends ConsumerWidget {
  const MiniGamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(miniGamesStatusProvider).value;

    /// Goes to [game] at [route], once its next play may start: the 2nd
    /// and 3rd of the day are opened with an ad.
    Future<void> open(MiniGame game, String route) async {
      final play = (status?.playedOf(game) ?? 0) + 1;
      if (!await unlockPlay(context, ref, game, play)) return;
      if (context.mounted) context.go(route);
    }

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
                  if (tryPlays) ...[
                    const TrialPlaysCard(),
                    const SizedBox(height: 14),
                  ],
                  _StreakBanner(status: status),
                  const SizedBox(height: 14),
                  _GameCard(
                    picture: _binoculars,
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
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: _SmallCard(
                            picture: _dice,
                            title: MiniGame.memory.title,
                            text: 'Kartları çevir, eşleri bul.',
                            prize:
                                '${MemoryGame.prizeFor(1).gold}–${MemoryGame.prizeFor(3).gold} altın',
                            left: status.paidLeft(MiniGame.memory),
                            of: MiniGame.memory.paidPlaysPerDay,
                            onTap: () =>
                                open(MiniGame.memory, AppRoutes.memoryGame),
                          ),
                        ),
                        Expanded(
                          child: _SmallCard(
                            picture: _envelope,
                            title: MiniGame.words.title,
                            text: 'Nesnenin adını harflerden kur.',
                            prize:
                                '${WordPuzzle.prizeFor(0).gold}–${WordPuzzle.prizeFor(WordPuzzle.perRound).gold} altın',
                            left: status.paidLeft(MiniGame.words),
                            of: MiniGame.words.paidPlaysPerDay,
                            onTap: () =>
                                open(MiniGame.words, AppRoutes.wordGame),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: _SmallCard(
                            picture: _puzzlePiece,
                            title: MiniGame.sudoku.title,
                            text: 'Resimlerle 4×4 sudoku.',
                            prize:
                                '${PictureSudoku.prizeFor(1).gold}–${PictureSudoku.prizeFor(3).gold} altın',
                            left: status.paidLeft(MiniGame.sudoku),
                            of: MiniGame.sudoku.paidPlaysPerDay,
                            onTap: () =>
                                open(MiniGame.sudoku, AppRoutes.sudoku),
                          ),
                        ),
                        Expanded(
                          child: _SmallCard(
                            picture: _eyeglasses,
                            title: MiniGame.missing.title,
                            text: 'Hangi nesne kayboldu?',
                            prize:
                                '${MissingObject.prizeFor(0).gold}–${MissingObject.prizeFor(MissingObject.best).gold} altın',
                            left: status.paidLeft(MiniGame.missing),
                            of: MiniGame.missing.paidPlaysPerDay,
                            onTap: () =>
                                open(MiniGame.missing, AppRoutes.missingObject),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: _SmallCard(
                            picture: _goldRing,
                            title: MiniGame.treasure.title,
                            text: 'Sıcak mı soğuk mu? Hazineyi bul.',
                            prize:
                                '${TreasureHunt.prizeFor(found: true, taps: TreasureHunt.tapsAllowed).gold}–${TreasureHunt.prizeFor(found: true, taps: 1).gold} altın',
                            left: status.paidLeft(MiniGame.treasure),
                            of: MiniGame.treasure.paidPlaysPerDay,
                            onTap: () =>
                                open(MiniGame.treasure, AppRoutes.treasureHunt),
                          ),
                        ),
                        Expanded(
                          child: _SmallCard(
                            picture: _mask,
                            title: MiniGame.shadows.title,
                            text: 'Her resmi kendi gölgesine koy.',
                            prize:
                                '${ShadowMatch.prizeFor(5).gold}–${ShadowMatch.prizeFor(0).gold} altın',
                            left: status.paidLeft(MiniGame.shadows),
                            of: MiniGame.shadows.paidPlaysPerDay,
                            onTap: () =>
                                open(MiniGame.shadows, AppRoutes.shadowMatch),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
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
  });

  final String picture;
  final String title;
  final String text;
  final String prize;
  final bool done;
  final String doneText;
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
                            done ? doneText : prize,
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
          _binoculars,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// A small game of the corner: picture, name, a line, and today's state.
class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.picture,
    required this.title,
    required this.text,
    required this.prize,
    required this.left,
    required this.of,
    required this.onTap,
  });

  final String picture;
  final String title;
  final String text;
  final String prize;
  final int left;
  final int of;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = left == 0;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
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
          child: Column(
            spacing: 4,
            children: [
              Container(
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(7),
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
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: GameArt.ink,
                ),
              ),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: GameArt.ink),
              ),
              const Spacer(),
              Text(
                done ? 'Bugünkü ödüller alındı ✓' : prize,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: done
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF8A5A14),
                ),
              ),
              if (!done)
                Text(
                  'Bugün $left/$of ödüllü',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6D4C2E),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
