import 'dart:collection';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db_opener.dart';

part 'local_database.g.dart';

final catalystLocalDbProvider = Provider<CatalystLocalDb?>((ref) => null);

/// Cross-platform offline queue store backed by Drift SQLite on mobile/desktop
/// and an in-memory queue fallback on Web.
final offlineQueueProvider = Provider<OfflineQueueStore>((ref) {
  return OfflineQueueStore(ref.watch(catalystLocalDbProvider));
});

final pendingOfflineCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(offlineQueueProvider).pendingCount();
});

class QueuedMutation {
  const QueuedMutation({
    required this.id,
    required this.idempotencyKey,
    required this.entityType,
    required this.payloadJson,
    required this.createdAt,
  });

  final int id;
  final String idempotencyKey;
  final String entityType;
  final String payloadJson;
  final DateTime createdAt;
}

class OfflineQueueStore {
  OfflineQueueStore(this._db);

  final CatalystLocalDb? _db;
  final LinkedHashMap<String, QueuedMutation> _webFallback = LinkedHashMap();
  int _nextWebId = 1;

  Future<void> enqueue({
    required String idempotencyKey,
    required String entityType,
    required String payloadJson,
  }) async {
    final db = _db;
    if (db != null) {
      await db.queueOfflineMutation(
        idempotencyKey: idempotencyKey,
        entityType: entityType,
        payloadJson: payloadJson,
      );
      return;
    }
    _webFallback[idempotencyKey] = QueuedMutation(
      id: _nextWebId++,
      idempotencyKey: idempotencyKey,
      entityType: entityType,
      payloadJson: payloadJson,
      createdAt: DateTime.now(),
    );
  }

  Future<List<QueuedMutation>> getPending() async {
    final db = _db;
    if (db != null) {
      final rows = await db.getPendingQueue();
      return rows
          .map(
            (r) => QueuedMutation(
              id: r.id,
              idempotencyKey: r.idempotencyKey,
              entityType: r.entityType,
              payloadJson: r.payloadJson,
              createdAt: r.createdAt,
            ),
          )
          .toList();
    }
    return _webFallback.values.toList();
  }

  Future<void> markSynced(QueuedMutation item) async {
    final db = _db;
    if (db != null) {
      await db.markQueueItemProcessed(item.id);
      return;
    }
    _webFallback.remove(item.idempotencyKey);
  }

  Future<int> pendingCount() async {
    final items = await getPending();
    return items.length;
  }
}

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

  static Future<CatalystLocalDb?> openIfSupported() async {
    final executor = await openPlatformDatabase();
    if (executor == null) return null;
    return CatalystLocalDb(executor);
  }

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
