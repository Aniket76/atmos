import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

import 'generated/schema.dart';

// Checks the tables in code against the snapshots in drift_schemas/.
//
// After changing a table: bump `schemaVersion`, add the migration step, run
// `dart run drift_dev make-migrations`, then add an upgrade test here for the
// new step (make-migrations writes a template for each step from v2 on).
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  group('AppDatabase schema', () {
    test('has a snapshot for every version up to schemaVersion', () {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      expect(GeneratedHelper.versions, [
        for (var v = 1; v <= db.schemaVersion; v++) v,
      ]);
    });

    test('creates exactly the latest snapshot on a fresh install, so a table '
        'edited in place fails here', () async {
      // Empty database: onCreate builds every table from the current code.
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, db.schemaVersion);
    });
  });
}
