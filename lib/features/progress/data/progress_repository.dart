import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../economy/domain/currency.dart';
import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_difficulty.dart';
import '../domain/level_progress.dart';
import '../domain/reward_rules.dart';

/// The player's saved progress and wallet. UI code depends on this
/// interface; widget tests use an in-memory fake.
abstract interface class ProgressRepository {
  /// Records of every completed level, keyed by level id, updated live.
  Stream<Map<String, LevelProgress>> watchProgress();

  /// Current balance of [currency], updated live.
  Stream<int> watchBalance(Currency currency);

  /// Saves a finished play of [level] and pays its reward, atomically;
  /// a harder level ([difficulty]) pays more.
  /// A timed play passes its [timeLimit] and the [timeLeft] at the finish.
  /// A play that counts its stars its own way passes [stars].
  /// The play's [score] is kept, and compared with the record of all
  /// levels.
  Future<LevelReward> recordCompletion({
    required Level level,
    required int misses,
    int? stars,
    int score = 0,
    required Duration elapsed,
    required DateTime completedAt,
    LevelDifficulty difficulty = LevelDifficulty.normal,
    Duration? timeLeft,
    Duration? timeLimit,
  });

  /// Pays [gift] unless it was paid before; returns whether it paid.
  Future<bool> claimGift(Gift gift, {required DateTime at});

  /// Whether [gift] has been paid, updated live.
  Stream<bool> watchGiftClaimed(Gift gift);

  /// Takes [amount] gold for [reason] if the balance covers it; returns
  /// whether it did. Check and spend are one transaction, so two quick
  /// purchases can never overdraw the wallet.
  Future<bool> trySpendGold(
    int amount, {
    required String reason,
    String? referenceId,
    required DateTime at,
  });

  /// Uses one free hint, if the player has one; returns whether it did.
  Future<bool> trySpendFreeHint({String? referenceId, required DateTime at});

  /// Buys [count] hints for [price] gold if the balance covers it; returns
  /// whether it did. The gold and the hints change in one transaction.
  Future<bool> tryBuyHints(
    int count, {
    required int price,
    String? referenceId,
    required DateTime at,
  });
}

class DriftProgressRepository implements ProgressRepository {
  DriftProgressRepository(this._db, {this._rules = const RewardRules()});

  final AppDatabase _db;
  final RewardRules _rules;

  @override
  Stream<Map<String, LevelProgress>> watchProgress() => _db
      .watchLevelProgress()
      .map((rows) => {for (final row in rows) row.levelId: _toProgress(row)});

  @override
  Stream<int> watchBalance(Currency currency) => _db.watchBalance(currency);

  @override
  Future<LevelReward> recordCompletion({
    required Level level,
    required int misses,
    int? stars,
    int score = 0,
    required Duration elapsed,
    required DateTime completedAt,
    LevelDifficulty difficulty = LevelDifficulty.normal,
    Duration? timeLeft,
    Duration? timeLimit,
  }) {
    // One transaction: the record and the gold are saved together or not
    // at all, so a crash can never pay twice or lose a reward.
    return _db.transaction(() async {
      final row = await _db.levelProgressById(level.id);
      final previous = row == null ? null : _toProgress(row);
      final reward = _rules
          .rewardFor(
            misses: misses,
            stars: stars,
            previous: previous,
            difficulty: difficulty,
            timeLeft: timeLeft,
            timeLimit: timeLimit,
          )
          .withScore(score, previousRecord: await _db.bestScoreEver());
      final timeMs = elapsed.inMilliseconds;

      await _db
          .into(_db.levelProgressTable)
          .insertOnConflictUpdate(
            LevelProgressTableCompanion.insert(
              levelId: level.id,
              worldId: level.worldId,
              bestStars: row == null || reward.stars > row.bestStars
                  ? reward.stars
                  : row.bestStars,
              bestTimeMs: Value(
                row?.bestTimeMs == null || timeMs < row!.bestTimeMs!
                    ? timeMs
                    : row.bestTimeMs,
              ),
              bestScore: Value(
                row?.bestScore == null || score > row!.bestScore!
                    ? score
                    : row.bestScore,
              ),
              completions: (row?.completions ?? 0) + 1,
              firstCompletedAt: row?.firstCompletedAt ?? completedAt,
              lastCompletedAt: completedAt,
            ),
          );

      if (reward.gold > 0) {
        await _db
            .into(_db.currencyLedgerTable)
            .insert(
              CurrencyLedgerTableCompanion.insert(
                currency: Currency.gold,
                amount: reward.gold,
                reason: LedgerReason.levelReward,
                referenceId: Value(level.id),
                createdAt: completedAt,
              ),
            );
      }
      return reward;
    });
  }

  @override
  Future<bool> claimGift(Gift gift, {required DateTime at}) {
    return _db.transaction(() async {
      if (await _db.ledgerEntryExists(gift.reason, gift.referenceId)) {
        return false;
      }
      // A gold line even for hints alone: it marks the gift paid.
      for (final (currency, amount) in [
        (Currency.gold, gift.gold),
        if (gift.hints > 0) (Currency.hint, gift.hints),
      ]) {
        if (currency == Currency.gold && amount == 0 && gift.hints > 0) {
          continue;
        }
        await _db
            .into(_db.currencyLedgerTable)
            .insert(
              CurrencyLedgerTableCompanion.insert(
                currency: currency,
                amount: amount,
                reason: gift.reason,
                referenceId: Value(gift.referenceId),
                createdAt: at,
              ),
            );
      }
      return true;
    });
  }

  @override
  Stream<bool> watchGiftClaimed(Gift gift) =>
      _db.watchLedgerEntryExists(gift.reason, gift.referenceId);

  @override
  Future<bool> trySpendGold(
    int amount, {
    required String reason,
    String? referenceId,
    required DateTime at,
  }) => _trySpend(
    Currency.gold,
    amount,
    reason: reason,
    referenceId: referenceId,
    at: at,
  );

  @override
  Future<bool> trySpendFreeHint({String? referenceId, required DateTime at}) =>
      _trySpend(
        Currency.hint,
        1,
        reason: LedgerReason.hint,
        referenceId: referenceId,
        at: at,
      );

  @override
  Future<bool> tryBuyHints(
    int count, {
    required int price,
    String? referenceId,
    required DateTime at,
  }) {
    if (count <= 0) {
      throw ArgumentError.value(count, 'count', 'must be positive');
    }
    return _db.transaction(() async {
      final paid = await _trySpend(
        Currency.gold,
        price,
        reason: LedgerReason.hintPack,
        referenceId: referenceId,
        at: at,
      );
      if (!paid) return false;
      await _db
          .into(_db.currencyLedgerTable)
          .insert(
            CurrencyLedgerTableCompanion.insert(
              currency: Currency.hint,
              amount: count,
              reason: LedgerReason.hintPack,
              referenceId: Value(referenceId),
              createdAt: at,
            ),
          );
      return true;
    });
  }

  Future<bool> _trySpend(
    Currency currency,
    int amount, {
    required String reason,
    String? referenceId,
    required DateTime at,
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    return _db.transaction(() async {
      final balance = await _db.balanceOf(currency);
      if (balance < amount) return false;
      await _db
          .into(_db.currencyLedgerTable)
          .insert(
            CurrencyLedgerTableCompanion.insert(
              currency: currency,
              amount: -amount,
              reason: reason,
              referenceId: Value(referenceId),
              createdAt: at,
            ),
          );
      return true;
    });
  }

  static LevelProgress _toProgress(LevelProgressRow row) => LevelProgress(
    levelId: row.levelId,
    bestStars: row.bestStars,
    completions: row.completions,
    bestTime: row.bestTimeMs == null
        ? null
        : Duration(milliseconds: row.bestTimeMs!),
    bestScore: row.bestScore,
  );
}
