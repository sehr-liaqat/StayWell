import 'package:intl/intl.dart';

class Medicine {
  final String id;
  final int notifBase; // notification ids = notifBase * 10 + weekday (1..7)
  final String name;
  final String dose;
  final int hour;
  final int minute;
  final List<int> days; // 1 = Monday ... 7 = Sunday
  final String note;
  final DateTime createdAt;

  const Medicine({
    required this.id,
    required this.notifBase,
    required this.name,
    required this.dose,
    required this.hour,
    required this.minute,
    required this.days,
    required this.note,
    required this.createdAt,
  });

  String get timeLabel =>
      DateFormat('h:mm a').format(DateTime(2000, 1, 1, hour, minute));

  Medicine copyWith({
    String? name,
    String? dose,
    int? hour,
    int? minute,
    List<int>? days,
    String? note,
  }) {
    return Medicine(
      id: id,
      notifBase: notifBase,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      days: days ?? this.days,
      note: note ?? this.note,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'notifBase': notifBase,
        'name': name,
        'dose': dose,
        'hour': hour,
        'minute': minute,
        'days': days,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Medicine.fromJson(Map<String, dynamic> j) => Medicine(
        id: j['id'] as String,
        notifBase: j['notifBase'] as int,
        name: j['name'] as String,
        dose: j['dose'] as String,
        hour: j['hour'] as int,
        minute: j['minute'] as int,
        days: List<int>.from(j['days'] as List),
        note: (j['note'] as String?) ?? '',
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
