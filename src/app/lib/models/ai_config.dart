enum AIProvider {
  openai,
  custom,
  local,
}

class AIConfig {
  final String id;
  final String userId;
  final AIProvider provider;
  final String? apiKey; // For custom/OpenAI
  final String? apiEndpoint; // For custom providers
  final String? modelName; // e.g., 'gpt-4', 'llama-2'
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
      'provider': provider.name,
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
      provider: AIProvider.values.firstWhere(
        (e) => e.name == json['provider'],
        orElse: () => AIProvider.openai,
      ),
      apiKey: json['api_key'],
      apiEndpoint: json['api_endpoint'],
      modelName: json['model_name'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  AIConfig copyWith({
    String? id,
    String? userId,
    AIProvider? provider,
    String? apiKey,
    String? apiEndpoint,
    String? modelName,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return AIConfig(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      apiEndpoint: apiEndpoint ?? this.apiEndpoint,
      modelName: modelName ?? this.modelName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
