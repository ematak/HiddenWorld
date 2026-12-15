import '../../economy/domain/gifts.dart';
import '../../progress/data/progress_repository.dart';

/// What one daily card gives.
class CardReward {
  const CardReward({this.gold = 0, this.hints = 0, this.featured = false});

  final int gold;
  final int hints;

  /// The best card, drawn golden.
  final bool featured;

  /// "200 altın", "2 ipucu".
  String get text => gold > 0 ? '$gold altın' : '$hints ipucu';
}

/// The daily cards: each day one free pick of a card, then a few shuffles,
/// each for a rewarded ad, with [picksPerRound] picks after each.
abstract final class DailyCards {
  static const List<CardReward> rewards = [
    CardReward(gold: 100),
    CardReward(hints: 1),
    CardReward(gold: 200),
    CardReward(hints: 2),
    CardReward(hints: 5, featured: true),
    CardReward(gold: 50),
    CardReward(hints: 3),
    CardReward(gold: 400),
  ];

  /// Shuffles a day.
  static const int rounds = 4;
  static const int picksPerRound = 2;

  /// The gift for [reward] picked as the [pick]th card of [round]; round 0
  /// is the free pick of the day.
  static Gift gift(DateTime now, int round, int pick, CardReward reward) =>
      round == 0
      ? Gift.daily(now, gold: reward.gold, hints: reward.hints)
      : Gift.dailyCard(
          now,
          round,
          pick,
          gold: reward.gold,
          hints: reward.hints,
        );
}

/// How far the player got with today's cards.
class DailyCardsStatus {
  const DailyCardsStatus({
    required this.freePicked,
    required this.roundsDone,
    required this.picksTaken,
  });

  /// Whether today's free card was picked.
  final bool freePicked;

  /// Shuffles whose picks were all taken.
  final int roundsDone;

  /// Picks taken in the shuffle after those, left half done.
  final int picksTaken;

  int get roundsLeft => DailyCards.rounds - roundsDone;

  static Future<DailyCardsStatus> load(
    ProgressRepository wallet,
    DateTime now,
  ) async {
    Future<bool> taken(Gift gift) => wallet.watchGiftClaimed(gift).first;
    final free = await taken(Gift.daily(now));
    var done = 0;
    var picks = 0;
    for (var round = 1; round <= DailyCards.rounds; round++) {
      picks = 0;
      for (var pick = 1; pick <= DailyCards.picksPerRound; pick++) {
        if (await taken(Gift.dailyCard(now, round, pick))) picks++;
      }
      if (picks < DailyCards.picksPerRound) break;
      done++;
      picks = 0;
    }
    return DailyCardsStatus(
      freePicked: free,
      roundsDone: done,
      picksTaken: picks,
    );
  }
}
