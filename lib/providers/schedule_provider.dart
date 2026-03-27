import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/work_schedule.dart';
import '../repositories/schedule_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return ScheduleRepository();
});

/// All work schedules (stream).
final allSchedulesProvider = StreamProvider<List<WorkSchedule>>((ref) {
  return ref.watch(scheduleRepositoryProvider).watchAllSchedules();
});

/// Single schedule by ID.
final scheduleProvider =
    FutureProvider.family<WorkSchedule?, String>((ref, id) async {
  return ref.watch(scheduleRepositoryProvider).getSchedule(id);
});
