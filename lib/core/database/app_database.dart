import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/economy/domain/currency.dart';
import '../../features/settings/domain/app_settings.dart';
import 'app_database.steps.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The player's local save: progress and currency.
///
/// Changing a table means bumping [schemaVersion], running
/// `dart run drift_dev make-migrations` and writing the step in
/// [migration]; the generated tests then prove old saves upgrade safely.
@DriftDatabase(
  tables: [LevelProgressTable, CurrencyLedgerTable, AppSettingsTable],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database file.
  factory AppDatabase.device() =>
      AppDatabase(driftDatabase(name: 'hidden_world'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // v2: player settings.
      from1To2: (m, schema) => m.createTable(schema.appSettings),
      // v3: each level's points.
      from2To3: (m, schema) =>
          m.addColumn(schema.levelProgress, schema.levelProgress.bestScore),
      // v4: the drawn scenes made way for the historical places. Their
      // records go; gold, hints and everything else stay, and the game
      // tells the player once ([SettingKeys.returning]).
      from3To4: (m, schema) async {
        final removed = await customUpdate(
          "DELETE FROM level_progress WHERE world_id <> 'history'",
          updateKind: UpdateKind.delete,
        );
        if (removed == 0) return;
        await customStatement(
          'INSERT OR REPLACE INTO app_settings (key, value) '
          "VALUES ('${SettingKeys.returning}', 'true')",
        );
      },
    ),
  );

  /// All saved level records, updated live.
  Stream<List<LevelProgressRow>> watchLevelProgress() =>
      select(levelProgressTable).watch();

  /// The most points any level has scored; null when none has.
  Future<int?> bestScoreEver() {
    final best = levelProgressTable.bestScore.max();
    return (selectOnly(
      levelProgressTable,
    )..addColumns([best])).map((row) => row.read(best)).getSingle();
  }

  Future<LevelProgressRow?> levelProgressById(String levelId) => (select(
    levelProgressTable,
  )..where((t) => t.levelId.equals(levelId))).getSingleOrNull();

  /// All settings as key/value pairs, updated live.
  Stream<Map<String, String>> watchSettings() =>
      select(appSettingsTable)
          .watch()
          .map((rows) => {for (final row in rows) row.key: row.value});

  /// All settings, read once (e.g. inside a transaction).
  Future<Map<String, String>> readSettings() =>
      select(appSettingsTable)
          .get()
          .then((rows) => {for (final row in rows) row.key: row.value});

  Future<void> writeSetting(String key, String value) =>
      into(appSettingsTable)
          .insertOnConflictUpdate(AppSettingRow(key: key, value: value));

  Future<bool> ledgerEntryExists(String reason, String referenceId) =>
      _ledgerEntry(reason, referenceId).get().then((rows) => rows.isNotEmpty);

  Stream<bool> watchLedgerEntryExists(String reason, String referenceId) =>
      _ledgerEntry(reason, referenceId).watch().map((rows) => rows.isNotEmpty);

  Selectable<CurrencyLedgerRow> _ledgerEntry(String reason, String ref) =>
      select(currencyLedgerTable)
        ..where((t) => t.reason.equals(reason) & t.referenceId.equals(ref))
        ..limit(1);

  /// Current balance of [currency], updated live.
  Stream<int> watchBalance(Currency currency) =>
      _balanceQuery(currency).watchSingle();

  /// Current balance of [currency], read once (e.g. inside a transaction).
  Future<int> balanceOf(Currency currency) =>
      _balanceQuery(currency).getSingle();

  Selectable<int> _balanceQuery(Currency currency) {
    final total = currencyLedgerTable.amount.sum();
    final query = selectOnly(currencyLedgerTable)
      ..addColumns([total])
      ..where(currencyLedgerTable.currency.equalsValue(currency));
    return query.map((row) => row.read(total) ?? 0);
  }
}
