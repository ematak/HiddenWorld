import 'package:drift/drift.dart';

import '../../features/economy/domain/currency.dart';
import '../../features/economy/domain/ledger_reason.dart';

/// One row per completed level. Levels never played have no row.
@DataClassName('LevelProgressRow')
class LevelProgressTable extends Table {
  @override
  String get tableName => 'level_progress';

  TextColumn get levelId => text()();
  TextColumn get worldId => text()();
  // Drift's syntax for a CHECK constraint refers to the column itself; the
  // getter is read by the code generator, never called recursively.
  // ignore: recursive_getters
  IntColumn get bestStars => integer().check(bestStars.isBetweenValues(1, 3))();
  IntColumn get bestTimeMs => integer().nullable()();

  /// Points of the plays (added in schema v3). The game has none any more;
  /// the column stays so that saved games need no migration.
  IntColumn get bestScore => integer().nullable()();
  IntColumn get completions =>
      // ignore: recursive_getters
      integer().check(completions.isBiggerThanValue(0))();
  DateTimeColumn get firstCompletedAt => dateTime()();
  DateTimeColumn get lastCompletedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {levelId};
}

/// Append-only record of every currency change; a balance is the sum of its
/// rows. Keeping history (instead of a single balance number) makes rewards,
/// purchases and refunds auditable and easy to debug.
@DataClassName('CurrencyLedgerRow')
class CurrencyLedgerTable extends Table {
  @override
  String get tableName => 'currency_ledger';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get currency => textEnum<Currency>()();

  /// Positive for income, negative for spending.
  IntColumn get amount => integer()();

  /// Why it changed, e.g. `level_reward`; see [LedgerReason].
  TextColumn get reason => text()();

  /// What it relates to, e.g. the level id of a reward.
  TextColumn get referenceId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Player preferences as key/value text (added in schema v2). A generic
/// table means a new setting never needs a schema migration.
@DataClassName('AppSettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
