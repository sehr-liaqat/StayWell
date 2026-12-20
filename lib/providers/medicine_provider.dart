import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

enum DoseStatus { upcoming, taken, missed }

class DoseItem {
  final Medicine medicine;
  final DateTime scheduledAt;
  final DoseStatus status;
  final DateTime? takenAt;

  const DoseItem({
    required this.medicine,
    required this.scheduledAt,
    required this.status,
    this.takenAt,
  });
}

class MedicineProvider extends ChangeNotifier {
  static const Duration missedAfter = Duration(minutes: 60);

  final StorageService _storage = StorageService();
  List<Medicine> _medicines = [];
  List<DoseLog> _logs = [];
  String? _userName;
  Timer? _ticker;
  bool _loaded = false;

  List<Medicine> get medicines => List.unmodifiable(_medicines);
  String? get userName => _userName;
  bool get loaded => _loaded;

  Future<void> load() async {
    _medicines = await _storage.loadMedicines();
    _logs = await _storage.loadLogs();
    _userName = await _storage.loadUserName();
    await NotificationService.rescheduleAll(_medicines);
    // Re-evaluate Upcoming / Missed every 30 seconds while the app is open.
    _ticker = Timer.periodic(
        const Duration(seconds: 30), (_) => notifyListeners());
    _loaded = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> setUserName(String name) async {
    _userName = name.trim();
    await _storage.saveUserName(_userName!);
    notifyListeners();
  }

  Future<void> addMedicine({
    required String name,
    required String dose,
    required int hour,
    required int minute,
    required List<int> days,
    required String note,
  }) async {
    var base = (DateTime.now().millisecondsSinceEpoch ~/ 1000) % 90000000 + 1;
    while (_medicines.any((m) => m.notifBase == base)) {
      base++;
    }
    final m = Medicine(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      notifBase: base,
      name: name,
      dose: dose,
      hour: hour,
      minute: minute,
      days: days,
      note: note,
      createdAt: DateTime.now(),
    );
    _medicines.add(m);
    await _storage.saveMedicines(_medicines);
    await NotificationService.schedule(m);
    notifyListeners();
  }

  Future<void> updateMedicine(Medicine updated) async {
    final i = _medicines.indexWhere((m) => m.id == updated.id);
    if (i < 0) return;
    await NotificationService.cancel(_medicines[i]);
    _medicines[i] = updated;
    await _storage.saveMedicines(_medicines);
    await NotificationService.schedule(updated);
    notifyListeners();
  }

  Future<void> deleteMedicine(String id) async {
    final i = _medicines.indexWhere((m) => m.id == id);
    if (i < 0) return;
    await NotificationService.cancel(_medicines[i]);
    _medicines.removeAt(i);
    _logs.removeWhere((l) => l.medicineId == id);
    await _storage.saveMedicines(_medicines);
    await _storage.saveLogs(_logs);
    notifyListeners();
  }

  Future<void> markTaken(Medicine m, DateTime day) async {
    if (_logFor(m.id, day) != null) return;
    _logs.add(DoseLog(
      medicineId: m.id,
      dateKey: DoseLog.keyFor(day),
      takenAt: DateTime.now(),
    ));
    await _storage.saveLogs(_logs);
    notifyListeners();
  }

  DoseLog? _logFor(String medicineId, DateTime day) {
    final key = DoseLog.keyFor(day);
    for (final l in _logs) {
      if (l.medicineId == medicineId && l.dateKey == key) return l;
    }
    return null;
  }

  /// All doses scheduled for [day], sorted by time, with their status.
  List<DoseItem> dosesForDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final now = DateTime.now();
    final items = <DoseItem>[];

    for (final m in _medicines) {
      if (!m.days.contains(d.weekday)) continue;
      final scheduled = DateTime(d.year, d.month, d.day, m.hour, m.minute);
      final log = _logFor(m.id, d);

      // A dose whose time was already over before the medicine was added
      // is not counted as missed.
      if (log == null && scheduled.isBefore(m.createdAt)) continue;

      DoseStatus status;
      if (log != null) {
        status = DoseStatus.taken;
      } else if (now.isAfter(scheduled.add(missedAfter))) {
        status = DoseStatus.missed;
      } else {
        status = DoseStatus.upcoming;
      }

      items.add(DoseItem(
        medicine: m,
        scheduledAt: scheduled,
        status: status,
        takenAt: log?.takenAt,
      ));
    }

    items.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return items;
  }

  /// Last 7 days including today. Only doses that are Taken or Missed count.
  ({int taken, int total}) weekSummary() {
    final today = DateTime.now();
    var taken = 0;
    var total = 0;
    for (var i = 0; i < 7; i++) {
      final day = today.subtract(Duration(days: i));
      for (final dose in dosesForDay(day)) {
        if (dose.status == DoseStatus.upcoming) continue;
        total++;
        if (dose.status == DoseStatus.taken) taken++;
      }
    }
    return (taken: taken, total: total);
  }
}
