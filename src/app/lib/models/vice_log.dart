import 'package:uuid/uuid.dart';

enum ViceType {
  alcohol,
  nicotine,
  marijuana,
  caffeine,
  other,
}

class ViceLog {
  final String id;
  final String userId;
  final ViceType viceType;
  final double quantity;
  final String unit;
  final String? notes;
  final int? moodBefore; // 1-10 scale
  final int? moodAfter; // 1-10 scale
  final DateTime createdAt;
  final String? locationContext; // 'home', 'social', 'work', etc.

  ViceLog({
    String? id,
    required this.userId,
    required this.viceType,
    required this.quantity,
    required this.unit,
    this.notes,
    this.moodBefore,
    this.moodAfter,
    DateTime? createdAt,
    this.locationContext,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'vice_type': viceType.name,
      'quantity': quantity,
      'unit': unit,
      'notes': notes,
      'mood_before': moodBefore,
      'mood_after': moodAfter,
      'created_at': createdAt.toIso8601String(),
      'location_context': locationContext,
    };
  }

  // Create from JSON
  factory ViceLog.fromJson(Map<String, dynamic> json) {
    return ViceLog(
      id: json['id'],
      userId: json['user_id'],
      viceType: ViceType.values.firstWhere(
        (e) => e.name == json['vice_type'],
        orElse: () => ViceType.other,
      ),
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'],
      notes: json['notes'],
      moodBefore: json['mood_before'],
      moodAfter: json['mood_after'],
      createdAt: DateTime.parse(json['created_at']),
      locationContext: json['location_context'],
    );
  }

  ViceLog copyWith({
    String? id,
    String? userId,
    ViceType? viceType,
    double? quantity,
    String? unit,
    String? notes,
    int? moodBefore,
    int? moodAfter,
    DateTime? createdAt,
    String? locationContext,
  }) {
    return ViceLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      viceType: viceType ?? this.viceType,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      notes: notes ?? this.notes,
      moodBefore: moodBefore ?? this.moodBefore,
      moodAfter: moodAfter ?? this.moodAfter,
      createdAt: createdAt ?? this.createdAt,
      locationContext: locationContext ?? this.locationContext,
    );
  }
}
