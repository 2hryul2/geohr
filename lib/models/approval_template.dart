import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class ApprovalTemplateStep {
  final String role; // 'direct_manager', 'hr', or specific uid
  final bool required;

  const ApprovalTemplateStep({
    required this.role,
    this.required = true,
  });

  factory ApprovalTemplateStep.fromJson(Map<String, dynamic> json) {
    return ApprovalTemplateStep(
      role: json['role'] as String? ?? '',
      required: json['required'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role,
        'required': required,
      };
}

class AutoApproveCondition {
  final String condition;
  final String skipTo;

  const AutoApproveCondition({
    required this.condition,
    this.skipTo = 'auto_approved',
  });

  factory AutoApproveCondition.fromJson(Map<String, dynamic> json) {
    return AutoApproveCondition(
      condition: json['condition'] as String? ?? '',
      skipTo: json['skipTo'] as String? ?? 'auto_approved',
    );
  }

  Map<String, dynamic> toJson() => {
        'condition': condition,
        'skipTo': skipTo,
      };
}

class ApprovalTemplate {
  final String id;
  final String name;
  final ApprovalRequestType targetType;
  final List<ApprovalTemplateStep> steps;
  final List<AutoApproveCondition> autoApproveConditions;

  const ApprovalTemplate({
    required this.id,
    required this.name,
    required this.targetType,
    this.steps = const [],
    this.autoApproveConditions = const [],
  });

  factory ApprovalTemplate.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ApprovalTemplate(
      id: doc.id,
      name: data['name'] as String? ?? '',
      targetType: ApprovalRequestType.fromString(
          data['targetType'] as String? ?? 'leave'),
      steps: (data['steps'] as List<dynamic>?)
              ?.map((e) =>
                  ApprovalTemplateStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      autoApproveConditions:
          (data['autoApproveConditions'] as List<dynamic>?)
                  ?.map((e) => AutoApproveCondition.fromJson(
                      e as Map<String, dynamic>))
                  .toList() ??
              const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'targetType': targetType.value,
        'steps': steps.map((e) => e.toJson()).toList(),
        'autoApproveConditions':
            autoApproveConditions.map((e) => e.toJson()).toList(),
      };
}
