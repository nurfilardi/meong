import 'package:drift/drift.dart';

MigrationStrategy createMigrationStrategy(
  Future<void> Function(Migrator migrator) addAlbumOwner,
) {
  return MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await addAlbumOwner(migrator);
    },
  );
}
