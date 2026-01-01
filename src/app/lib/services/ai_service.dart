import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/ai_config.dart';
import 'supabase_service.dart';

class AIService {
  final SupabaseService _supabaseService = SupabaseService();
  AIConfig? _activeConfig;

  /// Initialize AI service with user's active config
  Future<void> initialize() async {
    try {
      final configs = await _supabaseService.getAIConfigs();
      _activeConfig = configs.firstWhere(
        (config) => config.isActive,
        orElse: () => AIConfig(
          id: 'default',
          userId: _supabaseService.currentUser!.id,
          provider: AIProvider.openai,
        ),
      );
    } catch (e) {
      print('Error initializing AI service: $e');
    }
  }

  /// Get AI response based on user's configured provider
  Future<String> getWellnessInsight({
    required String userQuery,
    required Map<String, dynamic> userContext,
  }) async {
    if (_activeConfig == null) {
      await initialize();
    }

    switch (_activeConfig!.provider) {
      case AIProvider.openai:
        return _getOpenAIResponse(userQuery, userContext);
      case AIProvider.custom:
        return _getCustomAPIResponse(userQuery, userContext);
      case AIProvider.local:
        return _getLocalResponse(userQuery, userContext);
    }
  }

  /// Call OpenAI API via Supabase Edge Function
  Future<String> _getOpenAIResponse(
    String userQuery,
    Map<String, dynamic> userContext,
  ) async {
    try {
      // This would call a Supabase Edge Function that has OpenAI API key
      final response = await _supabaseService.sendChatMessage(
        userQuery,
        userContext,
      );
      return response;
    } catch (e) {
      return 'Unable to connect to AI service. Please try again.';
    }
  }

  /// Call custom user-provided API
  Future<String> _getCustomAPIResponse(
    String userQuery,
    Map<String, dynamic> userContext,
  ) async {
    if (_activeConfig?.apiEndpoint == null || _activeConfig?.apiKey == null) {
      return 'Custom AI provider not configured.';
    }

    try {
      final response = await http.post(
        Uri.parse(_activeConfig!.apiEndpoint!),
        headers: {
          'Authorization': 'Bearer ${_activeConfig!.apiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'query': userQuery,
          'context': userContext,
          'model': _activeConfig!.modelName ?? 'default',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] ?? 'No response received.';
      } else {
        return 'Error from custom AI provider: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error connecting to custom AI provider: $e';
    }
  }

  /// Use local AI model (e.g., Ollama, LLaMA)
  Future<String> _getLocalResponse(
    String userQuery,
    Map<String, dynamic> userContext,
  ) async {
    // Placeholder for local AI integration
    // In production, this would connect to a local model server
    return 'Local AI model response: $userQuery\n\nContext: ${userContext.toString()}';
  }

  /// Save AI configuration
  Future<void> saveAIConfig(AIConfig config) async {
    await _supabaseService.saveAIConfig(config);
    _activeConfig = config;
  }

  /// Get all AI configs for user
  Future<List<AIConfig>> getAIConfigs() async {
    return await _supabaseService.getAIConfigs();
  }

  /// Set active AI provider
  Future<void> setActiveProvider(String configId) async {
    await _supabaseService.setActiveAIConfig(configId);
    await initialize();
  }
}
