import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/database/app_database.dart';
import 'package:hidden_world/features/economy/domain/currency.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

/// Guards players' saves across app updates.
///
/// `drift_schemas/` holds a snapshot of every released schema version. When
/// the schema changes, bump `schemaVersion`, run
/// `dart run drift_dev make-migrations` and add a test here that upgrades
/// each old version to the new one with real data in it.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('the database schema matches the latest snapshot', () async {
    final schema = await verifier.schemaAt(3);
    final db = AppDatabase(schema.newConnection());

    // Fails if a table was changed without saving a new snapshot.
    await verifier.migrateAndValidate(db, 3);
    await db.close();
  });

  test('v1 -> v2 keeps progress and gold, and adds settings', () async {
    // Seconds since epoch: drift's default date storage.
    const day = 1767268800;

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.levelProgress,
            const v1.LevelProgressData(
              levelId: 'w01_l01',
              worldId: 'world_01',
              bestStars: 2,
              bestTimeMs: 61000,
              completions: 3,
              firstCompletedAt: day,
              lastCompletedAt: day,
            ),
          )
          ..insert(
            oldDb.currencyLedger,
            const v1.CurrencyLedgerData(
              id: 1,
              currency: 'gold',
              amount: 40,
              reason: 'level_reward',
              referenceId: 'w01_l01',
              createdAt: day,
            ),
          );
      },
      validateItems: (newDb) async {
        final progress = await newDb.select(newDb.levelProgress).get();
        expect(progress.single.bestStars, 2);
        expect(progress.single.completions, 3);
        final ledger = await newDb.select(newDb.currencyLedger).get();
        expect(ledger.single.amount, 40);
        expect(await newDb.select(newDb.appSettings).get(), isEmpty);
      },
    );
  });

  test('v2 -> v3 keeps progress and adds an empty score', () async {
    const day = 1767268800;

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.levelProgress,
          const v2.LevelProgressData(
            levelId: 's01_r1',
            worldId: 'scenes',
            bestStars: 3,
            bestTimeMs: 42000,
            completions: 1,
            firstCompletedAt: day,
            lastCompletedAt: day,
          ),
        );
      },
      validateItems: (newDb) async {
        final progress = await newDb.select(newDb.levelProgress).get();
        expect(progress.single.bestStars, 3);
        expect(progress.single.bestTimeMs, 42000);
        expect(progress.single.bestScore, isNull);
      },
    );
  });

  test('an upgraded save reads correctly through the app', () async {
    final schema = await verifier.schemaAt(1);
    final oldDb = v1.DatabaseAtV1(schema.newConnection());
    await oldDb
        .into(oldDb.currencyLedger)
        .insert(
          const v1.CurrencyLedgerCompanion(
            currency: Value('gold'),
            amount: Value(25),
            reason: Value('level_reward'),
            createdAt: Value(1767268800),
          ),
        );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    expect(await db.balanceOf(Currency.gold), 25);
    await db.writeSetting('sound', 'false');
    expect(await db.watchSettings().first, {'sound': 'false'});
    await db.close();
  });
}
