import '../../models/attendance_record.dart';
import '../../models/enums.dart';
import '../../models/work_schedule.dart';

class WorkHourResult {
  final int totalWorkMinutes;
  final int overtimeMinutes;
  final int nightMinutes;
  final bool isHolidayWork;

  const WorkHourResult({
    this.totalWorkMinutes = 0,
    this.overtimeMinutes = 0,
    this.nightMinutes = 0,
    this.isHolidayWork = false,
  });
}

/// Calculates work hours from attendance records.
/// Implements work hour standardization rules [B12].
class WorkHourCalculator {
  WorkHourCalculator._();

  /// Calculate total work time from a day's records.
  static WorkHourResult calculate({
    required List<AttendanceRecord> records,
    required WorkSchedule schedule,
    required DateTime date,
  }) {
    if (records.isEmpty) return const WorkHourResult();

    final sortedRecords = List<AttendanceRecord>.from(records)
      ..sort((a, b) => a.time.compareTo(b.time));

    int totalMinutes = 0;

    // Pair IN/OUT records and calculate
    AttendanceRecord? lastIn;
    for (final record in sortedRecords) {
      if (record.type == AttendanceType.inEntry) {
        lastIn = record;
      } else if (record.type == AttendanceType.outEntry && lastIn != null) {
        final diff = record.time.difference(lastIn.time).inMinutes;
        totalMinutes += diff;
        lastIn = null;
      }
    }

    // Subtract break time
    totalMinutes = (totalMinutes - schedule.breakMinutes).clamp(0, 1440);

    // Check if it's a work day
    final dayOfWeek = date.weekday; // 1=Mon, 7=Sun
    final isWorkDay = schedule.workDays.contains(dayOfWeek);
    final isHolidayWork = !isWorkDay && totalMinutes > 0;

    // Calculate overtime
    final standardMinutes = schedule.standardWorkMinutes;
    final overtimeMinutes =
        isWorkDay ? (totalMinutes - standardMinutes).clamp(0, 1440) : totalMinutes;

    // Calculate night hours (simplified: check if any work spans night period)
    int nightMinutes = 0;
    final nightStart = _parseTimeToMinutes(schedule.overtimeRules.nightStartTime);
    final nightEnd = _parseTimeToMinutes(schedule.overtimeRules.nightEndTime);

    for (int i = 0; i < sortedRecords.length - 1; i += 2) {
      if (i + 1 < sortedRecords.length &&
          sortedRecords[i].type == AttendanceType.inEntry &&
          sortedRecords[i + 1].type == AttendanceType.outEntry) {
        nightMinutes += _calculateNightMinutes(
          sortedRecords[i].time,
          sortedRecords[i + 1].time,
          nightStart,
          nightEnd,
        );
      }
    }

    return WorkHourResult(
      totalWorkMinutes: totalMinutes,
      overtimeMinutes: overtimeMinutes,
      nightMinutes: nightMinutes,
      isHolidayWork: isHolidayWork,
    );
  }

  static int _parseTimeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static int _calculateNightMinutes(
    DateTime start,
    DateTime end,
    int nightStartMin,
    int nightEndMin,
  ) {
    final startMin = start.hour * 60 + start.minute;
    final endMin = end.hour * 60 + end.minute;

    int nightMinutes = 0;

    // Night period spans midnight (e.g., 22:00 - 06:00)
    if (nightStartMin > nightEndMin) {
      // After midnight portion (00:00 - nightEnd)
      if (startMin < nightEndMin) {
        nightMinutes += (endMin.clamp(0, nightEndMin) - startMin).clamp(0, 1440);
      }
      // Before midnight portion (nightStart - 24:00)
      if (endMin > nightStartMin) {
        nightMinutes += (endMin - startMin.clamp(nightStartMin, 1440)).clamp(0, 1440);
      }
    }

    return nightMinutes;
  }
}
