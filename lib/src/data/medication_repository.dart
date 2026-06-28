import 'package:sqflite_sqlcipher/sqflite.dart';

import '../core/app_failure.dart';
import '../models/medication.dart';
import '../models/medication_log.dart';
import '../models/medication_schedule_revision.dart';
import '../models/repository_snapshot.dart';
import 'app_database.dart';


abstract interface class MedicationRepositoryBase {
  Future<void> prepareUserDatabase();
  Future<List<Medication>> fetchMedications();
  Future<List<MedicationScheduleRevision>> fetchScheduleRevisions({
    DateTime? since,
    DateTime? until,
  });
  Future<List<MedicationLog>> fetchLogs({DateTime? since, DateTime? until});
  Future<Medication> addMedication(Medication medication);
  Future<void> updateMedication(Medication medication, {DateTime? effectiveAt});
  Future<void> setMedicationActive(
    Medication medication, {
    required bool isActive,
    required DateTime effectiveAt,
  });
  Future<void> archiveMedication(
    Medication medication, {
    required DateTime effectiveAt,
  });
  Future<void> restoreMedication(
    Medication medication, {
    required DateTime effectiveAt,
  });
  Future<MedicationLog> recordDose({
    required Medication medication,
    required DateTime scheduledAt,
    required DateTime recordedAt,
    MedicationLogStatus status = MedicationLogStatus.taken,
    String note = '',
  });
  Future<void> removeDoseRecord({
    required Medication medication,
    required DateTime scheduledAt,
  });
  Future<void> clearAllHealthData();
  Future<RepositorySnapshot> exportSnapshot();
  Future<void> replaceAllData(RepositorySnapshot snapshot);
  Future<Map<String, Object?>> databaseHealth();
}

class MedicationRepository implements MedicationRepositoryBase {
  MedicationRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> prepareUserDatabase() async {
    final db = await _database.database;
    final result = await db.rawQuery('PRAGMA quick_check');
    final isHealthy = result.isNotEmpty && result.first.values.first == 'ok';
    if (!isHealthy) {
      throw const AppFailure('Veri bütünlüğü kontrolü başarısız oldu.');
    }
    await _removeUntouchedDemoData(db);
  }

  @override
  Future<List<Medication>> fetchMedications() async {
    final db = await _database.database;
    final rows = await db.query(
      'medications',
      orderBy:
          'isArchived ASC, isActive DESC, reminderMinutes ASC, name COLLATE NOCASE ASC',
    );
    return rows.map(Medication.fromMap).toList(growable: false);
  }

  @override
  Future<List<MedicationScheduleRevision>> fetchScheduleRevisions({
    DateTime? since,
    DateTime? until,
  }) async {
    final db = await _database.database;
    final clauses = <String>[];
    final args = <Object>[];
    if (since != null) {
      clauses.add('(effectiveUntil IS NULL OR effectiveUntil >= ?)');
      args.add(since.toIso8601String());
    }
    if (until != null) {
      clauses.add('effectiveFrom < ?');
      args.add(until.toIso8601String());
    }
    final rows = await db.query(
      'medication_schedule_revisions',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'effectiveFrom ASC, id ASC',
    );
    return rows
        .map(MedicationScheduleRevision.fromMap)
        .toList(growable: false);
  }

  @override
  Future<List<MedicationLog>> fetchLogs({DateTime? since, DateTime? until}) async {
    final db = await _database.database;
    final clauses = <String>[];
    final args = <Object>[];
    if (since != null) {
      clauses.add('scheduledAt >= ?');
      args.add(since.toIso8601String());
    }
    if (until != null) {
      clauses.add('scheduledAt < ?');
      args.add(until.toIso8601String());
    }
    final rows = await db.query(
      'logs',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'scheduledAt DESC',
    );
    return rows.map(MedicationLog.fromMap).toList(growable: false);
  }

  @override
  Future<Medication> addMedication(Medication medication) async {
    final db = await _database.database;
    return db.transaction((transaction) async {
      final values = Map<String, Object?>.from(medication.toMap())..remove('id');
      final id = await transaction.insert('medications', values);
      final persisted = medication.copyWith(id: id);
      await _insertRevision(
        transaction,
        MedicationScheduleRevision(
          medication: persisted,
          effectiveFrom: persisted.createdAt,
        ),
      );
      return persisted;
    });
  }

  @override
  Future<void> updateMedication(
    Medication medication, {
    DateTime? effectiveAt,
  }) async {
    final id = medication.id;
    if (id == null) throw const AppFailure('Kaydedilmemiş ilaç güncellenemez.');
    final db = await _database.database;
    await db.transaction((transaction) async {
      await _updateMedicationRow(transaction, medication);
      await _replaceOpenRevision(
        transaction,
        medication,
        effectiveAt ?? DateTime.now(),
      );
    });
  }

  @override
  Future<void> setMedicationActive(
    Medication medication, {
    required bool isActive,
    required DateTime effectiveAt,
  }) async {
    if (medication.isArchived) {
      throw const AppFailure('Arşivlenmiş ilaç doğrudan etkinleştirilemez.');
    }
    await updateMedication(
      medication.copyWith(isActive: isActive, updatedAt: effectiveAt),
      effectiveAt: effectiveAt,
    );
  }

  @override
  Future<void> archiveMedication(
    Medication medication, {
    required DateTime effectiveAt,
  }) async {
    final archived = medication.copyWith(
      isActive: false,
      isArchived: true,
      updatedAt: effectiveAt,
    );
    await updateMedication(archived, effectiveAt: effectiveAt);
  }

  @override
  Future<void> restoreMedication(
    Medication medication, {
    required DateTime effectiveAt,
  }) async {
    final restored = medication.copyWith(
      isActive: false,
      isArchived: false,
      updatedAt: effectiveAt,
    );
    await updateMedication(restored, effectiveAt: effectiveAt);
  }

  @override
  Future<MedicationLog> recordDose({
    required Medication medication,
    required DateTime scheduledAt,
    required DateTime recordedAt,
    MedicationLogStatus status = MedicationLogStatus.taken,
    String note = '',
  }) async {
    final id = medication.id;
    if (id == null) throw const AppFailure('İlaç önce kaydedilmelidir.');
    final db = await _database.database;
    final log = MedicationLog(
      medicationId: id,
      scheduledAt: scheduledAt,
      takenAt: recordedAt,
      status: status,
      note: note,
    );
    final values = Map<String, Object?>.from(log.toMap())..remove('id');
    await db.insert('logs', values, conflictAlgorithm: ConflictAlgorithm.replace);
    final rows = await db.query(
      'logs',
      where: 'medicationId = ? AND scheduledAt = ?',
      whereArgs: <Object>[id, scheduledAt.toIso8601String()],
      limit: 1,
    );
    if (rows.isEmpty) throw const AppFailure('Doz kaydı doğrulanamadı.');
    return MedicationLog.fromMap(rows.first);
  }

  @override
  Future<void> removeDoseRecord({
    required Medication medication,
    required DateTime scheduledAt,
  }) async {
    final id = medication.id;
    if (id == null) return;
    final db = await _database.database;
    await db.delete(
      'logs',
      where: 'medicationId = ? AND scheduledAt = ?',
      whereArgs: <Object>[id, scheduledAt.toIso8601String()],
    );
  }

  @override
  Future<void> clearAllHealthData() async {
    final db = await _database.database;
    await db.transaction((transaction) async {
      await transaction.delete('logs');
      await transaction.delete('medication_schedule_revisions');
      await transaction.delete('medications');
      await transaction.delete(
        'sqlite_sequence',
        where: 'name IN (?, ?, ?)',
        whereArgs: const <String>[
          'logs',
          'medication_schedule_revisions',
          'medications',
        ],
      );
    });
    await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
    await db.execute('VACUUM');
  }


  @override
  Future<RepositorySnapshot> exportSnapshot() async {
    return RepositorySnapshot(
      schemaVersion: 4,
      createdAt: DateTime.now().toUtc(),
      medications: await fetchMedications(),
      scheduleRevisions: await fetchScheduleRevisions(),
      logs: await fetchLogs(),
    );
  }

  @override
  Future<void> replaceAllData(RepositorySnapshot snapshot) async {
    if (snapshot.schemaVersion > 4) {
      throw const AppFailure(
        'Bu yedek daha yeni bir Dozunda sürümüyle oluşturulmuş.',
      );
    }
    final db = await _database.database;
    await db.transaction((transaction) async {
      await transaction.delete('logs');
      await transaction.delete('medication_schedule_revisions');
      await transaction.delete('medications');

      for (final medication in snapshot.medications) {
        await transaction.insert(
          'medications',
          medication.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final revision in snapshot.scheduleRevisions) {
        await transaction.insert(
          'medication_schedule_revisions',
          revision.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final log in snapshot.logs) {
        await transaction.insert(
          'logs',
          log.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      final violations = await transaction.rawQuery('PRAGMA foreign_key_check');
      if (violations.isNotEmpty) {
        throw const AppFailure(
          'Yedek içindeki veri ilişkileri doğrulanamadı.',
        );
      }
    });
    await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
  }

  @override
  Future<Map<String, Object?>> databaseHealth() async {
    final db = await _database.database;
    final quickCheck = await db.rawQuery('PRAGMA quick_check');
    final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');
    final secureDelete = await db.rawQuery('PRAGMA secure_delete');
    final cipherMemory = await db.rawQuery('PRAGMA cipher_memory_security');
    final journalMode = await db.rawQuery('PRAGMA journal_mode');
    return <String, Object?>{
      'quickCheck': quickCheck.isEmpty ? 'unknown' : quickCheck.first.values.first,
      'foreignKeys': foreignKeys.isEmpty ? null : foreignKeys.first.values.first,
      'secureDelete': secureDelete.isEmpty ? null : secureDelete.first.values.first,
      'cipherMemorySecurity':
          cipherMemory.isEmpty ? null : cipherMemory.first.values.first,
      'journalMode': journalMode.isEmpty ? null : journalMode.first.values.first,
    };
  }

  Future<void> _updateMedicationRow(
    Transaction transaction,
    Medication medication,
  ) async {
    final id = medication.id!;
    final values = Map<String, Object?>.from(medication.toMap())..remove('id');
    final changed = await transaction.update(
      'medications',
      values,
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
    if (changed != 1) throw const AppFailure('İlaç kaydı bulunamadı.');
  }

  Future<void> _replaceOpenRevision(
    Transaction transaction,
    Medication medication,
    DateTime effectiveAt,
  ) async {
    final id = medication.id!;
    final currentRows = await transaction.query(
      'medication_schedule_revisions',
      columns: const <String>['id', 'effectiveFrom'],
      where: 'medicationId = ? AND effectiveUntil IS NULL',
      whereArgs: <Object>[id],
      orderBy: 'effectiveFrom DESC',
      limit: 1,
    );

    var boundary = effectiveAt;
    if (currentRows.isNotEmpty) {
      final currentStart =
          DateTime.tryParse(currentRows.first['effectiveFrom']! as String);
      if (currentStart != null && !boundary.isAfter(currentStart)) {
        boundary = currentStart.add(const Duration(microseconds: 1));
      }
      await transaction.update(
        'medication_schedule_revisions',
        <String, Object?>{'effectiveUntil': boundary.toIso8601String()},
        where: 'id = ?',
        whereArgs: <Object>[currentRows.first['id']!],
      );
    }

    await _insertRevision(
      transaction,
      MedicationScheduleRevision(
        medication: medication,
        effectiveFrom: boundary,
      ),
    );
  }

  Future<void> _insertRevision(
    Transaction transaction,
    MedicationScheduleRevision revision,
  ) async {
    final values = Map<String, Object?>.from(revision.toMap())..remove('id');
    await transaction.insert('medication_schedule_revisions', values);
  }

  Future<void> _removeUntouchedDemoData(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM medications'),
    );
    if (count != 3) return;
    final rows = await db.query('medications');
    final names = rows.map((row) => row['name']).toSet();
    const demoNames = <String>{'Tansiyon ilacı', 'Vitamin D', 'Gece şurubu'};
    if (!names.containsAll(demoNames)) return;
    final logCount =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM logs')) ?? 0;
    if (logCount != 24) return;
    await db.transaction((transaction) async {
      await transaction.delete('logs');
      await transaction.delete('medication_schedule_revisions');
      await transaction.delete('medications');
    });
  }
}
