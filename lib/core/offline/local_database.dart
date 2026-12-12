import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'local_database.g.dart';

final catalystLocalDbProvider = Provider<CatalystLocalDb?>((ref) => null);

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

  Future<void> queueOfflineMutation({
    required String idempotencyKey,
    required String entityType,
    required String payloadJson,
  }) async {
    await into(offlineSyncQueue).insertOnConflictUpdate(
      OfflineSyncQueueCompanion.insert(
        idempotencyKey: idempotencyKey,
        entityType: entityType,
        payloadJson: payloadJson,
      ),
    );
  }

  Future<List<OfflineSyncQueueData>> getPendingQueue() {
    return (select(offlineSyncQueue)
          ..where((t) => t.status.equals('pending'))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<void> markQueueItemProcessed(int id) async {
    await (update(offlineSyncQueue)..where((t) => t.id.equals(id)))
        .write(const OfflineSyncQueueCompanion(status: Value('synced')));
  }
}
