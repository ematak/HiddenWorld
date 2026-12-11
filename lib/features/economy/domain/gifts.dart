import 'ledger_reason.dart';

/// A one-time gold gift. Its ledger [reason] plus [referenceId] identify it,
/// so it can never be paid twice.
class Gift {
  const Gift({
    required this.reason,
    required this.referenceId,
    required this.gold,
  });

  /// Gold for starting the game, so hints are usable from the first level.
  const Gift.welcome({this.gold = 100})
    : reason = LedgerReason.welcomeBonus,
      referenceId = 'welcome';

  /// Gold for opening the game on the local calendar day of [now].
  Gift.daily(DateTime now, {this.gold = 25})
    : reason = LedgerReason.dailyReward,
      referenceId = dayKey(now);

  final String reason;
  final String referenceId;
  final int gold;

  /// "2026-12-11": the player's local date, so the reward resets at their
  /// midnight.
  static String dayKey(DateTime now) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}';
  }
}
