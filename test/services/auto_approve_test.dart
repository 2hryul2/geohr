import 'package:flutter_test/flutter_test.dart';
import 'package:geohrm_v2/core/services/auto_approve_service.dart';
import 'package:geohrm_v2/models/approval_template.dart';
import 'package:geohrm_v2/models/enums.dart';
import 'package:geohrm_v2/models/leave.dart';

Leave _leave({
  LeaveType type = LeaveType.al,
  int days = 1,
  LeaveStatus status = LeaveStatus.pending,
}) {
  return Leave(
    id: 'test',
    uid: 'user1',
    appliedDate: DateTime(2026, 3, 27),
    fromDate: DateTime(2026, 3, 28),
    toDate: DateTime(2026, 3, 28),
    type: type,
    status: status,
    days: days,
  );
}

void main() {
  group('AutoApproveService', () {
    test('half-day AL matches auto-approve condition', () {
      final result = AutoApproveService.shouldAutoApprove(
        leave: _leave(type: LeaveType.al, days: 0),
        conditions: [
          const AutoApproveCondition(
            condition: "leave_type == 'al' && days <= 0.5",
          ),
        ],
      );
      // days=0 <= 0.5 and type=al → true
      expect(result, isTrue);
    });

    test('multi-day AL does NOT match half-day condition', () {
      final result = AutoApproveService.shouldAutoApprove(
        leave: _leave(type: LeaveType.al, days: 3),
        conditions: [
          const AutoApproveCondition(
            condition: "leave_type == 'al' && days <= 0.5",
          ),
        ],
      );
      expect(result, isFalse);
    });

    test('ML type does NOT match AL condition', () {
      final result = AutoApproveService.shouldAutoApprove(
        leave: _leave(type: LeaveType.ml, days: 0),
        conditions: [
          const AutoApproveCondition(
            condition: "leave_type == 'al' && days <= 0.5",
          ),
        ],
      );
      expect(result, isFalse);
    });

    test('empty conditions returns false', () {
      final result = AutoApproveService.shouldAutoApprove(
        leave: _leave(),
        conditions: [],
      );
      expect(result, isFalse);
    });

    test('equality check for leave_type works', () {
      final result = AutoApproveService.shouldAutoApprove(
        leave: _leave(type: LeaveType.cl),
        conditions: [
          const AutoApproveCondition(condition: "leave_type == 'cl'"),
        ],
      );
      expect(result, isTrue);
    });

    test('gte comparison works', () {
      final result = AutoApproveService.shouldAutoApprove(
        leave: _leave(days: 5),
        conditions: [
          const AutoApproveCondition(condition: "days >= 3"),
        ],
      );
      expect(result, isTrue);
    });

    test('invalid condition returns false gracefully', () {
      final result = AutoApproveService.shouldAutoApprove(
        leave: _leave(),
        conditions: [
          const AutoApproveCondition(condition: "garbage!!!"),
        ],
      );
      expect(result, isFalse);
    });
  });
}
