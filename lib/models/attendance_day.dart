import 'package:cloud_firestore/cloud_firestore.dart';
import 'attendance_record.dart';
import 'enums.dart';

class AttendanceDay {
  final DateTime date;
  final List<AttendanceRecord> records;
  final bool isOffsite;
  final OffsiteCategory? offsiteCategory;
  final String? offsiteReason;
  final int totalWorkMinutes;
  final int overtimeMinutes;
  final bool isHolidayWork;
  final bool isClosed;

  const AttendanceDay({
    required this.date,
    this.records = const [],
    this.isOffsite = false,
    this.offsiteCategory,
    this.offsiteReason,
    this.totalWorkMinutes = 0,
    this.overtimeMinutes = 0,
    this.isHolidayWork = false,
    this.isClosed = false,
  });

  factory AttendanceDay.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final recordsList = (data['records'] as List<dynamic>?)
            ?.map((r) => AttendanceRecord.fromJson(r as Map<String, dynamic>))
            .toList() ??
        [];

    // Parse date from document ID (YYYY-MM-DD format)
    final dateParts = doc.id.split('-');
    final date = DateTime(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
    );

    return AttendanceDay(
      date: date,
      records: recordsList,
      isOffsite: data['isOffsite'] == true,
      offsiteCategory: data['offsiteCategory'] != null
          ? OffsiteCategory.fromString(data['offsiteCategory'] as String)
          : null,
      offsiteReason: data['offsiteReason'] as String?,
      totalWorkMinutes: (data['totalWorkMinutes'] as num?)?.toInt() ?? 0,
      overtimeMinutes: (data['overtimeMinutes'] as num?)?.toInt() ?? 0,
      isHolidayWork: data['isHolidayWork'] == true,
      isClosed: data['isClosed'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'records': records.map((r) => r.toJson()).toList(),
        'isOffsite': isOffsite,
        if (offsiteCategory != null)
          'offsiteCategory': offsiteCategory!.value,
        if (offsiteReason != null) 'offsiteReason': offsiteReason,
        'totalWorkMinutes': totalWorkMinutes,
        'overtimeMinutes': overtimeMinutes,
        'isHolidayWork': isHolidayWork,
        'isClosed': isClosed,
      };

  /// Check if IN can be marked (sequential validation).
  /// Ported from original attendance_mark.dart checkSuccessiveIn.
  bool get canMarkIn {
    if (records.isEmpty) return true;
    final inRecords =
        records.where((r) => r.type == AttendanceType.inEntry).toList();
    final outRecords =
        records.where((r) => r.type == AttendanceType.outEntry).toList();
    if (inRecords.isEmpty) return true;
    if (outRecords.isEmpty) return false;
    final latestIn = inRecords.reduce(
        (a, b) => a.time.isAfter(b.time) ? a : b);
    final latestOut = outRecords.reduce(
        (a, b) => a.time.isAfter(b.time) ? a : b);
    return !latestOut.time.isBefore(latestIn.time);
  }

  /// Check if OUT can be marked (sequential validation).
  /// Ported from original attendance_mark.dart checkSuccessiveOut.
  bool get canMarkOut {
    if (records.isEmpty) return false;
    final inRecords =
        records.where((r) => r.type == AttendanceType.inEntry).toList();
    if (inRecords.isEmpty) return false;
    final outRecords =
        records.where((r) => r.type == AttendanceType.outEntry).toList();
    if (outRecords.isEmpty) return true;
    final latestIn = inRecords.reduce(
        (a, b) => a.time.isAfter(b.time) ? a : b);
    final latestOut = outRecords.reduce(
        (a, b) => a.time.isAfter(b.time) ? a : b);
    return !latestIn.time.isBefore(latestOut.time);
  }
}
