import 'ledger_reason.dart';

/// A one-time gift of gold, and maybe hints. Its ledger [reason] plus [referenceId] identify it,
/// so it can never be paid twice.
class Gift {
  const Gift({
    required this.reason,
    required this.referenceId,
    required this.gold,
    this.hints = 0,
  });

  /// Gold for starting the game, so hints are usable from the first level.
  const Gift.welcome({this.gold = 100})
    : hints = 0,
      reason = LedgerReason.welcomeBonus,
      referenceId = 'welcome';

  /// Gold for opening the game on the local calendar day of [now].
  /// It is the card the player picks first that day.
  Gift.daily(DateTime now, {this.gold = 25, this.hints = 0})
    : reason = LedgerReason.dailyReward,
      referenceId = dayKey(now);

  /// Gold for the [watch]th rewarded ad watched in the store on the local
  /// day of [now] (from 1 to [adGoldPerDay]).
  Gift.adGold(DateTime now, int watch, {this.gold = 100})
    : hints = 0,
      reason = LedgerReason.adReward,
      referenceId = 'ad_gold:${dayKey(now)}#$watch';

  /// The [pick]th card (1 or 2) picked after the [round]th shuffle (from 1)
  /// of the daily cards on the local day of [now].
  Gift.dailyCard(
    DateTime now,
    int round,
    int pick, {
    this.gold = 0,
    this.hints = 0,
  }) : reason = LedgerReason.dailyCards,
       referenceId = 'cards:${dayKey(now)}#$round-$pick';

  /// Rewarded ads for gold a player may watch in the store each day.
  static const int adGoldPerDay = 5;

  final String reason;
  final String referenceId;
  final int gold;
  final int hints;

  /// "2026-12-11": the player's local date, so the reward resets at their
  /// midnight.
  static String dayKey(DateTime now) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}';
  }
}
