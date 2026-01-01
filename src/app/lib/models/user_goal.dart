import 'vice_log.dart';

enum GoalType {
  reduce,
  quit,
  moderate,
}

enum TargetPeriod {
  daily,
  weekly,
  monthly,
}

class UserGoal {
  final String id;
  final String userId;
  final GoalType goalType;
  final ViceType viceType;
  final double? targetQuantity;
  final String? targetUnit;
  final TargetPeriod targetPeriod;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime createdAt;

  UserGoal({
    required this.id,
    required this.userId,
    required this.goalType,
    required this.viceType,
    this.targetQuantity,
    this.targetUnit,
    required this.targetPeriod,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'goal_type': goalType.name,
      'vice_type': viceType.name,
      'target_quantity': targetQuantity,
      'target_unit': targetUnit,
      'target_period': targetPeriod.name,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserGoal.fromJson(Map<String, dynamic> json) {
    return UserGoal(
      id: json['id'],
      userId: json['user_id'],
      goalType: GoalType.values.firstWhere((e) => e.name == json['goal_type']),
      viceType: ViceType.values.firstWhere((e) => e.name == json['vice_type']),
      targetQuantity: json['target_quantity'] != null 
          ? (json['target_quantity'] as num).toDouble() 
          : null,
      targetUnit: json['target_unit'],
      targetPeriod: TargetPeriod.values.firstWhere(
        (e) => e.name == json['target_period'],
      ),
      startDate: DateTime.parse(json['start_date']),
      endDate: json['end_date'] != null 
          ? DateTime.parse(json['end_date']) 
          : null,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
