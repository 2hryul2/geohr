import 'package:flutter_test/flutter_test.dart';
import 'package:geohrm_v2/models/attendance_day.dart';
import 'package:geohrm_v2/models/attendance_record.dart';
import 'package:geohrm_v2/models/enums.dart';

AttendanceRecord _record(AttendanceType type, DateTime time) {
  return AttendanceRecord(type: type, time: time, officeId: 'office1');
}

void main() {
  group('AttendanceDay - Sequential Validation', () {
    test('canMarkIn is true when no records', () {
      final day = AttendanceDay(date: _defaultDate);
      expect(day.canMarkIn, isTrue);
      expect(day.canMarkOut, isFalse);
    });

    test('canMarkIn is false after IN (no OUT yet)', () {
      final day = AttendanceDay(
        date: _defaultDate,
        records: [_record(AttendanceType.inEntry, DateTime(2026, 3, 27, 9, 0))],
      );
      expect(day.canMarkIn, isFalse);
      expect(day.canMarkOut, isTrue);
    });

    test('canMarkIn is true after IN then OUT', () {
      final day = AttendanceDay(
        date: _defaultDate,
        records: [
          _record(AttendanceType.inEntry, DateTime(2026, 3, 27, 9, 0)),
          _record(AttendanceType.outEntry, DateTime(2026, 3, 27, 18, 0)),
        ],
      );
      expect(day.canMarkIn, isTrue);
      expect(day.canMarkOut, isFalse);
    });

    test('canMarkOut is false when no records', () {
      final day = AttendanceDay(date: _defaultDate);
      expect(day.canMarkOut, isFalse);
    });

    test('canMarkOut is true after IN without OUT', () {
      final day = AttendanceDay(
        date: _defaultDate,
        records: [_record(AttendanceType.inEntry, DateTime(2026, 3, 27, 9, 0))],
      );
      expect(day.canMarkOut, isTrue);
    });

    test('multiple IN/OUT cycles work correctly', () {
      final day = AttendanceDay(
        date: _defaultDate,
        records: [
          _record(AttendanceType.inEntry, DateTime(2026, 3, 27, 9, 0)),
          _record(AttendanceType.outEntry, DateTime(2026, 3, 27, 12, 0)),
          _record(AttendanceType.inEntry, DateTime(2026, 3, 27, 13, 0)),
        ],
      );
      // Latest IN (13:00) > Latest OUT (12:00) → cannot mark IN, can mark OUT
      expect(day.canMarkIn, isFalse);
      expect(day.canMarkOut, isTrue);
    });

    test('full day cycle: IN-OUT-IN-OUT', () {
      final day = AttendanceDay(
        date: _defaultDate,
        records: [
          _record(AttendanceType.inEntry, DateTime(2026, 3, 27, 9, 0)),
          _record(AttendanceType.outEntry, DateTime(2026, 3, 27, 12, 0)),
          _record(AttendanceType.inEntry, DateTime(2026, 3, 27, 13, 0)),
          _record(AttendanceType.outEntry, DateTime(2026, 3, 27, 18, 0)),
        ],
      );
      // Latest OUT (18:00) >= Latest IN (13:00) → can mark IN again
      expect(day.canMarkIn, isTrue);
      expect(day.canMarkOut, isFalse);
    });
  });
}

final _defaultDate = DateTime(2026, 3, 27);
