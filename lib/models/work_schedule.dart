import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class OvertimeRules {
  final int maxDailyMinutes;
  final double nightMultiplier;
  final double holidayMultiplier;
  final String nightStartTime;
  final String nightEndTime;

  const OvertimeRules({
    this.maxDailyMinutes = 480,
    this.nightMultiplier = 1.5,
    this.holidayMultiplier = 1.5,
    this.nightStartTime = '22:00',
    this.nightEndTime = '06:00',
  });

  factory OvertimeRules.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const OvertimeRules();
    return OvertimeRules(
      maxDailyMinutes: (json['maxDailyMinutes'] as num?)?.toInt() ?? 480,
      nightMultiplier:
          (json['nightMultiplier'] as num?)?.toDouble() ?? 1.5,
      holidayMultiplier:
          (json['holidayMultiplier'] as num?)?.toDouble() ?? 1.5,
      nightStartTime: json['nightStartTime'] as String? ?? '22:00',
      nightEndTime: json['nightEndTime'] as String? ?? '06:00',
    );
  }

  Map<String, dynamic> toJson() => {
        'maxDailyMinutes': maxDailyMinutes,
        'nightMultiplier': nightMultiplier,
        'holidayMultiplier': holidayMultiplier,
        'nightStartTime': nightStartTime,
        'nightEndTime': nightEndTime,
      };
}

class WorkSchedule {
  final String id;
  final String name;
  final WorkScheduleType type;
  final String startTime;
  final String endTime;
  final int breakMinutes;
  final List<int> workDays;
  final OvertimeRules overtimeRules;

  const WorkSchedule({
    required this.id,
    required this.name,
    this.type = WorkScheduleType.fixed,
    this.startTime = '09:00',
    this.endTime = '18:00',
    this.breakMinutes = 60,
    this.workDays = const [1, 2, 3, 4, 5],
    this.overtimeRules = const OvertimeRules(),
  });

  factory WorkSchedule.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return WorkSchedule(
      id: doc.id,
      name: data['name'] as String? ?? '',
      type: WorkScheduleType.fromString(data['type'] as String? ?? 'fixed'),
      startTime: data['startTime'] as String? ?? '09:00',
      endTime: data['endTime'] as String? ?? '18:00',
      breakMinutes: (data['breakMinutes'] as num?)?.toInt() ?? 60,
      workDays: (data['workDays'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [1, 2, 3, 4, 5],
      overtimeRules: OvertimeRules.fromJson(
          data['overtimeRules'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type.value,
        'startTime': startTime,
        'endTime': endTime,
        'breakMinutes': breakMinutes,
        'workDays': workDays,
        'overtimeRules': overtimeRules.toJson(),
      };

  /// Standard work minutes per day (excluding break).
  int get standardWorkMinutes {
    final startParts = startTime.split(':');
    final endParts = endTime.split(':');
    final startMin =
        int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
    final endMin = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
    return endMin - startMin - breakMinutes;
  }
}
