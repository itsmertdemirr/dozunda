import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../core/app_failure.dart';
import '../core/app_logger.dart';
import '../models/medication.dart';
import '../models/medication_log.dart';
import '../models/medication_schedule_revision.dart';
import '../services/security_service.dart';

class AppDatabase {
  AppDatabase(this._securityService);

  static const _version = 4;
  static const _secureName = 'ilac_hatirlatma_secure.db';
  static const _legacyName = 'ilac_hatirlatma.db';

  final SecurityService _securityService;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;

    try {
      final root = await getDatabasesPath();
      final securePath = p.join(root, _secureName);
      final legacyPath = p.join(root, _legacyName);
      final password = await _securityService.databaseKey();

      if (!await databaseExists(securePath) && await databaseExists(legacyPath)) {
        await _migrateLegacyDatabase(
          legacyPath: legacyPath,
          securePath: securePath,
          password: password,
        );
      }

      final opened = await _openSecure(securePath, password);
      final quickCheck = await opened.rawQuery('PRAGMA quick_check');
      final quickCheckValue = quickCheck.isEmpty
          ? ''
          : quickCheck.first.values.first.toString().toLowerCase();
      if (quickCheckValue != 'ok') {
        await opened.close();
        throw AppFailure(
          'Veritabanı bütünlüğü doğrulanamadı. Yedekten geri yüklemeyi deneyin.',
          technicalMessage: 'PRAGMA quick_check returned: $quickCheckValue',
        );
      }

      _database = opened;
      return opened;
    } on AppFailure {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error('Veritabanı açılamadı', error, stackTrace);
      throw AppFailure(
        'Güvenli veri alanı açılamadı. Uygulamayı yeniden başlatmayı deneyin.',
        technicalMessage: 'Database initialization failed: $error',
        cause: error,
      );
    }
  }

  Future<void> close() async {
    final database = _database;
    _database = null;
    if (database != null && database.isOpen) await database.close();
  }


  Future<void> destroy() async {
    await close();
    final root = await getDatabasesPath();
    final securePath = p.join(root, _secureName);
    if (await databaseExists(securePath)) {
      await deleteDatabase(securePath);
    }
    await _deleteSidecarFiles(securePath);
  }

  Future<Database> _openSecure(String path, String password) {
    return openDatabase(
      path,
      password: password,
      version: _version,
      onConfigure: (db) async {
        // SQLCipher's Android driver classifies PRAGMA statements as queries.
        // rawQuery must be used even for assignment-style PRAGMAs.
        await db.rawQuery('PRAGMA foreign_keys = ON');
        await db.rawQuery('PRAGMA secure_delete = ON');
        await db.rawQuery('PRAGMA cipher_memory_security = ON');
        await db.rawQuery('PRAGMA journal_mode = WAL');
      },
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dose TEXT NOT NULL,
        kind TEXT NOT NULL,
        reminderMinutes INTEGER NOT NULL,
        additionalReminderMinutes TEXT NOT NULL DEFAULT '',
        accentValue INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        isArchived INTEGER NOT NULL DEFAULT 0,
        startDate TEXT NOT NULL,
        endDate TEXT,
        weekdaysMask INTEGER NOT NULL DEFAULT 127,
        instructions TEXT NOT NULL DEFAULT '',
        withFood INTEGER NOT NULL DEFAULT 0,
        isCritical INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE medication_schedule_revisions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicationId INTEGER NOT NULL,
        effectiveFrom TEXT NOT NULL,
        effectiveUntil TEXT,
        name TEXT NOT NULL,
        dose TEXT NOT NULL,
        kind TEXT NOT NULL,
        reminderMinutes INTEGER NOT NULL,
        additionalReminderMinutes TEXT NOT NULL DEFAULT '',
        accentValue INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        isArchived INTEGER NOT NULL DEFAULT 0,
        startDate TEXT NOT NULL,
        endDate TEXT,
        weekdaysMask INTEGER NOT NULL DEFAULT 127,
        instructions TEXT NOT NULL DEFAULT '',
        withFood INTEGER NOT NULL DEFAULT 0,
        isCritical INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY(medicationId) REFERENCES medications(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicationId INTEGER NOT NULL,
        scheduledAt TEXT NOT NULL,
        takenAt TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'taken',
        note TEXT NOT NULL DEFAULT '',
        FOREIGN KEY(medicationId) REFERENCES medications(id) ON DELETE CASCADE,
        UNIQUE(medicationId, scheduledAt)
      )
    ''');
    await _createIndexes(db);
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS logs_medication_date '
      'ON logs(medicationId, scheduledAt)',
    );
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS logs_unique_dose '
      'ON logs(medicationId, scheduledAt)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS medications_schedule '
      'ON medications(isArchived, isActive, startDate, endDate)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS schedule_revisions_range '
      'ON medication_schedule_revisions(medicationId, effectiveFrom, effectiveUntil)',
    );
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS schedule_revisions_one_open '
      'ON medication_schedule_revisions(medicationId) '
      'WHERE effectiveUntil IS NULL',
    );
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _safeAlter(db, "ALTER TABLE medications ADD COLUMN additionalReminderMinutes TEXT NOT NULL DEFAULT ''");
      await _safeAlter(db, "ALTER TABLE medications ADD COLUMN startDate TEXT NOT NULL DEFAULT '2024-01-01T00:00:00.000'");
      await _safeAlter(db, 'ALTER TABLE medications ADD COLUMN endDate TEXT');
      await _safeAlter(db, 'ALTER TABLE medications ADD COLUMN weekdaysMask INTEGER NOT NULL DEFAULT 127');
      await _safeAlter(db, "ALTER TABLE medications ADD COLUMN instructions TEXT NOT NULL DEFAULT ''");
      await _safeAlter(db, 'ALTER TABLE medications ADD COLUMN withFood INTEGER NOT NULL DEFAULT 0');
      await _safeAlter(db, 'ALTER TABLE medications ADD COLUMN isCritical INTEGER NOT NULL DEFAULT 0');
      await _safeAlter(db, "ALTER TABLE medications ADD COLUMN createdAt TEXT NOT NULL DEFAULT '2024-01-01T00:00:00.000'");
      await _safeAlter(db, "ALTER TABLE medications ADD COLUMN updatedAt TEXT NOT NULL DEFAULT '2024-01-01T00:00:00.000'");
      await _safeAlter(db, "ALTER TABLE logs ADD COLUMN status TEXT NOT NULL DEFAULT 'taken'");
      await _safeAlter(db, "ALTER TABLE logs ADD COLUMN note TEXT NOT NULL DEFAULT ''");
    }
    if (oldVersion < 4) {
      await _safeAlter(
        db,
        'ALTER TABLE medications ADD COLUMN isArchived INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('''
        CREATE TABLE IF NOT EXISTS medication_schedule_revisions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          medicationId INTEGER NOT NULL,
          effectiveFrom TEXT NOT NULL,
          effectiveUntil TEXT,
          name TEXT NOT NULL,
          dose TEXT NOT NULL,
          kind TEXT NOT NULL,
          reminderMinutes INTEGER NOT NULL,
          additionalReminderMinutes TEXT NOT NULL DEFAULT '',
          accentValue INTEGER NOT NULL,
          isActive INTEGER NOT NULL DEFAULT 1,
          isArchived INTEGER NOT NULL DEFAULT 0,
          startDate TEXT NOT NULL,
          endDate TEXT,
          weekdaysMask INTEGER NOT NULL DEFAULT 127,
          instructions TEXT NOT NULL DEFAULT '',
          withFood INTEGER NOT NULL DEFAULT 0,
          isCritical INTEGER NOT NULL DEFAULT 0,
          FOREIGN KEY(medicationId) REFERENCES medications(id) ON DELETE CASCADE
        )
      ''');
      await db.execute('''
        INSERT INTO medication_schedule_revisions(
          medicationId, effectiveFrom, effectiveUntil,
          name, dose, kind, reminderMinutes, additionalReminderMinutes,
          accentValue, isActive, isArchived, startDate, endDate,
          weekdaysMask, instructions, withFood, isCritical
        )
        SELECT
          id,
          CASE
            WHEN createdAt IS NULL OR createdAt = '' THEN startDate
            ELSE createdAt
          END,
          NULL,
          name, dose, kind, reminderMinutes, additionalReminderMinutes,
          accentValue, isActive, isArchived, startDate, endDate,
          weekdaysMask, instructions, withFood, isCritical
        FROM medications
        WHERE NOT EXISTS (
          SELECT 1 FROM medication_schedule_revisions revision
          WHERE revision.medicationId = medications.id
        )
      ''');
    }
    await _createIndexes(db);
  }

  Future<void> _safeAlter(Database db, String sql) async {
    try {
      await db.execute(sql);
    } catch (error) {
      final message = error.toString().toLowerCase();
      if (!message.contains('duplicate column name')) {
        rethrow;
      }
      AppLogger.warning('Zaten uygulanmış migration adımı atlandı.', error);
    }
  }

  Future<void> _migrateLegacyDatabase({
    required String legacyPath,
    required String securePath,
    required String password,
  }) async {
    Database? legacy;
    Database? secure;
    try {
      legacy = await openDatabase(legacyPath, readOnly: true);
      final legacyMedications = await legacy.query('medications');
      final legacyLogs = await legacy.query('logs');

      secure = await _openSecure(securePath, password);
      await secure.transaction((transaction) async {
        for (final row in legacyMedications) {
          final medication = Medication.fromMap(row);
          final id = await transaction.insert(
            'medications',
            medication.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          final persisted = medication.copyWith(id: medication.id ?? id);
          final revision = MedicationScheduleRevision(
            medication: persisted,
            effectiveFrom: persisted.createdAt.isBefore(persisted.startDate)
                ? persisted.createdAt
                : persisted.startDate,
          );
          final revisionMap = Map<String, Object?>.from(revision.toMap())
            ..remove('id');
          await transaction.insert(
            'medication_schedule_revisions',
            revisionMap,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        for (final row in legacyLogs) {
          final log = MedicationLog.fromMap(row);
          await transaction.insert(
            'logs',
            log.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
      await legacy.close();
      legacy = null;
      await secure.close();
      secure = null;
      await deleteDatabase(legacyPath);
      await _deleteSidecarFiles(legacyPath);
      AppLogger.info('Eski veritabanı güvenli alana taşındı.');
    } catch (error, stackTrace) {
      AppLogger.error('Eski veritabanı taşınamadı', error, stackTrace);
      await secure?.close();
      if (await databaseExists(securePath)) await deleteDatabase(securePath);
      throw AppFailure(
        'Mevcut veriler güvenli alana taşınamadı. Verileriniz korunarak işlem durduruldu.',
        technicalMessage: 'Legacy migration failed: $error',
        cause: error,
      );
    } finally {
      await legacy?.close();
      await secure?.close();
    }
  }

  Future<void> _deleteSidecarFiles(String databasePath) async {
    for (final suffix in const <String>['-wal', '-shm', '-journal']) {
      final file = File('$databasePath$suffix');
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {
          // Ana veritabanı başarıyla taşındı; yan dosya temizliği kritik değildir.
        }
      }
    }
  }
}
