import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/leave.dart';
import '../repositories/leave_repository.dart';
import 'auth_provider.dart';

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  return LeaveRepository();
});

/// Stream of current user's leaves.
final myLeavesProvider = StreamProvider<List<Leave>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(leaveRepositoryProvider).watchLeavesForUser(user.uid);
});

/// Pending leaves for current user (as approver).
final pendingApprovalsProvider = FutureProvider<List<Leave>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref
      .watch(leaveRepositoryProvider)
      .getPendingLeavesForApprover(user.uid);
});
