import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/closing_period.dart';
import '../repositories/closing_repository.dart';

final closingRepositoryProvider = Provider<ClosingRepository>((ref) {
  return ClosingRepository();
});

/// All closing periods (stream).
final closingPeriodsProvider = StreamProvider<List<ClosingPeriod>>((ref) {
  return ref.watch(closingRepositoryProvider).watchAll();
});

/// Check if a specific month is closed.
final isMonthClosedProvider =
    FutureProvider.family<bool, String>((ref, yearMonth) async {
  return ref.watch(closingRepositoryProvider).isMonthClosed(yearMonth);
});
