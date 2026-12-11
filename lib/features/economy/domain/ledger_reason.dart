/// Why a currency balance changed; stored with every ledger row.
abstract final class LedgerReason {
  static const String levelReward = 'level_reward';
  static const String hint = 'hint';
}
