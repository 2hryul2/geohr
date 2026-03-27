/// Firestore collection and document path constants.
class FirestorePaths {
  FirestorePaths._();

  // Top-level collections
  static const String users = 'users';
  static const String offices = 'offices';
  static const String leaves = 'leaves';
  static const String approvalRequests = 'approval_requests';
  static const String approvalTemplates = 'approval_templates';
  static const String compLeaveRequests = 'comp_leave_requests';
  static const String leaveRules = 'leave_rules';
  static const String workSchedules = 'work_schedules';
  static const String announcements = 'announcements';
  static const String closingPeriods = 'closing_periods';

  // Config documents
  static const String config = 'config';
  static const String configOrganization = 'config/organization';
  static const String configHrFields = 'config/hr_fields';
  static const String configWorkHourRules = 'config/work_hour_rules';
  static const String configAutoApproveRules = 'config/auto_approve_rules';

  // Sub-collections
  static const String attendance = 'attendance';
  static const String notifications = 'notifications';

  // Legacy RTDB compatibility (EmployeeID mapping)
  static const String employeeIdMapping = 'employee_id_mapping';
}
