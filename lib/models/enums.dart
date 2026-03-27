enum AttendanceType {
  inEntry('in'),
  outEntry('out');

  const AttendanceType(this.value);
  final String value;

  static AttendanceType fromString(String s) {
    return switch (s.toLowerCase()) {
      'in' => AttendanceType.inEntry,
      'out' => AttendanceType.outEntry,
      _ => throw ArgumentError('Unknown attendance type: $s'),
    };
  }
}

enum AttendanceSource {
  mobile('mobile'),
  web('web');

  const AttendanceSource(this.value);
  final String value;

  static AttendanceSource fromString(String s) {
    return switch (s.toLowerCase()) {
      'mobile' => AttendanceSource.mobile,
      'web' => AttendanceSource.web,
      _ => AttendanceSource.mobile,
    };
  }
}

enum LeaveType {
  al('al', '연차'),
  ml('ml', '병가'),
  cl('cl', '경조'),
  comp('comp', '보상휴가'),
  holidaySub('holiday_sub', '휴일대체');

  const LeaveType(this.value, this.label);
  final String value;
  final String label;

  static LeaveType fromString(String s) {
    return LeaveType.values.firstWhere(
      (e) => e.value == s,
      orElse: () => LeaveType.al,
    );
  }
}

enum LeaveStatus {
  pending('pending', '대기'),
  approved('approved', '승인'),
  rejected('rejected', '반려'),
  autoApproved('auto_approved', '자동승인');

  const LeaveStatus(this.value, this.label);
  final String value;
  final String label;

  static LeaveStatus fromString(String s) {
    return LeaveStatus.values.firstWhere(
      (e) => e.value == s,
      orElse: () => LeaveStatus.pending,
    );
  }
}

enum ApprovalRequestType {
  leave('leave', '휴가'),
  attendanceEdit('attendance_edit', '출퇴근 수정'),
  compLeave('comp_leave', '보상휴가'),
  holidaySub('holiday_sub', '휴일대체');

  const ApprovalRequestType(this.value, this.label);
  final String value;
  final String label;

  static ApprovalRequestType fromString(String s) {
    return ApprovalRequestType.values.firstWhere(
      (e) => e.value == s,
      orElse: () => ApprovalRequestType.leave,
    );
  }
}

enum WorkScheduleType {
  fixed('fixed', '고정근무'),
  flexible('flexible', '유연근무'),
  shift('shift', '교대근무');

  const WorkScheduleType(this.value, this.label);
  final String value;
  final String label;

  static WorkScheduleType fromString(String s) {
    return WorkScheduleType.values.firstWhere(
      (e) => e.value == s,
      orElse: () => WorkScheduleType.fixed,
    );
  }
}

enum OffsiteCategory {
  fieldWork('field_work', '외근'),
  businessTrip('business_trip', '출장'),
  remote('remote', '재택');

  const OffsiteCategory(this.value, this.label);
  final String value;
  final String label;

  static OffsiteCategory fromString(String s) {
    return OffsiteCategory.values.firstWhere(
      (e) => e.value == s,
      orElse: () => OffsiteCategory.fieldWork,
    );
  }
}

enum ClosingStatus {
  open('open', '미마감'),
  closed('closed', '마감');

  const ClosingStatus(this.value, this.label);
  final String value;
  final String label;

  static ClosingStatus fromString(String s) {
    return ClosingStatus.values.firstWhere(
      (e) => e.value == s,
      orElse: () => ClosingStatus.open,
    );
  }
}

enum LeaveAccrualType {
  annual('annual', '연간'),
  monthly('monthly', '월간'),
  onJoinAnniversary('on_join_anniversary', '입사일 기준');

  const LeaveAccrualType(this.value, this.label);
  final String value;
  final String label;

  static LeaveAccrualType fromString(String s) {
    return LeaveAccrualType.values.firstWhere(
      (e) => e.value == s,
      orElse: () => LeaveAccrualType.annual,
    );
  }
}
