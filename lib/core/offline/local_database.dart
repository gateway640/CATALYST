import 'package:drift/drift.dart';

part 'local_database.g.dart';

/// Local offline queue for classroom attendance and OMR scan captures.
/// Synced automatically when connectivity returns (Phase 3 / Phase 6).
class OfflineSyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get entityType => text()(); // 'attendance' | 'omr_scan'
  TextColumn get payloadJson => text()();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))(); // pending | synced | conflict
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [OfflineSyncQueue])
class CatalystLocalDb extends _$CatalystLocalDb {
  CatalystLocalDb(super.e);

  @override
  int get schemaVersion => 1;
}
