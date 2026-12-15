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

  /// Gold and free hints from a chest on the treasure road.
  static const String roadChest = 'road_chest';

  /// Gold paid for a pack of hints, and the hints it gave.
  static const String hintPack = 'hint_pack';

  /// A card picked after a shuffle of the daily cards.
  static const String dailyCards = 'daily_cards';
}
