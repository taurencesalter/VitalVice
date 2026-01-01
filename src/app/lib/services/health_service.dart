import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/health_metric.dart';
import 'package:uuid/uuid.dart';

class HealthService {
  final Health _health = Health();
  final Uuid _uuid = const Uuid();

  // Health data types we want to track
  static const List<HealthDataType> _dataTypes = [
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.WATER,
  ];

  /// Request permissions for health data access
  Future<bool> requestPermissions() async {
    // Check if we have activity recognition permission (required for Health Connect)
    final activityStatus = await Permission.activityRecognition.request();
    
    if (!activityStatus.isGranted) {
      return false;
    }

    // Request Health Connect permissions
    final permissions = _dataTypes
        .map((type) => HealthDataAccess.READ)
        .toList();

    bool granted = false;
    
    try {
      granted = await _health.requestAuthorization(
        _dataTypes,
        permissions: permissions,
      );
    } catch (e) {
      print('Error requesting health permissions: $e');
      return false;
    }

    return granted;
  }

  /// Check if Health Connect is available on the device
  Future<bool> isHealthConnectAvailable() async {
    try {
      return await _health.isDataTypeAvailable(HealthDataType.STEPS);
    } catch (e) {
      return false;
    }
  }

  /// Fetch hydration data for the last N days
  Future<List<HealthMetric>> fetchHydrationData({
    required String userId,
    int days = 7,
  }) async {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));

    List<HealthDataPoint> healthData = [];

    try {
      healthData = await _health.getHealthDataFromTypes(
        startDate,
        now,
        [HealthDataType.WATER],
      );
    } catch (e) {
      print('Error fetching hydration data: $e');
      return [];
    }

    return healthData.map((dataPoint) {
      return HealthMetric(
        id: _uuid.v4(),
        userId: userId,
        metricType: 'hydration',
        value: _extractValue(dataPoint),
        unit: 'ml',
        dateFrom: dataPoint.dateFrom,
        dateTo: dataPoint.dateTo,
        source: dataPoint.sourceName ?? 'health_connect',
      );
    }).toList();
  }

  /// Fetch health data for the last N days
  Future<List<HealthMetric>> fetchHealthData({
    required String userId,
    int days = 7,
  }) async {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));

    List<HealthDataPoint> healthData = [];

    try {
      healthData = await _health.getHealthDataFromTypes(
        startDate,
        now,
        _dataTypes,
      );
    } catch (e) {
      print('Error fetching health data: $e');
      return [];
    }

    // Convert to our HealthMetric model
    return healthData.map((dataPoint) {
      return HealthMetric(
        id: _uuid.v4(),
        userId: userId,
        metricType: _mapHealthDataType(dataPoint.type),
        value: _extractValue(dataPoint),
        unit: dataPoint.unit.name,
        dateFrom: dataPoint.dateFrom,
        dateTo: dataPoint.dateTo,
        source: dataPoint.sourceName ?? 'health_connect',
      );
    }).toList();
  }

  /// Map Health package data types to our metric type strings
  String _mapHealthDataType(HealthDataType type) {
    switch (type) {
      case HealthDataType.STEPS:
        return 'steps';
      case HealthDataType.HEART_RATE:
        return 'heart_rate';
      case HealthDataType.RESTING_HEART_RATE:
        return 'resting_heart_rate';
      case HealthDataType.SLEEP_ASLEEP:
        return 'sleep_duration';
      case HealthDataType.ACTIVE_ENERGY_BURNED:
        return 'active_calories';
      case HealthDataType.BLOOD_OXYGEN:
        return 'blood_oxygen';
      case HealthDataType.WATER:
        return 'hydration';
      default:
        return type.name.toLowerCase();
    }
  }

  /// Extract numeric value from health data point
  double _extractValue(HealthDataPoint dataPoint) {
    final value = dataPoint.value;
    
    if (value is NumericHealthValue) {
      return value.numericValue.toDouble();
    } else if (value is WorkoutHealthValue) {
      return value.totalEnergyBurned?.toDouble() ?? 0.0;
    }
    
    return 0.0;
  }

  /// Get aggregated data for a specific metric type
  Future<Map<DateTime, double>> getAggregatedData({
    required HealthDataType dataType,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final data = await _health.getHealthDataFromTypes(
        startDate,
        endDate,
        [dataType],
      );

      // Group by date and calculate daily averages/sums
      final Map<DateTime, List<double>> groupedData = {};
      
      for (var point in data) {
        final date = DateTime(
          point.dateFrom.year,
          point.dateFrom.month,
          point.dateFrom.day,
        );
        
        groupedData.putIfAbsent(date, () => []);
        groupedData[date]!.add(_extractValue(point));
      }

      // Calculate averages
      return groupedData.map((date, values) {
        final average = values.reduce((a, b) => a + b) / values.length;
        return MapEntry(date, average);
      });
    } catch (e) {
      print('Error getting aggregated data: $e');
      return {};
    }
  }
}
