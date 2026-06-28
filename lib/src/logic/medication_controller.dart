import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/app_failure.dart';
import '../core/app_logger.dart';
import '../data/medication_repository.dart';
import '../models/medication.dart';
import '../models/medication_log.dart';
import '../models/medication_schedule_revision.dart';
import '../models/repository_snapshot.dart';
import '../models/schedule_recommendation.dart';
import '../models/scheduled_dose.dart';
import '../services/notification_service.dart';
import '../services/prediction_service.dart';

class MedicationController extends ChangeNotifier {
  factory MedicationController({
    required MedicationRepositoryBase repository,
    required NotificationServiceBase notificationService,
    PredictionService predictionService = const PredictionService(),
    DateTime Function()? clock,
  }) {
    return MedicationController._(
      repository,
      notificationService,
      predictionService,
      clock ?? DateTime.now,
    );
  }

  MedicationController._(
    this._repository,
    this._notificationService,
    this._predictionService,
    this._clock,
  );

  final MedicationRepositoryBase _repository;
  final NotificationServiceBase _notificationService;
  final PredictionService _predictionService;
  final DateTime Function() _clock;

  var _isLoading = true;
  var _isOperating = false;
  var _lastOperationSucceeded = true;
  String? _error;
  String? _message;
  List<Medication> _allMedications = <Medication>[];
  List<MedicationScheduleRevision> _revisions =
      <MedicationScheduleRevision>[];
  List<MedicationLog> _logs = <MedicationLog>[];
  List<ScheduleRecommendation> _recommendations = <ScheduleRecommendation>[];

  bool get isLoading => _isLoading;
  bool get isOperating => _isOperating;
  bool get lastOperationSucceeded => _lastOperationSucceeded;
  String? get error => _error;
  String? get message => _message;
  NotificationHealth get notificationHealth => _notificationService.health;
  String? get notificationStatusMessage => _notificationService.statusMessage;
  String get timezoneName => _notificationService.timezoneName;

  List<Medication> get medications => List<Medication>.unmodifiable(
        _allMedications.where((medication) => !medication.isArchived),
      );
  List<Medication> get archivedMedications => List<Medication>.unmodifiable(
        _allMedications.where((medication) => medication.isArchived),
      );
  List<MedicationLog> get logs => List<MedicationLog>.unmodifiable(_logs);
  List<ScheduleRecommendation> get recommendations =>
      List<ScheduleRecommendation>.unmodifiable(_recommendations);

  List<Medication> get activeMedications => List<Medication>.unmodifiable(
        _allMedications.where(
          (medication) => medication.isActive && !medication.isArchived,
        ),
      );
  int get activeMedicationCount => activeMedications.length;
  int get pausedMedicationCount => _allMedications
      .where((medication) => !medication.isArchived && !medication.isActive)
      .length;
  int get archivedMedicationCount => archivedMedications.length;
  int get completedTodayCount =>
      scheduledDosesForDate(_clock()).where((dose) => dose.isCompleted).length;
  int get pendingTodayCount =>
      scheduledDosesForDate(_clock()).where((dose) => dose.isPending).length;
  int get skippedTodayCount =>
      scheduledDosesForDate(_clock()).where((dose) => dose.isSkipped).length;
  int get totalTodayDoseCount => scheduledDosesForDate(_clock()).length;

  double get todayProgress => progressForDate(_clock());

  int get streakDays {
    var streak = 0;
    final today = _dateOnly(_clock());
    for (var offset = 1; offset <= 365; offset++) {
      final date = today.subtract(Duration(days: offset));
      final doses = scheduledDosesForDate(date);
      if (doses.isEmpty) continue;
      if (!doses.every((dose) => dose.log?.isOnTime ?? false)) break;
      streak++;
    }
    return streak;
  }

  String get levelLabel {
    final streak = streakDays;
    if (streak >= 30) return 'Rutin Ustası';
    if (streak >= 14) return 'Sağlık Elçisi';
    if (streak >= 7) return 'İstikrar Koruyucusu';
    if (streak >= 3) return 'Rutin Koruyucu';
    return 'Yeni Başlangıç';
  }

  bool get hasGoldenBadge => streakDays >= 7;

  ScheduledDose? get nextDose {
    final now = _clock();
    for (var offset = 0; offset <= 31; offset++) {
      final date = now.add(Duration(days: offset));
      final doses = scheduledDosesForDate(date)
          .where((dose) => dose.isPending && dose.scheduledAt.isAfter(now))
          .toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      if (doses.isNotEmpty) return doses.first;
    }
    return null;
  }

  Medication? get nextMedication => nextDose?.medication;
  Duration? get timeUntilNextMedication =>
      nextDose?.scheduledAt.difference(_clock());

  String? consumeMessage() {
    final current = _message;
    _message = null;
    return current;
  }

  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.prepareUserDatabase();
      await _refresh(notify: false);
      await _notificationService.scheduleReminders(activeMedications);
    } catch (error, stackTrace) {
      AppLogger.error('Uygulama başlatılamadı', error, stackTrace);
      _error = _friendlyMessage(error, 'Uygulama verileri hazırlanamadı.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markMedicationTaken(
    Medication medication, {
    DateTime? scheduledAt,
  }) async {
    final dose = scheduledAt == null
        ? nextPendingDoseForMedication(medication, _clock())
        : ScheduledDose(
            medication: medication,
            scheduledAt: scheduledAt,
            log: _logAt(medication, scheduledAt),
          );
    if (dose == null || !dose.isPending) {
      _message = 'Bu ilaç için bekleyen doz bulunmuyor.';
      notifyListeners();
      return;
    }
    await _perform(
      successMessage: '${medication.name} dozu kaydedildi.',
      action: () async {
        await _repository.recordDose(
          medication: medication,
          scheduledAt: dose.scheduledAt,
          recordedAt: _clock(),
        );
        await _notificationService.showTakenFeedback(medication);
        return null;
      },
    );
  }

  Future<void> skipDose(Medication medication, DateTime scheduledAt) async {
    await _perform(
      successMessage: 'Doz atlandı olarak kaydedildi.',
      action: () => _repository.recordDose(
        medication: medication,
        scheduledAt: scheduledAt,
        recordedAt: _clock(),
        status: MedicationLogStatus.skipped,
      ),
    );
  }

  Future<void> undoDose(Medication medication, DateTime scheduledAt) async {
    await _perform(
      successMessage: 'Doz kaydı geri alındı.',
      action: () => _repository.removeDoseRecord(
        medication: medication,
        scheduledAt: scheduledAt,
      ),
    );
  }

  Future<void> addMedication(Medication medication) async {
    await _perform(
      successMessage: '${medication.name} plana eklendi.',
      reschedule: true,
      action: () => _repository.addMedication(medication),
    );
  }

  Future<void> updateMedication(Medication medication) async {
    final now = _clock();
    await _perform(
      successMessage: '${medication.name} güncellendi.',
      reschedule: true,
      action: () => _repository.updateMedication(
        medication.copyWith(updatedAt: now),
        effectiveAt: now,
      ),
    );
  }

  Future<void> setMedicationActive(
    Medication medication, {
    required bool isActive,
  }) async {
    final now = _clock();
    await _perform(
      successMessage: isActive
          ? '${medication.name} plana yeniden alındı.'
          : '${medication.name} duraklatıldı.',
      reschedule: true,
      action: () => _repository.setMedicationActive(
        medication,
        isActive: isActive,
        effectiveAt: now,
      ),
    );
  }

  /// Kullanıcı arayüzündeki silme işlemi geri döndürülebilir arşivlemedir.
  Future<void> deleteMedication(Medication medication) async {
    final now = _clock();
    await _perform(
      successMessage: '${medication.name} arşivlendi.',
      reschedule: true,
      action: () => _repository.archiveMedication(
        medication,
        effectiveAt: now,
      ),
    );
  }

  Future<void> restoreMedication(Medication medication) async {
    final now = _clock();
    await _perform(
      successMessage: '${medication.name} arşivden çıkarıldı.',
      reschedule: true,
      action: () => _repository.restoreMedication(
        medication,
        effectiveAt: now,
      ),
    );
  }

  /// Creates a portable, human-readable backup of all local health data.
  Future<String> exportBackupJson() async {
    final snapshot = await _repository.exportSnapshot();
    return const JsonEncoder.withIndent('  ').convert(snapshot.toJson());
  }

  /// Replaces local health data with a validated portable JSON backup.
  Future<void> importBackupJson(String source) async {
    await _perform(
      successMessage: 'Yedek başarıyla içe aktarıldı.',
      reschedule: true,
      action: () async {
        final snapshot = _decodeBackup(source);
        await _repository.replaceAllData(snapshot);
        return null;
      },
    );
  }

  RepositorySnapshot _decodeBackup(String source) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) {
        throw const AppFailure('Yedek dosyasının biçimi geçersiz.');
      }
      final root = Map<String, Object?>.from(decoded);
      const requiredKeys = <String>{
        'schemaVersion',
        'createdAt',
        'medications',
        'scheduleRevisions',
        'logs',
      };
      if (!root.keys.toSet().containsAll(requiredKeys) ||
          root['medications'] is! List ||
          root['scheduleRevisions'] is! List ||
          root['logs'] is! List) {
        throw const AppFailure('Bu dosya geçerli bir Dozunda yedeği değil.');
      }
      final snapshot = RepositorySnapshot.fromJson(root);
      if (snapshot.schemaVersion < 1 || snapshot.schemaVersion > 4) {
        throw const AppFailure('Bu yedek sürümü desteklenmiyor.');
      }
      if (snapshot.medications.length > 10000 ||
          snapshot.scheduleRevisions.length > 100000 ||
          snapshot.logs.length > 500000) {
        throw const AppFailure('Yedek dosyası güvenli veri sınırlarını aşıyor.');
      }
      final medicationIds = <int>{};
      for (final medication in snapshot.medications) {
        final id = medication.id;
        if (id == null || id <= 0 || !medicationIds.add(id)) {
          throw const AppFailure('Yedekte geçersiz veya yinelenen ilaç kimliği var.');
        }
      }
      for (final revision in snapshot.scheduleRevisions) {
        if (!medicationIds.contains(revision.medication.id)) {
          throw const AppFailure('Yedekte ilaç planı ilişkisi doğrulanamadı.');
        }
      }
      for (final log in snapshot.logs) {
        if (!medicationIds.contains(log.medicationId)) {
          throw const AppFailure('Yedekte doz geçmişi ilişkisi doğrulanamadı.');
        }
      }
      return snapshot;
    } on AppFailure {
      rethrow;
    } on FormatException {
      throw const AppFailure('Yedek dosyası okunabilir bir JSON dosyası değil.');
    } catch (_) {
      throw const AppFailure('Yedek dosyası doğrulanamadı.');
    }
  }

  /// Creates a spreadsheet-compatible dose history export.
  Future<String> exportDoseHistoryCsv() async {
    final snapshot = await _repository.exportSnapshot();
    final medicationById = <int, Medication>{
      for (final medication in snapshot.medications)
        if (medication.id != null) medication.id!: medication,
    };
    final logs = List<MedicationLog>.of(snapshot.logs)
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final buffer = StringBuffer()
      ..writeln(
        'medication_id,medication_name,dose,scheduled_at,taken_at,status,note',
      );
    for (final log in logs) {
      final medication = medicationById[log.medicationId];
      buffer.writeln(<String>[
        log.medicationId.toString(),
        medication?.name ?? '',
        medication?.dose ?? '',
        log.scheduledAt.toUtc().toIso8601String(),
        log.takenAt.toUtc().toIso8601String(),
        log.status.name,
        log.note,
      ].map(_escapeCsv).join(','));
    }
    return buffer.toString();
  }

  String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  Future<void> clearAllHealthData() async {
    await _perform(
      successMessage: 'Tüm ilaç ve doz kayıtları güvenle silindi.',
      reschedule: true,
      action: _repository.clearAllHealthData,
    );
  }

  Future<void> acceptRecommendation(
    ScheduleRecommendation recommendation,
  ) async {
    await updateMedication(
      recommendation.medication.copyWith(
        reminderMinutes: recommendation.suggestedMinutes,
      ),
    );
  }

  List<ScheduledDose> scheduledDosesForDate(DateTime date) {
    final resultByKey = <String, ScheduledDose>{};
    final revisions = _revisions.isEmpty
        ? _allMedications.map(
            (medication) => MedicationScheduleRevision(
              medication: medication,
              effectiveFrom: medication.createdAt,
            ),
          )
        : _revisions;

    for (final revision in revisions) {
      final medication = revision.medication;
      for (final scheduledAt in medication.scheduledMomentsOn(date)) {
        if (!revision.contains(scheduledAt)) continue;
        final key = '${medication.id}:${scheduledAt.toIso8601String()}';
        resultByKey[key] = ScheduledDose(
          medication: medication,
          scheduledAt: scheduledAt,
          log: _logAt(medication, scheduledAt),
        );
      }
    }
    final result = resultByKey.values.toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return result;
  }

  List<ScheduledDose> scheduledDosesForMedicationOn(
    Medication medication,
    DateTime date,
  ) {
    final id = medication.id;
    if (id == null) return const <ScheduledDose>[];
    return scheduledDosesForDate(date)
        .where((dose) => dose.medication.id == id)
        .toList(growable: false);
  }

  ScheduledDose? nextPendingDoseForMedication(
    Medication medication,
    DateTime date,
  ) {
    final now = _clock();
    final doses = scheduledDosesForMedicationOn(medication, date)
        .where((dose) => dose.isPending)
        .toList();
    if (doses.isEmpty) return null;
    final due = doses.where((dose) => !dose.scheduledAt.isAfter(now)).toList()
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    if (due.isNotEmpty) return due.first;
    doses.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return doses.first;
  }

  bool isTakenToday(Medication medication) {
    final doses = scheduledDosesForMedicationOn(medication, _clock());
    return doses.isNotEmpty && doses.every((dose) => dose.isCompleted);
  }

  MedicationLog? todayLogFor(Medication medication) {
    final logs = scheduledDosesForMedicationOn(medication, _clock())
        .map((dose) => dose.log)
        .whereType<MedicationLog>()
        .where((log) => log.isTaken)
        .toList()
      ..sort((a, b) => b.takenAt.compareTo(a.takenAt));
    return logs.isEmpty ? null : logs.first;
  }

  bool isTakenOnDate(Medication medication, DateTime date) {
    final doses = scheduledDosesForMedicationOn(medication, date);
    return doses.isNotEmpty && doses.every((dose) => dose.isCompleted);
  }

  MedicationLog? logForDate(Medication medication, DateTime date) {
    final doses = scheduledDosesForMedicationOn(medication, date);
    for (final dose in doses) {
      if (dose.log != null) return dose.log;
    }
    return null;
  }

  int completedCountForDate(DateTime date) =>
      scheduledDosesForDate(date).where((dose) => dose.isCompleted).length;

  int pendingCountForDate(DateTime date) =>
      scheduledDosesForDate(date).where((dose) => dose.isPending).length;

  double progressForDate(DateTime date) {
    final doses = scheduledDosesForDate(date);
    if (doses.isEmpty) return 0;
    return doses.where((dose) => dose.isCompleted).length / doses.length;
  }

  List<double> weeklyAdherence() {
    final now = _clock();
    return List<double>.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return progressForDate(date);
    });
  }

  List<MedicationLog> logsFor(Medication medication) {
    final id = medication.id;
    if (id == null) return const <MedicationLog>[];
    final result = _logs.where((log) => log.medicationId == id).toList()
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    return result;
  }

  MedicationLog? _logAt(Medication medication, DateTime scheduledAt) {
    final id = medication.id;
    if (id == null) return null;
    for (final log in _logs) {
      if (log.medicationId == id &&
          log.scheduledAt.isAtSameMomentAs(scheduledAt)) {
        return log;
      }
    }
    return null;
  }

  Future<void> _perform({
    required Future<Object?> Function() action,
    required String successMessage,
    bool reschedule = false,
  }) async {
    if (_isOperating) return;
    _isOperating = true;
    _lastOperationSucceeded = false;
    _message = null;
    notifyListeners();
    try {
      await action();
      await _refresh(notify: false);
      if (reschedule) {
        await _notificationService.scheduleReminders(activeMedications);
      }
      _lastOperationSucceeded = true;
      _message = successMessage;
    } catch (error, stackTrace) {
      AppLogger.error('İşlem başarısız', error, stackTrace);
      _message = _friendlyMessage(error, 'İşlem tamamlanamadı.');
    } finally {
      _isOperating = false;
      notifyListeners();
    }
  }

  Future<void> _refresh({bool notify = true}) async {
    final since = _dateOnly(_clock()).subtract(const Duration(days: 370));
    _allMedications = await _repository.fetchMedications();
    _revisions = await _repository.fetchScheduleRevisions(since: since);
    _logs = await _repository.fetchLogs(since: since);
    _recommendations = activeMedications
        .map(
          (medication) =>
              _predictionService.recommendationFor(medication, _logs),
        )
        .whereType<ScheduleRecommendation>()
        .toList();
    if (notify) notifyListeners();
  }

  String _friendlyMessage(Object error, String fallback) {
    if (error is AppFailure) return error.userMessage;
    return fallback;
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
