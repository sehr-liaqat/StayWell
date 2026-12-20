import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';

class StorageService {
  static const _kMedicines = 'medicines';
  static const _kLogs = 'dose_logs';
  static const _kName = 'user_name';

  Future<List<Medicine>> loadMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_kMedicines) ?? [];
    return raw
        .map((s) => Medicine.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveMedicines(List<Medicine> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _kMedicines, list.map((m) => jsonEncode(m.toJson())).toList());
  }

  Future<List<DoseLog>> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_kLogs) ?? [];
    return raw
        .map((s) => DoseLog.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveLogs(List<DoseLog> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _kLogs, list.map((l) => jsonEncode(l.toJson())).toList());
  }

  Future<String?> loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kName);
  }

  Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, name);
  }
}
