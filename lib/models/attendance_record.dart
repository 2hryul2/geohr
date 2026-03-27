import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class AttendanceRecord {
  final AttendanceType type;
  final DateTime time;
  final String officeId;
  final AttendanceSource source;
  final String? officeName;

  const AttendanceRecord({
    required this.type,
    required this.time,
    required this.officeId,
    this.source = AttendanceSource.mobile,
    this.officeName,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      type: AttendanceType.fromString(json['type'] as String? ?? 'in'),
      time: (json['time'] as Timestamp).toDate(),
      officeId: json['officeId'] as String? ?? '',
      source:
          AttendanceSource.fromString(json['source'] as String? ?? 'mobile'),
      officeName: json['officeName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.value,
        'time': Timestamp.fromDate(time),
        'officeId': officeId,
        'source': source.value,
      };
}
