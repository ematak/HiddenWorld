import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../economy/domain/currency.dart';
import '../../economy/domain/ledger_reason.dart';
import '../domain/treasure_road.dart';

/// The saved place on the treasure road, and its chests.
abstract interface class TreasureRoadRepository {
  /// Where the player is, updated live.
  Stream<RoadState> watch();

  /// One finished level: one step further.
  Future<void> advance();

  /// A level given up: back to the last chest reached.
  Future<void> fall();

  /// Opens the first chest reached and not yet opened, pays what it holds
  /// and returns it; null when none is ready.
  Future<ChestReward?> openNext({required DateTime at});
}

/// Keeps the place in the settings table (no schema change) and pays chests
/// into the ledger, each chest once: a chest's ledger rows are its proof.
class DriftTreasureRoadRepository implements TreasureRoadRepository {
  DriftTreasureRoadRepository(this._db);

  final AppDatabase _db;

  /// Storage keys; never rename, or players lose their place.
  static const String _roundKey = 'road_round';
  static const String _stepKey = 'road_step';
  static const String _openedKey = 'road_opened';

  static RoadState _read(Map<String, String> stored) => RoadState(
    round: int.tryParse(stored[_roundKey] ?? '') ?? 0,
    step: (int.tryParse(stored[_stepKey] ?? '') ?? 0).clamp(
      0,
      TreasureRoad.length,
    ),
    opened: {
      for (final part in (stored[_openedKey] ?? '').split(','))
        ?int.tryParse(part),
    },
  );

  Future<void> _write(RoadState state) async {
    await _db.writeSetting(_roundKey, '${state.round}');
    await _db.writeSetting(_stepKey, '${state.step}');
    await _db.writeSetting(
      _openedKey,
      (state.opened.toList()..sort()).join(','),
    );
  }

  Future<void> _change(RoadState Function(RoadState) change) =>
      _db.transaction(() async {
        final state = _read(await _db.readSettings());
        final next = change(state);
        if (next != state) await _write(next);
      });

  @override
  Stream<RoadState> watch() => _db.watchSettings().map(_read).distinct();

  @override
  Future<void> advance() => _change((s) => s.advanced());

  @override
  Future<void> fall() => _change((s) => s.fallen());

  @override
  Future<ChestReward?> openNext({required DateTime at}) =>
      _db.transaction(() async {
        final state = _read(await _db.readSettings());
        final ready = state.ready;
        if (ready.isEmpty) return null;
        final chest = ready.first;
        final reward = TreasureRoad.rewardFor(state.round, chest);
        final ref = 'road:${state.round}#$chest';
        if (!await _db.ledgerEntryExists(LedgerReason.roadChest, ref)) {
          for (final (currency, amount) in [
            (Currency.gold, reward.gold),
            (Currency.hint, reward.hints),
          ]) {
            if (amount <= 0) continue;
            await _db
                .into(_db.currencyLedgerTable)
                .insert(
                  CurrencyLedgerTableCompanion.insert(
                    currency: currency,
                    amount: amount,
                    reason: LedgerReason.roadChest,
                    referenceId: Value(ref),
                    createdAt: at,
                  ),
                );
          }
        }
        await _write(state.openedChest(chest));
        return reward;
      });
}
