import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/approval_request.dart';
import '../models/approval_template.dart';
import '../repositories/approval_repository.dart';
import 'auth_provider.dart';

final approvalRepositoryProvider = Provider<ApprovalRepository>((ref) {
  return ApprovalRepository();
});

/// Stream of pending approval requests for the current user (as approver).
final pendingApprovalRequestsProvider =
    StreamProvider<List<ApprovalRequest>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref
      .watch(approvalRepositoryProvider)
      .watchPendingForApprover(user.uid);
});

/// Stream of requests submitted by the current user.
final myApprovalRequestsProvider =
    StreamProvider<List<ApprovalRequest>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref
      .watch(approvalRepositoryProvider)
      .watchRequestsByUser(user.uid);
});

/// All approval templates.
final approvalTemplatesProvider =
    FutureProvider<List<ApprovalTemplate>>((ref) async {
  return ref.watch(approvalRepositoryProvider).getTemplates();
});
