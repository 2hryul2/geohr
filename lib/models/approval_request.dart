import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';
import 'leave.dart';

class ApprovalRequest {
  final String id;
  final ApprovalRequestType type;
  final String requesterId;
  final String? requesterName;
  final String? targetDate;
  final Map<String, dynamic>? beforeData;
  final Map<String, dynamic>? afterData;
  final String reason;
  final LeaveStatus status;
  final List<ApprovalStep> approvalChain;
  final DateTime createdAt;

  const ApprovalRequest({
    required this.id,
    required this.type,
    required this.requesterId,
    this.requesterName,
    this.targetDate,
    this.beforeData,
    this.afterData,
    this.reason = '',
    this.status = LeaveStatus.pending,
    this.approvalChain = const [],
    required this.createdAt,
  });

  factory ApprovalRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ApprovalRequest(
      id: doc.id,
      type: ApprovalRequestType.fromString(
          data['type'] as String? ?? 'leave'),
      requesterId: data['requesterId'] as String? ?? '',
      requesterName: data['requesterName'] as String?,
      targetDate: data['targetDate'] as String?,
      beforeData: data['beforeData'] as Map<String, dynamic>?,
      afterData: data['afterData'] as Map<String, dynamic>?,
      reason: data['reason'] as String? ?? '',
      status: LeaveStatus.fromString(data['status'] as String? ?? 'pending'),
      approvalChain: (data['approvalChain'] as List<dynamic>?)
              ?.map(
                  (e) => ApprovalStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.value,
        'requesterId': requesterId,
        if (requesterName != null) 'requesterName': requesterName,
        if (targetDate != null) 'targetDate': targetDate,
        if (beforeData != null) 'beforeData': beforeData,
        if (afterData != null) 'afterData': afterData,
        'reason': reason,
        'status': status.value,
        'approvalChain': approvalChain.map((e) => e.toJson()).toList(),
        'approverUids': approvalChain.map((e) => e.approverUid).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
      };

  /// Get the current pending approver UID (first pending step).
  String? get currentApproverUid {
    for (final step in approvalChain) {
      if (step.status == LeaveStatus.pending) return step.approverUid;
    }
    return null;
  }
}
