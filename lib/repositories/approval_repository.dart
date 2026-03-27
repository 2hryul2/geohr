import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_paths.dart';
import '../models/approval_request.dart';
import '../models/approval_template.dart';
import '../models/enums.dart';
import '../models/leave.dart';

class ApprovalRepository {
  final FirebaseFirestore _firestore;

  ApprovalRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ── Approval Requests ──

  Future<String> createRequest(ApprovalRequest request) async {
    final docRef = await _firestore
        .collection(FirestorePaths.approvalRequests)
        .add(request.toJson());
    return docRef.id;
  }

  Future<ApprovalRequest?> getRequest(String requestId) async {
    final doc = await _firestore
        .collection(FirestorePaths.approvalRequests)
        .doc(requestId)
        .get();
    if (!doc.exists) return null;
    return ApprovalRequest.fromFirestore(doc);
  }

  /// Get requests pending for a specific approver.
  Future<List<ApprovalRequest>> getPendingForApprover(
      String approverUid) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.approvalRequests)
        .where('status', isEqualTo: LeaveStatus.pending.value)
        .get();

    return snapshot.docs
        .map((doc) => ApprovalRequest.fromFirestore(doc))
        .where((r) => r.currentApproverUid == approverUid)
        .toList();
  }

  /// Get requests submitted by a user.
  Future<List<ApprovalRequest>> getRequestsByUser(String uid) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.approvalRequests)
        .where('requesterId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ApprovalRequest.fromFirestore(doc))
        .toList();
  }

  /// Update a specific approval step.
  Future<void> updateApprovalStep(
    String requestId,
    int stepIndex,
    LeaveStatus status, {
    String? comment,
  }) async {
    final doc = await _firestore
        .collection(FirestorePaths.approvalRequests)
        .doc(requestId)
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

    final allApproved =
        chain.every((s) => s['status'] == LeaveStatus.approved.value);

    await _firestore
        .collection(FirestorePaths.approvalRequests)
        .doc(requestId)
        .update({
      'approvalChain': chain,
      if (allApproved) 'status': LeaveStatus.approved.value,
      if (status == LeaveStatus.rejected)
        'status': LeaveStatus.rejected.value,
    });
  }

  /// Stream pending requests for an approver.
  Stream<List<ApprovalRequest>> watchPendingForApprover(String approverUid) {
    return _firestore
        .collection(FirestorePaths.approvalRequests)
        .where('status', isEqualTo: LeaveStatus.pending.value)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ApprovalRequest.fromFirestore(doc))
            .where((r) => r.currentApproverUid == approverUid)
            .toList());
  }

  /// Stream requests by a user.
  Stream<List<ApprovalRequest>> watchRequestsByUser(String uid) {
    return _firestore
        .collection(FirestorePaths.approvalRequests)
        .where('requesterId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ApprovalRequest.fromFirestore(doc))
            .toList());
  }

  // ── Approval Templates ──

  Future<List<ApprovalTemplate>> getTemplates() async {
    final snapshot = await _firestore
        .collection(FirestorePaths.approvalTemplates)
        .get();
    return snapshot.docs
        .map((doc) => ApprovalTemplate.fromFirestore(doc))
        .toList();
  }

  Future<ApprovalTemplate?> getTemplateForType(
      ApprovalRequestType type) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.approvalTemplates)
        .where('targetType', isEqualTo: type.value)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return ApprovalTemplate.fromFirestore(snapshot.docs.first);
  }

  Future<String> createTemplate(ApprovalTemplate template) async {
    final docRef = await _firestore
        .collection(FirestorePaths.approvalTemplates)
        .add(template.toJson());
    return docRef.id;
  }

  Future<void> updateTemplate(ApprovalTemplate template) async {
    await _firestore
        .collection(FirestorePaths.approvalTemplates)
        .doc(template.id)
        .update(template.toJson());
  }

  Future<void> deleteTemplate(String templateId) async {
    await _firestore
        .collection(FirestorePaths.approvalTemplates)
        .doc(templateId)
        .delete();
  }

  /// Build approval chain from template, resolving roles to actual UIDs.
  List<ApprovalStep> buildApprovalChain(
    ApprovalTemplate template,
    String managerUid,
    String hrUid,
  ) {
    return template.steps.map((step) {
      final uid = switch (step.role) {
        'direct_manager' => managerUid,
        'hr' => hrUid,
        _ => step.role, // specific uid
      };
      return ApprovalStep(
        approverUid: uid,
        status: LeaveStatus.pending,
      );
    }).toList();
  }
}
