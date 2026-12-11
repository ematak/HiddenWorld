import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/economy/domain/currency.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The player's local save: progress and currency.
///
/// Changing a table means bumping [schemaVersion], running
/// `dart run drift_dev make-migrations` and writing the step in
/// [migration]; the generated tests then prove old saves upgrade safely.
@DriftDatabase(tables: [LevelProgressTable, CurrencyLedgerTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database file.
  factory AppDatabase.device() =>
      AppDatabase(driftDatabase(name: 'hidden_world'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());

  /// All saved level records, updated live.
  Stream<List<LevelProgressRow>> watchLevelProgress() =>
      select(levelProgressTable).watch();

  Future<LevelProgressRow?> levelProgressById(String levelId) => (select(
    levelProgressTable,
  )..where((t) => t.levelId.equals(levelId))).getSingleOrNull();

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
