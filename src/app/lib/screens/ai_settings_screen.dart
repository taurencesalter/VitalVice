import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_service.dart';
import '../services/ai_service.dart';

class AISettingsScreen extends ConsumerStatefulWidget {
  const AISettingsScreen({super.key});

  @override
  ConsumerState<AISettingsScreen> createState() => _AISettingsScreenState();
}

class _AISettingsScreenState extends ConsumerState<AISettingsScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final AIService _aiService = AIService();

  String _selectedProvider = 'openai';
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _apiEndpointController = TextEditingController();
  final TextEditingController _modelNameController = TextEditingController();

  bool _isLoading = false;
  List<AIConfig> _configs = [];

  @override
  void initState() {
    super.initState();
    _loadConfigs();
  }

  Future<void> _loadConfigs() async {
    setState(() => _isLoading = true);
    try {
      final configs = await _aiService.getAIConfigs();
      setState(() => _configs = configs);
    } catch (e) {
      print('Error loading AI configs: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveConfig() async {
    if (_selectedProvider == 'custom' &&
        (_apiEndpointController.text.isEmpty || _apiKeyController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final config = AIConfig(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: _supabaseService.currentUser!.id,
        provider: _selectedProvider == 'openai'
            ? AIProvider.openai
            : _selectedProvider == 'custom'
                ? AIProvider.custom
                : AIProvider.local,
        apiKey: _apiKeyController.text.isNotEmpty ? _apiKeyController.text : null,
        apiEndpoint: _apiEndpointController.text.isNotEmpty
            ? _apiEndpointController.text
            : null,
        modelName: _modelNameController.text.isNotEmpty
            ? _modelNameController.text
            : null,
      );

      await _aiService.saveAIConfig(config);
      await _aiService.setActiveProvider(config.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI configuration saved')),
        );
        _apiKeyController.clear();
        _apiEndpointController.clear();
        _modelNameController.clear();
        await _loadConfigs();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving config: $e')),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Settings'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Card
                  Card(
                    color: colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info,
                                color: colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Choose your AI provider',
                                  style: TextStyle(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Use your own API key for free, or subscribe for OpenAI integration.',
                            style: TextStyle(
                              color: colorScheme.onPrimaryContainer,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Provider Selection
                  Text(
                    'AI Provider',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildProviderOption(
                    'OpenAI (Recommended)',
                    'openai',
                    'Uses OpenAI GPT-4 for best results\n(Requires subscription)',
                  ),
                  const SizedBox(height: 12),
                  _buildProviderOption(
                    'Custom API',
                    'custom',
                    'Use your own LLM API endpoint\n(Free)',
                  ),
                  const SizedBox(height: 12),
                  _buildProviderOption(
                    'Local Model',
                    'local',
                    'Run a local model (Ollama, LLaMA)\n(Free)',
                  ),
                  const SizedBox(height: 24),

                  // Configuration Fields
                  if (_selectedProvider == 'custom') ...[
                    Text(
                      'Custom API Configuration',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _apiEndpointController,
                      decoration: const InputDecoration(
                        labelText: 'API Endpoint',
                        hintText: 'https://api.example.com/chat',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _apiKeyController,
                      decoration: const InputDecoration(
                        labelText: 'API Key',
                        hintText: 'Your API key',
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _modelNameController,
                      decoration: const InputDecoration(
                        labelText: 'Model Name (Optional)',
                        hintText: 'e.g., gpt-4, claude-3',
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  if (_selectedProvider == 'local') ...[
                    Text(
                      'Local Model Setup',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'To use a local model:',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '1. Install Ollama or LLaMA\n2. Run your model locally\n3. Ensure it\'s accessible at localhost:11434\n4. VitalVice will connect automatically',
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _modelNameController,
                              decoration: const InputDecoration(
                                labelText: 'Model Name',
                                hintText: 'e.g., llama2, mistral',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveConfig,
                      child: const Text('Save Configuration'),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Active Configurations
                  if (_configs.isNotEmpty) ...[
                    Text(
                      'Active Configuration',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _configs.firstWhere((c) => c.isActive).provider
                                  .toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Status: Active',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildProviderOption(String title, String value, String description) {
    return GestureDetector(
      onTap: () => setState(() => _selectedProvider = value),
      child: Card(
        color: _selectedProvider == value
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Radio<String>(
                value: value,
                groupValue: _selectedProvider,
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() => _selectedProvider = newValue);
                  }
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _apiEndpointController.dispose();
    _modelNameController.dispose();
    super.dispose();
  }
}
