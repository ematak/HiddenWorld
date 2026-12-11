import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../economy/domain/currency.dart';
import '../../level/domain/level.dart';
import '../domain/level_progress.dart';
import '../domain/reward_rules.dart';

/// The player's saved progress and wallet. UI code depends on this
/// interface; widget tests use an in-memory fake.
abstract interface class ProgressRepository {
  /// Records of every completed level, keyed by level id, updated live.
  Stream<Map<String, LevelProgress>> watchProgress();

  /// Current balance of [currency], updated live.
  Stream<int> watchBalance(Currency currency);

  /// Saves a finished play of [level] and pays its reward, atomically.
  Future<LevelReward> recordCompletion({
    required Level level,
    required int misses,
    required Duration elapsed,
    required DateTime completedAt,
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
    required Duration elapsed,
    required DateTime completedAt,
  }) {
    // One transaction: the record and the gold are saved together or not
    // at all, so a crash can never pay twice or lose a reward.
    return _db.transaction(() async {
      final row = await _db.levelProgressById(level.id);
      final previous = row == null ? null : _toProgress(row);
      final reward = _rules.rewardFor(misses: misses, previous: previous);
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

  static LevelProgress _toProgress(LevelProgressRow row) => LevelProgress(
    levelId: row.levelId,
    bestStars: row.bestStars,
    completions: row.completions,
    bestTime: row.bestTimeMs == null
        ? null
        : Duration(milliseconds: row.bestTimeMs!),
  );
}
