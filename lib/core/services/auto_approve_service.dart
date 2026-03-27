import '../../models/approval_template.dart';
import '../../models/leave.dart';

/// Evaluates auto-approve conditions [B9].
class AutoApproveService {
  AutoApproveService._();

  /// Check if a leave request should be auto-approved.
  /// Returns true if any auto-approve condition matches.
  static bool shouldAutoApprove({
    required Leave leave,
    required List<AutoApproveCondition> conditions,
  }) {
    for (final condition in conditions) {
      if (_evaluateCondition(leave, condition.condition)) {
        return true;
      }
    }
    return false;
  }

  /// Simple condition evaluator.
  /// Supports: leave_type, days, status comparisons.
  /// Example: "leave_type == 'al' && days <= 0.5"
  static bool _evaluateCondition(Leave leave, String conditionStr) {
    try {
      // Parse simple conditions (AND-separated)
      final parts = conditionStr.split('&&').map((s) => s.trim()).toList();

      for (final part in parts) {
        if (!_evaluateSingleCondition(leave, part)) return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static bool _evaluateSingleCondition(Leave leave, String condition) {
    // Pattern: "field operator value"
    final eqMatch = RegExp(r"(\w+)\s*==\s*'?(\w+\.?\d*)'?").firstMatch(condition);
    final lteMatch = RegExp(r"(\w+)\s*<=\s*(\d+\.?\d*)").firstMatch(condition);
    final gteMatch = RegExp(r"(\w+)\s*>=\s*(\d+\.?\d*)").firstMatch(condition);

    if (eqMatch != null) {
      final field = eqMatch.group(1)!;
      final value = eqMatch.group(2)!;
      return _getFieldValue(leave, field) == value;
    }

    if (lteMatch != null) {
      final field = lteMatch.group(1)!;
      final value = double.parse(lteMatch.group(2)!);
      final fieldVal = double.tryParse(_getFieldValue(leave, field));
      return fieldVal != null && fieldVal <= value;
    }

    if (gteMatch != null) {
      final field = gteMatch.group(1)!;
      final value = double.parse(gteMatch.group(2)!);
      final fieldVal = double.tryParse(_getFieldValue(leave, field));
      return fieldVal != null && fieldVal >= value;
    }

    return false;
  }

  static String _getFieldValue(Leave leave, String field) {
    return switch (field) {
      'leave_type' => leave.type.value,
      'days' => leave.days.toString(),
      'status' => leave.status.value,
      _ => '',
    };
  }
}
