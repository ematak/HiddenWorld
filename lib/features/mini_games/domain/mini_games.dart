import 'dart:math' as math;

import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../progress/data/progress_repository.dart';
import 'daily_program.dart';

/// The games of the games corner, each with a daily number of paid plays.
enum MiniGame {
  dailyPuzzle('daily', 'Günün Bulmacası', 1),
  memory('memory', 'Hafıza Kartları', 3),
  words('words', 'Kelime Tahmini', 3),
  sudoku('sudoku', 'Resimli Sudoku', 3),
  missing('missing', 'Kayıp Nesne', 3),
  treasure('treasure', 'Hazine Avı', 3),
  shadows('shadows', 'Gölge Eşleştirme', 3),
  puzzle('puzzle', 'Mini Yapboz', 3),
  tiles('tiles', 'Mini Mahjong', 3);

  const MiniGame(this.key, this.title, this.paidPlaysPerDay);

  /// Part of the ledger reference of its rewards.
  final String key;
  final String title;

  /// Plays a day that pay; later plays are for fun.
  final int paidPlaysPerDay;

  /// Whether the [play]th play (from 1) of today's round is opened with
  /// an ad: the first is free, the later paid ones need one each. Plays
  /// after the round, for fun, are free again.
  bool needsAdFor(int play) => play >= 2 && play <= paidPlaysPerDay;

  /// The reward of the [play]th play (from 1) on the local day of [now].
  Gift gift(DateTime now, int play, {int gold = 0, int hints = 0}) => Gift(
    reason: LedgerReason.miniGame,
    referenceId: '$key:${Gift.dayKey(now)}#$play',
    gold: gold,
    hints: hints,
  );
}

/// Gold and hints, as a reward.
class Prize {
  const Prize({this.gold = 0, this.hints = 0});

  final int gold;
  final int hints;

  bool get isEmpty => gold == 0 && hints == 0;

  /// "+150 altın · +1 ipucu".
  String get text => [
    if (gold > 0) '+$gold altın',
    if (hints > 0) '+$hints ipucu',
  ].join(' · ');
}

/// Days in a row the daily puzzle was finished, and their rewards, which
/// come round every week.
abstract final class Streak {
  /// Rewards of the 1st to 7th day of a week of the streak.
  static const List<Prize> week = [
    Prize(gold: 25),
    Prize(gold: 40),
    Prize(hints: 1),
    Prize(gold: 50),
    Prize(gold: 75),
    Prize(gold: 100),
    Prize(gold: 200, hints: 3),
  ];

  /// The reward for the [days]th day in a row (from 1).
  static Prize prizeFor(int days) => week[(days - 1) % week.length];

  /// The reward for reaching [days] days in a row on the day of [now].
  static Gift gift(DateTime now, int days) {
    final prize = prizeFor(days);
    return Gift(
      reason: LedgerReason.streak,
      referenceId: 'streak:${Gift.dayKey(now)}',
      gold: prize.gold,
      hints: prize.hints,
    );
  }

  /// How far back a streak is counted.
  static const int longest = 400;
}

/// Gold for the daily puzzle, the first finish of the day.
const Prize dailyPuzzlePrize = Prize(gold: 150);

/// Gold for a play of the small puzzle, by its [stars].
Prize miniPuzzlePrize(int stars) => Prize(
  gold: switch (stars) {
    3 => 150,
    2 => 110,
    _ => 75,
  },
);

/// Gold for a play of the small mahjong, by its [stars].
Prize miniTilesPrize(int stars) => Prize(
  gold: switch (stars) {
    3 => 180,
    2 => 135,
    _ => 90,
  },
);

/// Today in the games corner: paid plays left and the streak.
class MiniGamesStatus {
  const MiniGamesStatus({
    required this.played,
    required this.streak,
    required this.games,
  });

  /// The small games offered today.
  final List<MiniGame> games;

  /// Paid plays already taken today, by game.
  final Map<MiniGame, int> played;

  /// Days in a row the daily puzzle was finished, today included if it
  /// was; a streak still alive until tonight counts too.
  final int streak;

  int playedOf(MiniGame game) => played[game] ?? 0;

  int paidLeft(MiniGame game) =>
      math.max(0, game.paidPlaysPerDay - playedOf(game));

  bool get dailyDone => playedOf(MiniGame.dailyPuzzle) > 0;

  /// Some game still pays today: the home button shows a dot.
  bool get anythingLeft =>
      !dailyDone || games.any((game) => paidLeft(game) > 0);

  static Future<MiniGamesStatus> load(
    ProgressRepository wallet,
    DateTime now,
  ) async {
    Future<bool> taken(Gift gift) => wallet.watchGiftClaimed(gift).first;
    final games = DailyProgram.of(dayNumber(now)).games;
    final played = <MiniGame, int>{};
    for (final game in [MiniGame.dailyPuzzle, ...games]) {
      var count = 0;
      while (count < game.paidPlaysPerDay &&
          await taken(game.gift(now, count + 1))) {
        count++;
      }
      played[game] = count;
    }
    return MiniGamesStatus(
      played: played,
      streak: await streakAt(wallet, now),
      games: games,
    );
  }

  /// Days in a row up to the day of [now] with the daily puzzle done. A
  /// streak that ended yesterday still counts: today can carry it on.
  static Future<int> streakAt(ProgressRepository wallet, DateTime now) async {
    Future<bool> doneOn(DateTime day) =>
        wallet.watchGiftClaimed(MiniGame.dailyPuzzle.gift(day, 1)).first;
    var day = DateTime(now.year, now.month, now.day);
    if (!await doneOn(day)) day = _dayBefore(day);
    var days = 0;
    while (days < Streak.longest && await doneOn(day)) {
      days++;
      day = _dayBefore(day);
    }
    return days;
  }

  /// The day before [day], by the calendar (a summer-time change keeps it
  /// at midnight).
  static DateTime _dayBefore(DateTime day) =>
      DateTime(day.year, day.month, day.day - 1);
}

/// Pays the first unpaid of [game]'s plays today, if one is left; returns
/// what was paid, or null when today's paid plays are used up.
Future<({Gift gift, int play})?> payPlay(
  ProgressRepository wallet,
  MiniGame game,
  DateTime now, {
  int gold = 0,
  int hints = 0,
}) async {
  for (var play = 1; play <= game.paidPlaysPerDay; play++) {
    final gift = game.gift(now, play, gold: gold, hints: hints);
    if (await wallet.claimGift(gift, at: now)) return (gift: gift, play: play);
  }
  return null;
}

/// The same gold again, for an ad watched after the play that earned it.
Gift doubleGift(Gift earned) => Gift(
  reason: LedgerReason.adReward,
  referenceId: 'double:${earned.referenceId}',
  gold: earned.gold,
);

/// [text] in capitals, the Turkish way: i to İ and ı to I.
String turkishUpper(String text) =>
    text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Days since 1 January 1970 of the local date of [now]: the same number
/// all day, the next one tomorrow.
int dayNumber(DateTime now) =>
    DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;
