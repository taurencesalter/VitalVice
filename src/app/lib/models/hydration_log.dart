import 'package:uuid/uuid.dart';

class HydrationLog {
  final String id;
  final String userId;
  final double milliliters; // Amount of water consumed
  final String? source; // 'manual', 'health_connect', 'reminder'
  final DateTime timestamp;
  final String? notes;

  HydrationLog({
    String? id,
    required this.userId,
    required this.milliliters,
    this.source = 'manual',
    DateTime? timestamp,
    this.notes,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'milliliters': milliliters,
      'source': source,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  factory HydrationLog.fromJson(Map<String, dynamic> json) {
    return HydrationLog(
      id: json['id'],
      userId: json['user_id'],
      milliliters: (json['milliliters'] as num).toDouble(),
      source: json['source'],
      timestamp: DateTime.parse(json['timestamp']),
      notes: json['notes'],
    );
  }

  HydrationLog copyWith({
    String? id,
    String? userId,
    double? milliliters,
    String? source,
    DateTime? timestamp,
    String? notes,
  }) {
    return HydrationLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      milliliters: milliliters ?? this.milliliters,
      source: source ?? this.source,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
    );
  }
}

class HydrationGoal {
  final String id;
  final String userId;
  final double dailyTargetMl; // e.g., 2000 ml (2 liters)
  final bool isActive;
  final DateTime createdAt;

  HydrationGoal({
    String? id,
    required this.userId,
    required this.dailyTargetMl,
    this.isActive = true,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'daily_target_ml': dailyTargetMl,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory HydrationGoal.fromJson(Map<String, dynamic> json) {
    return HydrationGoal(
      id: json['id'],
      userId: json['user_id'],
      dailyTargetMl: (json['daily_target_ml'] as num).toDouble(),
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
