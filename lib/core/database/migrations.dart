import 'package:drift/drift.dart';

MigrationStrategy createMigrationStrategy() {
  return MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {},
  );
}
