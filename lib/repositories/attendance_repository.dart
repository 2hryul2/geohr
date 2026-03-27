import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../core/utils/date_formatter.dart';
import '../models/attendance_day.dart';
import '../models/attendance_record.dart';
import '../models/enums.dart';

class AttendanceRepository {
  final FirebaseFirestore _firestore;

  AttendanceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Reference to a user's attendance sub-collection.
  CollectionReference _attendanceRef(String uid) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection(FirestorePaths.attendance);
  }

  /// Get attendance for a specific date.
  Future<AttendanceDay?> getAttendanceForDate(
      String uid, DateTime date) async {
    final docId = DateFormatter.formatYYYYMMDD(date);
    final doc = await _attendanceRef(uid).doc(docId).get();
    if (!doc.exists) return null;
    return AttendanceDay.fromFirestore(doc);
  }

  /// Mark attendance (IN or OUT).
  Future<void> markAttendance({
    required String uid,
    required AttendanceType type,
    required String officeId,
    required AttendanceSource source,
    bool isOffsite = false,
    OffsiteCategory? offsiteCategory,
    String? offsiteReason,
  }) async {
    final now = DateTime.now();
    final docId = DateFormatter.formatYYYYMMDD(now);
    final docRef = _attendanceRef(uid).doc(docId);

    final record = AttendanceRecord(
      type: type,
      time: now,
      officeId: officeId,
      source: source,
    );

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);

      if (snapshot.exists) {
        // Append to existing records
        transaction.update(docRef, {
          'records': FieldValue.arrayUnion([record.toJson()]),
        });
      } else {
        // Create new document for the day
        final dayData = <String, dynamic>{
          'records': [record.toJson()],
          'isOffsite': isOffsite,
          'totalWorkMinutes': 0,
          'overtimeMinutes': 0,
          'isHolidayWork': false,
          'isClosed': false,
        };
        if (isOffsite) {
          dayData['offsiteCategory'] = offsiteCategory?.value;
          dayData['offsiteReason'] = offsiteReason;
        }
        transaction.set(docRef, dayData);
      }
    });
  }

  /// Get attendance records for a date range (for summary view).
  Future<List<AttendanceDay>> getAttendanceRange(
    String uid,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final startId = DateFormatter.formatYYYYMMDD(startDate);
    final endId = DateFormatter.formatYYYYMMDD(endDate);

    final snapshot = await _attendanceRef(uid)
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: startId)
        .where(FieldPath.documentId, isLessThanOrEqualTo: endId)
        .get();

    return snapshot.docs
        .map((doc) => AttendanceDay.fromFirestore(doc))
        .toList();
  }

  /// Update work hour calculations for a day.
  Future<void> updateWorkHours(
    String uid,
    DateTime date, {
    required int totalWorkMinutes,
    required int overtimeMinutes,
    required bool isHolidayWork,
  }) async {
    final docId = DateFormatter.formatYYYYMMDD(date);
    await _attendanceRef(uid).doc(docId).update({
      'totalWorkMinutes': totalWorkMinutes,
      'overtimeMinutes': overtimeMinutes,
      'isHolidayWork': isHolidayWork,
    });
  }

  /// Check if a date's attendance is closed (locked).
  Future<bool> isDateClosed(String uid, DateTime date) async {
    final day = await getAttendanceForDate(uid, date);
    return day?.isClosed ?? false;
  }

  /// Stream today's attendance for real-time updates.
  Stream<AttendanceDay?> watchTodayAttendance(String uid) {
    final docId = DateFormatter.formatYYYYMMDD(DateTime.now());
    return _attendanceRef(uid).doc(docId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AttendanceDay.fromFirestore(doc);
    });
  }
}
