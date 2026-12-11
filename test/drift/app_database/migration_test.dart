import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/database/app_database.dart';

import 'generated/schema.dart';

/// Guards players' saves across app updates.
///
/// `drift_schemas/` holds a snapshot of every released schema version. When
/// the schema changes, bump `schemaVersion`, run
/// `dart run drift_dev make-migrations` and add a test here that upgrades
/// each old version to the new one (drift generates the starting point).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('the database schema matches the latest snapshot', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());

    // Fails if a table was changed without saving a new snapshot.
    await verifier.migrateAndValidate(db, 1);
    await db.close();
  });
}
