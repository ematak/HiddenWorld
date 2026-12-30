import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/event_button.dart';
import '../../../core/widgets/game_ui.dart';
import '../../level/domain/level_catalog.dart';
import '../application/mini_games_providers.dart';
import '../domain/memory_game.dart';
import '../domain/mini_games.dart';
import '../domain/missing_object.dart';
import '../domain/picture_sudoku.dart';
import '../domain/shadow_match.dart';
import '../domain/treasure_hunt.dart';
import '../domain/word_game.dart';
import 'mini_game_ui.dart';

const String _objects = 'assets/images/objects';
const String _binoculars = '$_objects/t02b_binoculars.webp';

/// How a game is shown on its card. The pictures are the game's own objects.
typedef _Face = ({String picture, String text});

_Face _faceOf(LevelKind kind) => switch (kind) {
  LevelKind.search => (
    picture: _binoculars,
    text:
        'Nesne Bul: $dailyPuzzleObjects nesneyi '
        '${dailyPuzzleSeconds ~/ 60} dakikada bul.',
  ),
  LevelKind.puzzle => (
    picture: '$_objects/t04b_puzzle_piece.webp',
    text: 'Yapboz: dağılan resmi yeniden birleştir.',
  ),
  LevelKind.differences => (
    picture: '$_objects/t04b_eyeglasses.webp',
    text: 'Farkı Bul: iki resim arasındaki 10 farkı bul.',
  ),
  LevelKind.tiles => (
    picture: '$_objects/t01b_domino.webp',
    text: 'Tarihi Mahjong: taşları eşleştir, masayı boşalt.',
  ),
};

/// Where a small game is played, how it looks, and the least and the most it
/// pays.
typedef _GameInfo = ({
  String route,
  String picture,
  String text,
  Prize least,
  Prize most,
});

_GameInfo _infoOf(MiniGame game) => switch (game) {
  MiniGame.memory => (
    route: AppRoutes.memoryGame,
    picture: '$_objects/t02a_white_die.webp',
    text: 'Kartları çevir, eşleri bul.',
    least: MemoryGame.prizeFor(1),
    most: MemoryGame.prizeFor(3),
  ),
  MiniGame.words => (
    route: AppRoutes.wordGame,
    picture: '$_objects/t01b_envelope.webp',
    text: 'Nesnenin adını harflerden kur.',
    least: WordPuzzle.prizeFor(0),
    most: WordPuzzle.prizeFor(WordPuzzle.perRound),
  ),
  MiniGame.sudoku => (
    route: AppRoutes.sudoku,
    picture: '$_objects/t01a_chess_knight.webp',
    text: 'Resimlerle 4×4 sudoku.',
    least: PictureSudoku.prizeFor(1),
    most: PictureSudoku.prizeFor(3),
  ),
  MiniGame.missing => (
    route: AppRoutes.missingObject,
    picture: '$_objects/t01a_straw_hat.webp',
    text: 'Hangi nesne kayboldu?',
    least: MissingObject.prizeFor(0),
    most: MissingObject.prizeFor(MissingObject.best),
  ),
  MiniGame.treasure => (
    route: AppRoutes.treasureHunt,
    picture: '$_objects/t01b_gold_ring.webp',
    text: 'Sıcak mı soğuk mu? Hazineyi bul.',
    least: TreasureHunt.prizeFor(found: true, taps: TreasureHunt.tapsAllowed),
    most: TreasureHunt.prizeFor(found: true, taps: 1),
  ),
  MiniGame.shadows => (
    route: AppRoutes.shadowMatch,
    picture: '$_objects/t02a_theater_mask.webp',
    text: 'Her resmi kendi gölgesine koy.',
    least: ShadowMatch.prizeFor(5),
    most: ShadowMatch.prizeFor(0),
  ),
  MiniGame.puzzle => (
    route: AppRoutes.miniPuzzle,
    picture: '$_objects/t04b_puzzle_piece.webp',
    text: '12 parçalık kısa bir yapboz.',
    least: miniPuzzlePrize(1),
    most: miniPuzzlePrize(3),
  ),
  MiniGame.tiles => (
    route: AppRoutes.miniTiles,
    picture: '$_objects/t01b_domino.webp',
    text: 'Az taşlı, çabuk biten mahjong.',
    least: miniTilesPrize(1),
    most: miniTilesPrize(3),
  ),
  MiniGame.dailyPuzzle => (
    route: AppRoutes.dailyPuzzle,
    picture: _binoculars,
    text: '',
    least: dailyPuzzlePrize,
    most: dailyPuzzlePrize,
  ),
};

/// The games corner: the daily puzzle with its streak, the small games of
/// today, and what comes tomorrow.
class MiniGamesScreen extends ConsumerWidget {
  const MiniGamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(miniGamesStatusProvider).value;
    final day = dayNumber(ref.read(clockProvider)());
    final today = ref.watch(dayProgramProvider(day)).value;
    final tomorrow = ref.watch(dayProgramProvider(day + 1)).value;
    final place = ref.watch(dayPlaceProvider(day)).value;

    /// Goes to [game], once its next play may start: the 2nd and 3rd of the
    /// day are opened with an ad.
    Future<void> open(MiniGame game) async {
      final play = (status?.playedOf(game) ?? 0) + 1;
      if (!await unlockPlay(context, ref, game, play)) return;
      if (context.mounted) context.go(_infoOf(game).route);
    }

    return MiniGamePage(
      title: 'Oyunlar',
      subtitle: 'Her gün başka oyunlar: oyna, serini büyüt!',
      child: status == null || today == null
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
                    picture: _faceOf(today.puzzle).picture,
                    title: MiniGame.dailyPuzzle.title,
                    text: _faceOf(today.puzzle).text,
                    prize: dailyPuzzlePrize.text,
                    done: status.dailyDone,
                    doneText: 'Bugün bitti ✓',
                    onTap: () => context.go(AppRoutes.dailyPuzzle),
                  ),
                  const SizedBox(height: 16),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      place == null
                          ? 'Bugünün Oyunları'
                          : 'Bugünün Yeri: ${place.title}',
                      style: gameLettering(20, color: GameArt.gold),
                    ),
                  ),
                  for (final game in today.games) ...[
                    const SizedBox(height: 10),
                    _smallCard(status, game, () => open(game)),
                  ],
                  if (tomorrow != null) ...[
                    const SizedBox(height: 16),
                    _Tomorrow(
                      puzzle: tomorrow.puzzle.label,
                      games: [for (final game in tomorrow.games) game.title],
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _smallCard(MiniGamesStatus status, MiniGame game, VoidCallback open) {
    final info = _infoOf(game);
    final left = status.paidLeft(game);
    return _GameCard(
      picture: info.picture,
      title: game.title,
      text: info.text,
      prize:
          '${info.least.gold}–${info.most.gold} altın'
          '  ·  $left hak',
      done: left == 0,
      doneText: 'Bugünkü ödüller alındı ✓',
      onTap: open,
    );
  }
}

/// What the next day brings.
class _Tomorrow extends StatelessWidget {
  const _Tomorrow({required this.puzzle, required this.games});

  final String puzzle;
  final List<String> games;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
    decoration: BoxDecoration(
      color: const Color(0xCC2B1A0E),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE0B84E), width: 2),
    ),
    child: Column(
      spacing: 4,
      children: [
        Text('Yarın', style: gameLettering(18, color: GameArt.gold)),
        Text(
          'Günün Bulmacası: $puzzle\n${games.join('  ·  ')}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: Color(0xFFFFF1D0),
          ),
        ),
      ],
    ),
  );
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
