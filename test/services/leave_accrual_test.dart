import 'package:flutter_test/flutter_test.dart';
import 'package:geohrm_v2/core/services/leave_accrual_service.dart';
import 'package:geohrm_v2/models/employee.dart';
import 'package:geohrm_v2/models/enums.dart';
import 'package:geohrm_v2/models/leave_rule.dart';

Employee _employee({DateTime? joinDate}) {
  return Employee(
    uid: 'user1',
    name: 'Test User',
    joinDate: joinDate ?? DateTime(2024, 3, 15),
  );
}

LeaveRule _rule({
  LeaveAccrualType accrualType = LeaveAccrualType.annual,
  int grantDays = 15,
  Map<String, dynamic> conditions = const {},
}) {
  return LeaveRule(
    id: 'rule1',
    name: 'Test Rule',
    leaveType: LeaveType.al,
    accrualType: accrualType,
    grantDays: grantDays,
    conditions: conditions,
    isActive: true,
  );
}

void main() {
  group('LeaveAccrualService', () {
    test('annual rule applies on Jan 1', () {
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(),
        rules: [_rule(accrualType: LeaveAccrualType.annual)],
        referenceDate: DateTime(2026, 1, 1),
      );
      expect(results.length, 1);
      expect(results[0].grantDays, 15);
      expect(results[0].leaveType, LeaveType.al);
    });

    test('annual rule does NOT apply on other dates', () {
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(),
        rules: [_rule(accrualType: LeaveAccrualType.annual)],
        referenceDate: DateTime(2026, 3, 15),
      );
      expect(results, isEmpty);
    });

    test('monthly rule applies on 1st of month', () {
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(),
        rules: [_rule(accrualType: LeaveAccrualType.monthly, grantDays: 1)],
        referenceDate: DateTime(2026, 5, 1),
      );
      expect(results.length, 1);
      expect(results[0].grantDays, 1);
    });

    test('monthly rule does NOT apply on other days', () {
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(),
        rules: [_rule(accrualType: LeaveAccrualType.monthly)],
        referenceDate: DateTime(2026, 5, 15),
      );
      expect(results, isEmpty);
    });

    test('anniversary rule applies on join date', () {
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(joinDate: DateTime(2024, 3, 15)),
        rules: [_rule(accrualType: LeaveAccrualType.onJoinAnniversary)],
        referenceDate: DateTime(2026, 3, 15),
      );
      expect(results.length, 1);
    });

    test('anniversary rule does NOT apply on other dates', () {
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(joinDate: DateTime(2024, 3, 15)),
        rules: [_rule(accrualType: LeaveAccrualType.onJoinAnniversary)],
        referenceDate: DateTime(2026, 6, 15),
      );
      expect(results, isEmpty);
    });

    test('minTenureMonths condition filters correctly', () {
      // Employee joined 6 months ago, rule requires 12
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(joinDate: DateTime(2025, 9, 15)),
        rules: [
          _rule(
            accrualType: LeaveAccrualType.monthly,
            conditions: {'minTenureMonths': 12},
          ),
        ],
        referenceDate: DateTime(2026, 3, 1),
      );
      expect(results, isEmpty);
    });

    test('minTenureMonths passes when tenure sufficient', () {
      // Employee joined 24 months ago, rule requires 12
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(joinDate: DateTime(2024, 3, 1)),
        rules: [
          _rule(
            accrualType: LeaveAccrualType.monthly,
            conditions: {'minTenureMonths': 12},
          ),
        ],
        referenceDate: DateTime(2026, 3, 1),
      );
      expect(results.length, 1);
    });

    test('inactive rules are skipped', () {
      final results = LeaveAccrualService.calculateAccruals(
        employee: _employee(),
        rules: [
          LeaveRule(
            id: 'inactive',
            name: 'Inactive',
            isActive: false,
            accrualType: LeaveAccrualType.annual,
          ),
        ],
        referenceDate: DateTime(2026, 1, 1),
      );
      expect(results, isEmpty);
    });
  });

  group('LeaveAccrualService - Expiry', () {
    test('shouldExpire returns true after expiry period', () {
      final result = LeaveAccrualService.shouldExpire(
        grantDate: DateTime(2025, 1, 1),
        expiryMonths: 12,
        checkDate: DateTime(2026, 2, 1),
      );
      expect(result, isTrue);
    });

    test('shouldExpire returns false before expiry', () {
      final result = LeaveAccrualService.shouldExpire(
        grantDate: DateTime(2025, 6, 1),
        expiryMonths: 12,
        checkDate: DateTime(2026, 3, 1),
      );
      expect(result, isFalse);
    });

    test('shouldWarnExpiry returns true in warning window', () {
      final result = LeaveAccrualService.shouldWarnExpiry(
        grantDate: DateTime(2025, 1, 1),
        expiryMonths: 12,
        notifyBeforeDays: 30,
        checkDate: DateTime(2025, 12, 15),
      );
      expect(result, isTrue);
    });

    test('shouldWarnExpiry returns false outside window', () {
      final result = LeaveAccrualService.shouldWarnExpiry(
        grantDate: DateTime(2025, 1, 1),
        expiryMonths: 12,
        notifyBeforeDays: 30,
        checkDate: DateTime(2025, 6, 1),
      );
      expect(result, isFalse);
    });
  });
}
