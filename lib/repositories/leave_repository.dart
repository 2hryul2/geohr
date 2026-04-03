import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/enums.dart';
import '../models/leave.dart';

class LeaveRepository {
  final FirebaseFirestore _firestore;

  LeaveRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get all leaves for a user.
  Future<List<Leave>> getLeavesForUser(String uid) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.leaves)
        .where('uid', isEqualTo: uid)
        .orderBy('appliedDate', descending: true)
        .get();
    return snapshot.docs.map((doc) => Leave.fromFirestore(doc)).toList();
  }

  /// Apply for leave.
  Future<String> applyLeave({
    required String uid,
    required LeaveType type,
    required DateTime fromDate,
    required DateTime toDate,
    required String message,
    required int days,
    required List<ApprovalStep> approvalChain,
  }) async {
    final docRef =
        await _firestore.collection(FirestorePaths.leaves).add({
      'uid': uid,
      'appliedDate': Timestamp.fromDate(DateTime.now()),
      'fromDate': Timestamp.fromDate(fromDate),
      'toDate': Timestamp.fromDate(toDate),
      'type': type.value,
      'status': LeaveStatus.pending.value,
      'message': message.isEmpty ? '' : message,
      'isWithdrawn': false,
      'days': days,
      'approvalChain': approvalChain.map((e) => e.toJson()).toList(),
      'approverUids': approvalChain.map((e) => e.approverUid).toList(),
    });
    return docRef.id;
  }

  /// Withdraw a leave application.
  Future<void> withdrawLeave(String leaveId) async {
    await _firestore
        .collection(FirestorePaths.leaves)
        .doc(leaveId)
        .update({'isWithdrawn': true});
  }

  /// Update leave status (for approval/rejection).
  Future<void> updateLeaveStatus(
      String leaveId, LeaveStatus status) async {
    await _firestore
        .collection(FirestorePaths.leaves)
        .doc(leaveId)
        .update({'status': status.value});
  }

  /// Update approval chain step.
  Future<void> updateApprovalStep(
    String leaveId,
    int stepIndex,
    LeaveStatus status, {
    String? comment,
  }) async {
    final doc = await _firestore
        .collection(FirestorePaths.leaves)
        .doc(leaveId)
        .get();
    final data = doc.data();
    if (data == null) return;

    final chain =
        List<Map<String, dynamic>>.from(data['approvalChain'] ?? []);
    if (stepIndex >= chain.length) return;

    chain[stepIndex] = {
      ...chain[stepIndex],
      'status': status.value,
      'at': Timestamp.fromDate(DateTime.now()),
      if (comment != null) 'comment': comment,
    };

    // If all steps approved, set overall status to approved
    final allApproved =
        chain.every((s) => s['status'] == LeaveStatus.approved.value);

    await _firestore
        .collection(FirestorePaths.leaves)
        .doc(leaveId)
        .update({
      'approvalChain': chain,
      if (allApproved) 'status': LeaveStatus.approved.value,
      if (status == LeaveStatus.rejected)
        'status': LeaveStatus.rejected.value,
    });
  }

  /// Get pending leaves for a specific approver.
  Future<List<Leave>> getPendingLeavesForApprover(String approverUid) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.leaves)
        .where('status', isEqualTo: LeaveStatus.pending.value)
        .where('isWithdrawn', isEqualTo: false)
        .get();

    // Filter: current pending approver matches
    return snapshot.docs
        .map((doc) => Leave.fromFirestore(doc))
        .where((leave) => leave.approvalChain.any(
              (step) =>
                  step.approverUid == approverUid &&
                  step.status == LeaveStatus.pending,
            ))
        .toList();
  }

  /// Deduct leave balance on approval.
  Future<void> deductLeaveBalance(
      String uid, LeaveType type, int days) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .update({
      'leaveBalances.${type.value}': FieldValue.increment(-days),
    });
  }

  /// Stream leaves for a user.
  Stream<List<Leave>> watchLeavesForUser(String uid) {
    return _firestore
        .collection(FirestorePaths.leaves)
        .where('uid', isEqualTo: uid)
        .orderBy('appliedDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Leave.fromFirestore(doc)).toList());
  }
}
