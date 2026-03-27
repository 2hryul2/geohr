import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class ApprovalStep {
  final String approverUid;
  final LeaveStatus status;
  final DateTime? at;
  final String? comment;

  const ApprovalStep({
    required this.approverUid,
    this.status = LeaveStatus.pending,
    this.at,
    this.comment,
  });

  factory ApprovalStep.fromJson(Map<String, dynamic> json) {
    return ApprovalStep(
      approverUid: json['approverUid'] as String? ?? '',
      status: LeaveStatus.fromString(json['status'] as String? ?? 'pending'),
      at: (json['at'] as Timestamp?)?.toDate(),
      comment: json['comment'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'approverUid': approverUid,
        'status': status.value,
        'at': at != null ? Timestamp.fromDate(at!) : null,
        'comment': comment,
      };
}

class Leave {
  final String id;
  final String uid;
  final DateTime appliedDate;
  final DateTime fromDate;
  final DateTime toDate;
  final LeaveType type;
  final LeaveStatus status;
  final String message;
  final bool isWithdrawn;
  final int days;
  final List<ApprovalStep> approvalChain;
  final String? applicantName;

  const Leave({
    required this.id,
    required this.uid,
    required this.appliedDate,
    required this.fromDate,
    required this.toDate,
    required this.type,
    this.status = LeaveStatus.pending,
    this.message = '',
    this.isWithdrawn = false,
    this.days = 1,
    this.approvalChain = const [],
    this.applicantName,
  });

  factory Leave.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Leave(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      appliedDate: (data['appliedDate'] as Timestamp).toDate(),
      fromDate: (data['fromDate'] as Timestamp).toDate(),
      toDate: (data['toDate'] as Timestamp).toDate(),
      type: LeaveType.fromString(data['type'] as String? ?? 'al'),
      status: LeaveStatus.fromString(data['status'] as String? ?? 'pending'),
      message: data['message'] as String? ?? '',
      isWithdrawn: data['isWithdrawn'] == true,
      days: (data['days'] as num?)?.toInt() ?? 1,
      approvalChain: (data['approvalChain'] as List<dynamic>?)
              ?.map(
                  (e) => ApprovalStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      applicantName: data['applicantName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'appliedDate': Timestamp.fromDate(appliedDate),
        'fromDate': Timestamp.fromDate(fromDate),
        'toDate': Timestamp.fromDate(toDate),
        'type': type.value,
        'status': status.value,
        'message': message,
        'isWithdrawn': isWithdrawn,
        'days': days,
        'approvalChain': approvalChain.map((e) => e.toJson()).toList(),
      };

  bool get canWithdraw =>
      status == LeaveStatus.pending && !isWithdrawn;
}
