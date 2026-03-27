import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';
import 'leave.dart';

class CompLeaveRequest {
  final String id;
  final String uid;
  final DateTime holidayDate;
  final int workHours;
  final String compType; // 'comp_leave' | 'holiday_substitute'
  final int grantedDays;
  final LeaveStatus status;
  final List<ApprovalStep> approvalChain;
  final DateTime? expiryDate;
  final DateTime createdAt;

  const CompLeaveRequest({
    required this.id,
    required this.uid,
    required this.holidayDate,
    this.workHours = 8,
    this.compType = 'comp_leave',
    this.grantedDays = 1,
    this.status = LeaveStatus.pending,
    this.approvalChain = const [],
    this.expiryDate,
    required this.createdAt,
  });

  factory CompLeaveRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CompLeaveRequest(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      holidayDate: (data['holidayDate'] as Timestamp).toDate(),
      workHours: (data['workHours'] as num?)?.toInt() ?? 8,
      compType: data['compType'] as String? ?? 'comp_leave',
      grantedDays: (data['grantedDays'] as num?)?.toInt() ?? 1,
      status: LeaveStatus.fromString(data['status'] as String? ?? 'pending'),
      approvalChain: (data['approvalChain'] as List<dynamic>?)
              ?.map(
                  (e) => ApprovalStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      expiryDate: (data['expiryDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'holidayDate': Timestamp.fromDate(holidayDate),
        'workHours': workHours,
        'compType': compType,
        'grantedDays': grantedDays,
        'status': status.value,
        'approvalChain': approvalChain.map((e) => e.toJson()).toList(),
        if (expiryDate != null)
          'expiryDate': Timestamp.fromDate(expiryDate!),
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
