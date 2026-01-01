import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vice_log.dart';
import '../models/health_metric.dart';
import '../models/user_goal.dart';
import '../models/ai_config.dart';

import 'package:uuid/uuid.dart';

class AIConfig {
  final String id;
  final String userId;
  final String provider;
  final String? apiKey;
  final String? apiEndpoint;
  final String? modelName;
  final bool isActive;
  final DateTime createdAt;

  AIConfig({
    required this.id,
    required this.userId,
    required this.provider,
    this.apiKey,
    this.apiEndpoint,
    this.modelName,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'provider': provider,
      'api_key': apiKey,
      'api_endpoint': apiEndpoint,
      'model_name': modelName,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AIConfig.fromJson(Map<String, dynamic> json) {
    return AIConfig(
      id: json['id'],
      userId: json['user_id'],
      provider: json['provider'],
      apiKey: json['api_key'],
      apiEndpoint: json['api_endpoint'],
      modelName: json['model_name'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Auth Methods
  Future<AuthResponse> signUp(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // Vice Log Methods
  Future<List<ViceLog>> getViceLogs({int limit = 50}) async {
    final response = await _client
        .from('vice_logs')
        .select()
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List).map((json) => ViceLog.fromJson(json)).toList();
  }

  Future<ViceLog> createViceLog(ViceLog log) async {
    final response = await _client
        .from('vice_logs')
        .insert(log.toJson())
        .select()
        .single();

    return ViceLog.fromJson(response);
  }

  Future<void> updateViceLog(ViceLog log) async {
    await _client.from('vice_logs').update(log.toJson()).eq('id', log.id);
  }

  Future<void> deleteViceLog(String id) async {
    await _client.from('vice_logs').delete().eq('id', id);
  }

  // Health Metrics Methods
  Future<List<HealthMetric>> getHealthMetrics({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await _client
        .from('health_metrics')
        .select()
        .eq('user_id', currentUser!.id)
        .gte('date_from', startDate.toIso8601String())
        .lte('date_to', endDate.toIso8601String())
        .order('date_from', ascending: false);

    return (response as List)
        .map((json) => HealthMetric.fromJson(json))
        .toList();
  }

  Future<void> syncHealthMetrics(List<HealthMetric> metrics) async {
    final jsonList = metrics.map((m) => m.toJson()).toList();
    await _client.from('health_metrics').upsert(jsonList);
  }

  // User Goals Methods
  Future<List<UserGoal>> getActiveGoals() async {
    final response = await _client
        .from('user_goals')
        .select()
        .eq('user_id', currentUser!.id)
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (response as List).map((json) => UserGoal.fromJson(json)).toList();
  }

  Future<UserGoal> createGoal(UserGoal goal) async {
    final response = await _client
        .from('user_goals')
        .insert(goal.toJson())
        .select()
        .single();

    return UserGoal.fromJson(response);
  }

  Future<void> updateGoal(UserGoal goal) async {
    await _client.from('user_goals').update(goal.toJson()).eq('id', goal.id);
  }

  // Hydration Methods
  Future<List<Map<String, dynamic>>> getHydrationLogs({int limit = 50}) async {
    final response = await _client
        .from('hydration_logs')
        .select()
        .eq('user_id', currentUser!.id)
        .order('timestamp', ascending: false)
        .limit(limit);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> logHydration({
    required double milliliters,
    String source = 'manual',
    String? notes,
  }) async {
    await _client.from('hydration_logs').insert({
      'user_id': currentUser!.id,
      'milliliters': milliliters,
      'source': source,
      'timestamp': DateTime.now().toIso8601String(),
      'notes': notes,
    });
  }

  // AI Configuration Methods
  Future<void> saveAIConfig(Map<String, dynamic> config) async {
    await _client.from('ai_configs').upsert(config);
  }

  Future<List<AIConfig>> getAIConfigs() async {
    final response = await _client
        .from('ai_configs')
        .select()
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => AIConfig.fromJson(json))
        .toList();
  }

  Future<void> setActiveAIConfig(String configId) async {
    // Deactivate all configs
    await _client
        .from('ai_configs')
        .update({'is_active': false})
        .eq('user_id', currentUser!.id);

    // Activate the selected one
    await _client
        .from('ai_configs')
        .update({'is_active': true})
        .eq('id', configId);
  }

  Future<String> sendChatMessage(
    String message,
    Map<String, dynamic> context,
  ) async {
    try {
      final response = await _client.functions.invoke('chat-with-ai', body: {
        'message': message,
        'context': context,
      });

      if (response.status == 200 && response.data != null) {
        return response.data['response'] as String;
      } else {
        return "Could not generate a response. Please try again.";
      }
    } catch (e) {
      return "An error occurred while connecting to the AI service.";
    }
  }

  // AI Insights
  Future<String> getAIInsight() async {
    try {
      final response = await _client.functions.invoke('get-ai-insight');
      
      if (response.status == 200 && response.data != null) {
        return response.data['insight'] as String;
      } else {
        return "Could not generate an insight today. Please try again later.";
      }
    } catch (e) {
      return "An error occurred while connecting to the AI service.";
    }
  }

  Future<List<Map<String, dynamic>>> getWeeklyInsights() async {
    try {
      final response = await _client.functions.invoke('generate-insights');
      
      if (response.status == 200 && response.data != null) {
        return List<Map<String, dynamic>>.from(
          response.data['insights'] ?? [],
        );
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
