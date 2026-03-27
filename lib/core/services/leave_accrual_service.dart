import '../../models/employee.dart';
import '../../models/enums.dart';
import '../../models/leave_rule.dart';

/// Result of leave accrual calculation.
class AccrualResult {
  final LeaveType leaveType;
  final int grantDays;
  final String ruleName;

  const AccrualResult({
    required this.leaveType,
    required this.grantDays,
    required this.ruleName,
  });
}

/// Calculates leave accrual based on rules [B5].
class LeaveAccrualService {
  LeaveAccrualService._();

  /// Calculate which rules apply to an employee and how many days to grant.
  static List<AccrualResult> calculateAccruals({
    required Employee employee,
    required List<LeaveRule> rules,
    required DateTime referenceDate,
  }) {
    final results = <AccrualResult>[];

    for (final rule in rules) {
      if (!rule.isActive) continue;
      if (!_meetsConditions(employee, rule, referenceDate)) continue;

      results.add(AccrualResult(
        leaveType: rule.leaveType,
        grantDays: rule.grantDays,
        ruleName: rule.name,
      ));
    }

    return results;
  }

  /// Check if employee meets the rule's conditions.
  static bool _meetsConditions(
    Employee employee,
    LeaveRule rule,
    DateTime referenceDate,
  ) {
    final conditions = rule.conditions;

    // Check minimum tenure
    if (conditions.containsKey('minTenureMonths')) {
      final minMonths = (conditions['minTenureMonths'] as num).toInt();
      if (employee.joinDate == null) return false;
      final tenure = _monthsBetween(employee.joinDate!, referenceDate);
      if (tenure < minMonths) return false;
    }

    // Check accrual type timing
    switch (rule.accrualType) {
      case LeaveAccrualType.annual:
        // Applies once per year (typically Jan 1)
        return referenceDate.month == 1 && referenceDate.day == 1;
      case LeaveAccrualType.monthly:
        // Applies on the 1st of each month
        return referenceDate.day == 1;
      case LeaveAccrualType.onJoinAnniversary:
        // Applies on the employee's join date anniversary
        if (employee.joinDate == null) return false;
        return referenceDate.month == employee.joinDate!.month &&
            referenceDate.day == employee.joinDate!.day;
    }
  }

  static int _monthsBetween(DateTime from, DateTime to) {
    return (to.year - from.year) * 12 + (to.month - from.month);
  }

  /// Check if a leave balance should expire (for promotion/expiry alerts) [B5].
  static bool shouldExpire({
    required DateTime grantDate,
    required int expiryMonths,
    required DateTime checkDate,
  }) {
    final expiryDate = DateTime(
      grantDate.year,
      grantDate.month + expiryMonths,
      grantDate.day,
    );
    return checkDate.isAfter(expiryDate);
  }

  /// Check if should send expiry warning.
  static bool shouldWarnExpiry({
    required DateTime grantDate,
    required int expiryMonths,
    required int notifyBeforeDays,
    required DateTime checkDate,
  }) {
    final expiryDate = DateTime(
      grantDate.year,
      grantDate.month + expiryMonths,
      grantDate.day,
    );
    final warningDate = expiryDate.subtract(Duration(days: notifyBeforeDays));
    return checkDate.isAfter(warningDate) && checkDate.isBefore(expiryDate);
  }
}
