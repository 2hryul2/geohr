import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class ClosingPeriod {
  final String id; // YYYY-MM format
  final DateTime startDate;
  final DateTime endDate;
  final ClosingStatus status;
  final String? closedBy;
  final DateTime? closedAt;
  final Map<String, dynamic> summary;

  const ClosingPeriod({
    required this.id,
    required this.startDate,
    required this.endDate,
    this.status = ClosingStatus.open,
    this.closedBy,
    this.closedAt,
    this.summary = const {},
  });

  factory ClosingPeriod.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ClosingPeriod(
      id: doc.id,
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      status:
          ClosingStatus.fromString(data['status'] as String? ?? 'open'),
      closedBy: data['closedBy'] as String?,
      closedAt: (data['closedAt'] as Timestamp?)?.toDate(),
      summary: (data['summary'] as Map<String, dynamic>?) ?? const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'status': status.value,
        if (closedBy != null) 'closedBy': closedBy,
        if (closedAt != null) 'closedAt': Timestamp.fromDate(closedAt!),
        'summary': summary,
      };

  bool get isClosed => status == ClosingStatus.closed;
}
