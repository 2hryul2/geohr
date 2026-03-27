import 'package:flutter_test/flutter_test.dart';
import 'package:geohrm_v2/core/utils/work_hour_calculator.dart';
import 'package:geohrm_v2/models/attendance_record.dart';
import 'package:geohrm_v2/models/enums.dart';
import 'package:geohrm_v2/models/work_schedule.dart';

AttendanceRecord _rec(AttendanceType type, int hour, int minute) {
  return AttendanceRecord(
    type: type,
    time: DateTime(2026, 3, 27, hour, minute),
    officeId: 'office1',
  );
}

const _defaultSchedule = WorkSchedule(
  id: 'test',
  name: '주간근무',
  startTime: '09:00',
  endTime: '18:00',
  breakMinutes: 60,
  workDays: [1, 2, 3, 4, 5], // Mon-Fri
);

void main() {
  group('WorkHourCalculator', () {
    test('empty records returns zero', () {
      final result = WorkHourCalculator.calculate(
        records: [],
        schedule: _defaultSchedule,
        date: DateTime(2026, 3, 27), // Friday
      );
      expect(result.totalWorkMinutes, 0);
      expect(result.overtimeMinutes, 0);
    });

    test('standard 9-to-6 work day', () {
      final result = WorkHourCalculator.calculate(
        records: [
          _rec(AttendanceType.inEntry, 9, 0),
          _rec(AttendanceType.outEntry, 18, 0),
        ],
        schedule: _defaultSchedule,
        date: DateTime(2026, 3, 27), // Friday
      );
      // 9h total - 1h break = 8h = 480 min
      expect(result.totalWorkMinutes, 480);
      expect(result.overtimeMinutes, 0);
      expect(result.isHolidayWork, isFalse);
    });

    test('overtime calculation', () {
      final result = WorkHourCalculator.calculate(
        records: [
          _rec(AttendanceType.inEntry, 9, 0),
          _rec(AttendanceType.outEntry, 20, 0),
        ],
        schedule: _defaultSchedule,
        date: DateTime(2026, 3, 27), // Friday
      );
      // 11h - 1h break = 10h = 600 min, standard=480, overtime=120
      expect(result.totalWorkMinutes, 600);
      expect(result.overtimeMinutes, 120);
    });

    test('holiday work detection (Saturday)', () {
      final result = WorkHourCalculator.calculate(
        records: [
          _rec(AttendanceType.inEntry, 10, 0),
          _rec(AttendanceType.outEntry, 16, 0),
        ],
        schedule: _defaultSchedule,
        date: DateTime(2026, 3, 28), // Saturday
      );
      // 6h - 1h break = 5h = 300min, all overtime on holiday
      expect(result.totalWorkMinutes, 300);
      expect(result.overtimeMinutes, 300); // All time is overtime on holiday
      expect(result.isHolidayWork, isTrue);
    });

    test('multiple IN/OUT pairs', () {
      final result = WorkHourCalculator.calculate(
        records: [
          _rec(AttendanceType.inEntry, 9, 0),
          _rec(AttendanceType.outEntry, 12, 0),
          _rec(AttendanceType.inEntry, 13, 0),
          _rec(AttendanceType.outEntry, 18, 0),
        ],
        schedule: _defaultSchedule,
        date: DateTime(2026, 3, 27),
      );
      // (3h + 5h) - 1h break = 7h = 420 min
      expect(result.totalWorkMinutes, 420);
    });

    test('break time is subtracted correctly', () {
      final result = WorkHourCalculator.calculate(
        records: [
          _rec(AttendanceType.inEntry, 9, 0),
          _rec(AttendanceType.outEntry, 10, 0),
        ],
        schedule: _defaultSchedule,
        date: DateTime(2026, 3, 27),
      );
      // 1h - 1h break = 0 (clamped to 0)
      expect(result.totalWorkMinutes, 0);
    });
  });
}
