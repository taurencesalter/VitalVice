class HealthMetric {
  final String id;
  final String userId;
  final String metricType; // 'steps', 'heart_rate', 'sleep', etc.
  final double value;
  final String unit;
  final DateTime dateFrom;
  final DateTime dateTo;
  final String? source; // 'google_fit', 'fitbit', 'health_connect'
  final DateTime syncedAt;

  HealthMetric({
    required this.id,
    required this.userId,
    required this.metricType,
    required this.value,
    required this.unit,
    required this.dateFrom,
    required this.dateTo,
    this.source,
    DateTime? syncedAt,
  }) : syncedAt = syncedAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'metric_type': metricType,
      'value': value,
      'unit': unit,
      'date_from': dateFrom.toIso8601String(),
      'date_to': dateTo.toIso8601String(),
      'source': source,
      'synced_at': syncedAt.toIso8601String(),
    };
  }

  factory HealthMetric.fromJson(Map<String, dynamic> json) {
    return HealthMetric(
      id: json['id'],
      userId: json['user_id'],
      metricType: json['metric_type'],
      value: (json['value'] as num).toDouble(),
      unit: json['unit'],
      dateFrom: DateTime.parse(json['date_from']),
      dateTo: DateTime.parse(json['date_to']),
      source: json['source'],
      syncedAt: DateTime.parse(json['synced_at']),
    );
  }
}
