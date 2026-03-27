import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class PromotionRule {
  final int notifyBeforeDays;
  final String message;

  const PromotionRule({
    this.notifyBeforeDays = 30,
    this.message = '연차 소멸 예정',
  });

  factory PromotionRule.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PromotionRule();
    return PromotionRule(
      notifyBeforeDays: (json['notifyBeforeDays'] as num?)?.toInt() ?? 30,
      message: json['message'] as String? ?? '연차 소멸 예정',
    );
  }

  Map<String, dynamic> toJson() => {
        'notifyBeforeDays': notifyBeforeDays,
        'message': message,
      };
}

class LeaveRule {
  final String id;
  final String name;
  final LeaveType leaveType;
  final LeaveAccrualType accrualType;
  final Map<String, dynamic> conditions;
  final int grantDays;
  final int maxCarryover;
  final int expiryMonths;
  final PromotionRule promotionRule;
  final bool isActive;

  const LeaveRule({
    required this.id,
    required this.name,
    this.leaveType = LeaveType.al,
    this.accrualType = LeaveAccrualType.annual,
    this.conditions = const {},
    this.grantDays = 15,
    this.maxCarryover = 5,
    this.expiryMonths = 12,
    this.promotionRule = const PromotionRule(),
    this.isActive = true,
  });

  factory LeaveRule.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return LeaveRule(
      id: doc.id,
      name: data['name'] as String? ?? '',
      leaveType:
          LeaveType.fromString(data['leaveType'] as String? ?? 'al'),
      accrualType: LeaveAccrualType.fromString(
          data['accrualType'] as String? ?? 'annual'),
      conditions:
          (data['conditions'] as Map<String, dynamic>?) ?? const {},
      grantDays: (data['grantDays'] as num?)?.toInt() ?? 15,
      maxCarryover: (data['maxCarryover'] as num?)?.toInt() ?? 5,
      expiryMonths: (data['expiryMonths'] as num?)?.toInt() ?? 12,
      promotionRule: PromotionRule.fromJson(
          data['promotionRule'] as Map<String, dynamic>?),
      isActive: data['isActive'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'leaveType': leaveType.value,
        'accrualType': accrualType.value,
        'conditions': conditions,
        'grantDays': grantDays,
        'maxCarryover': maxCarryover,
        'expiryMonths': expiryMonths,
        'promotionRule': promotionRule.toJson(),
        'isActive': isActive,
      };
}
