import 'package:dozunda/src/data/medication_repository.dart';
import 'package:dozunda/src/models/medication.dart';
import 'package:dozunda/src/models/medication_log.dart';
import 'package:dozunda/src/models/medication_schedule_revision.dart';
import 'package:dozunda/src/models/repository_snapshot.dart';
import 'package:dozunda/src/presentation/personalization/app_personalization.dart';
import 'package:dozunda/src/services/notification_service.dart';

class FakeMedicationRepository implements MedicationRepositoryBase {
  FakeMedicationRepository({
    List<Medication>? medications,
    List<MedicationLog>? logs,
    List<MedicationScheduleRevision>? revisions,
  })  : medications = medications ?? <Medication>[],
        logs = logs ?? <MedicationLog>[],
        revisions = revisions ?? <MedicationScheduleRevision>[];

  final List<Medication> medications;
  final List<MedicationLog> logs;
  final List<MedicationScheduleRevision> revisions;
  bool prepared = false;
  int nextMedicationId = 100;

  @override
  Future<void> prepareUserDatabase() async => prepared = true;

  @override
  Future<List<Medication>> fetchMedications() async => List.of(medications);

  @override
  Future<List<MedicationLog>> fetchLogs({DateTime? since, DateTime? until}) async {
    return logs.where((item) {
      if (since != null && item.scheduledAt.isBefore(since)) return false;
      if (until != null && !item.scheduledAt.isBefore(until)) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<MedicationScheduleRevision>> fetchScheduleRevisions({
    DateTime? since,
    DateTime? until,
  }) async => List.of(revisions);

  @override
  Future<Medication> addMedication(Medication medication) async {
    final persisted = medication.copyWith(id: medication.id ?? nextMedicationId++);
    medications.add(persisted);
    revisions.add(
      MedicationScheduleRevision(
        medication: persisted,
        effectiveFrom: persisted.createdAt,
      ),
    );
    return persisted;
  }

  @override
  Future<void> updateMedication(Medication medication, {DateTime? effectiveAt}) async {
    final index = medications.indexWhere((item) => item.id == medication.id);
    if (index >= 0) medications[index] = medication;
  }

  @override
  Future<void> setMedicationActive(
    Medication medication, {
    required bool isActive,
    required DateTime effectiveAt,
  }) async => updateMedication(medication.copyWith(isActive: isActive));

  @override
  Future<void> archiveMedication(
    Medication medication, {
    required DateTime effectiveAt,
  }) async => updateMedication(
        medication.copyWith(isActive: false, isArchived: true),
      );

  @override
  Future<void> restoreMedication(
    Medication medication, {
    required DateTime effectiveAt,
  }) async => updateMedication(
        medication.copyWith(isActive: false, isArchived: false),
      );

  @override
  Future<MedicationLog> recordDose({
    required Medication medication,
    required DateTime scheduledAt,
    required DateTime recordedAt,
    MedicationLogStatus status = MedicationLogStatus.taken,
    String note = '',
  }) async {
    logs.removeWhere(
      (item) => item.medicationId == medication.id && item.scheduledAt == scheduledAt,
    );
    final log = MedicationLog(
      id: logs.length + 1,
      medicationId: medication.id!,
      scheduledAt: scheduledAt,
      takenAt: recordedAt,
      status: status,
      note: note,
    );
    logs.add(log);
    return log;
  }

  @override
  Future<void> removeDoseRecord({
    required Medication medication,
    required DateTime scheduledAt,
  }) async {
    logs.removeWhere(
      (item) => item.medicationId == medication.id && item.scheduledAt == scheduledAt,
    );
  }

  @override
  Future<void> clearAllHealthData() async {
    medications.clear();
    revisions.clear();
    logs.clear();
  }

  @override
  Future<RepositorySnapshot> exportSnapshot() async => RepositorySnapshot(
        schemaVersion: 4,
        createdAt: DateTime.utc(2026, 6, 28),
        medications: List.of(medications),
        scheduleRevisions: List.of(revisions),
        logs: List.of(logs),
      );

  @override
  Future<void> replaceAllData(RepositorySnapshot snapshot) async {
    medications
      ..clear()
      ..addAll(snapshot.medications);
    revisions
      ..clear()
      ..addAll(snapshot.scheduleRevisions);
    logs
      ..clear()
      ..addAll(snapshot.logs);
  }

  @override
  Future<Map<String, Object?>> databaseHealth() async => <String, Object?>{
        'quickCheck': 'ok',
        'foreignKeys': 1,
        'secureDelete': 1,
        'cipherMemorySecurity': 1,
        'journalMode': 'wal',
      };
}

class FakeNotificationService implements NotificationServiceBase {
  NotificationHealth currentHealth = NotificationHealth.ready;
  String? currentStatus;
  String currentTimezone = 'Europe/Istanbul';
  bool initialized = false;
  int scheduleCalls = 0;
  int feedbackCalls = 0;
  List<Medication> lastScheduled = <Medication>[];

  @override
  NotificationHealth get health => currentHealth;
  @override
  String? get statusMessage => currentStatus;
  @override
  String get timezoneName => currentTimezone;
  @override
  bool get isReady => initialized;

  @override
  Future<void> initialize({bool requestPermissions = true}) async =>
      initialized = true;

  @override
  Future<void> scheduleReminders(List<Medication> medications) async {
    scheduleCalls++;
    lastScheduled = List.of(medications);
  }

  @override
  Future<void> showTakenFeedback(Medication medication) async {
    feedbackCalls++;
  }
}

class MemoryPersonalizationPreferences implements PersonalizationPreferences {
  MemoryPersonalizationPreferences([Map<String, Object?>? initialValues])
      : _values = Map<String, Object?>.from(
          initialValues ?? const <String, Object?>{},
        );

  final Map<String, Object?> _values;

  @override
  Future<String?> getString(String key) async => _values[key] as String?;

  @override
  Future<bool?> getBool(String key) async => _values[key] as bool?;

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _values[key] = value;
  }

  @override
  Future<void> clear({Set<String>? allowList}) async {
    if (allowList == null) {
      _values.clear();
      return;
    }
    for (final key in allowList) {
      _values.remove(key);
    }
  }
}
