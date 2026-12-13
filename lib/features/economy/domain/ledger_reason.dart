/// Why a currency balance changed; stored with every ledger row.
abstract final class LedgerReason {
  static const String levelReward = 'level_reward';
  static const String hint = 'hint';
  static const String welcomeBonus = 'welcome_bonus';
  static const String dailyReward = 'daily_reward';

  /// Gold for watching a rewarded ad.
  static const String adReward = 'ad_reward';

  /// Gold bought in the store.
  static const String purchase = 'purchase';
}
