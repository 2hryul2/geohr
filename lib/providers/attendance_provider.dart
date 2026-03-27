import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance_day.dart';
import '../repositories/attendance_repository.dart';
import 'auth_provider.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository();
});

/// Stream of today's attendance (real-time).
final todayAttendanceProvider = StreamProvider<AttendanceDay?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(attendanceRepositoryProvider).watchTodayAttendance(user.uid);
});

/// Attendance for a specific date.
final attendanceForDateProvider =
    FutureProvider.family<AttendanceDay?, DateTime>((ref, date) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref
      .watch(attendanceRepositoryProvider)
      .getAttendanceForDate(user.uid, date);
});

/// Attendance for a date range (month view).
final attendanceRangeProvider = FutureProvider.family<List<AttendanceDay>,
    ({DateTime start, DateTime end})>((ref, range) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref
      .watch(attendanceRepositoryProvider)
      .getAttendanceRange(user.uid, range.start, range.end);
});

/// Can mark IN right now?
final canMarkInProvider = Provider<bool>((ref) {
  final attendance = ref.watch(todayAttendanceProvider).valueOrNull;
  if (attendance == null) return true; // No records yet
  return attendance.canMarkIn;
});

/// Can mark OUT right now?
final canMarkOutProvider = Provider<bool>((ref) {
  final attendance = ref.watch(todayAttendanceProvider).valueOrNull;
  if (attendance == null) return false; // No records yet
  return attendance.canMarkOut;
});
