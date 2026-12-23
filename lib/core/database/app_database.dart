import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:meong/core/database/migrations.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class FileRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text()();
  TextColumn get name => text()();
  TextColumn get fileName => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get mimeType => text().nullable()();
  TextColumn get category => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('AlbumRow')
class Albums extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Username catbox pemilik album (huruf kecil).
  TextColumn get owner => text().withDefault(const Constant(''))();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get url => text().nullable()();
  TextColumn get fileNames => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [FileRecords, Albums])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => createMigrationStrategy(
    (migrator) => migrator.addColumn(albums, albums.owner),
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'meong',
      native: DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
