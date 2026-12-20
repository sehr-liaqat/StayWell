import 'package:intl/intl.dart';

/// Only "Taken" doses are stored. Missed is calculated at display time.
class DoseLog {
  final String medicineId;
  final String dateKey; // yyyy-MM-dd
  final DateTime takenAt;

  const DoseLog({
    required this.medicineId,
    required this.dateKey,
    required this.takenAt,
  });

  static String keyFor(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'dateKey': dateKey,
        'takenAt': takenAt.toIso8601String(),
      };

  factory DoseLog.fromJson(Map<String, dynamic> j) => DoseLog(
        medicineId: j['medicineId'] as String,
        dateKey: j['dateKey'] as String,
        takenAt: DateTime.parse(j['takenAt'] as String),
      );
}
