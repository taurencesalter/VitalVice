import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_service.dart';

class HydrationScreen extends ConsumerStatefulWidget {
  const HydrationScreen({super.key});

  @override
  ConsumerState<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends ConsumerState<HydrationScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _amountController = TextEditingController();
  
  double _dailyTotal = 0;
  double _dailyGoal = 2000; // Default 2 liters
  List<Map<String, dynamic>> _todayLogs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHydrationData();
  }

  Future<void> _loadHydrationData() async {
    setState(() => _isLoading = true);
    try {
      final logs = await _supabaseService.getHydrationLogs();
      final today = DateTime.now();
      
      _todayLogs = logs
          .where((log) {
            final logDate = DateTime.parse(log['timestamp']);
            return logDate.year == today.year &&
                logDate.month == today.month &&
                logDate.day == today.day;
          })
          .toList();

      _dailyTotal = _todayLogs.fold<double>(
        0,
        (sum, log) => sum + (log['milliliters'] as num).toDouble(),
      );
    } catch (e) {
      print('Error loading hydration data: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _logWater(double ml) async {
    try {
      await _supabaseService.logHydration(
        milliliters: ml,
        source: 'manual',
      );
      _amountController.clear();
      await _loadHydrationData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logged $ml ml of water')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error logging water: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final progress = (_dailyTotal / _dailyGoal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hydration Tracking'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Daily Progress Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Today\'s Hydration',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_dailyTotal.toStringAsFixed(0)} / ${_dailyGoal.toStringAsFixed(0)} ml',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 12,
                              backgroundColor: colorScheme.surfaceVariant,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                progress >= 1.0
                                    ? Colors.green
                                    : colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${(progress * 100).toStringAsFixed(0)}% of daily goal',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Quick Log Buttons
                  Text(
                    'Quick Log',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      _buildQuickLogButton('250 ml', 250),
                      _buildQuickLogButton('500 ml', 500),
                      _buildQuickLogButton('750 ml', 750),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Custom Amount
                  Text(
                    'Custom Amount',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Enter amount (ml)',
                            suffixText: 'ml',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          final amount = double.tryParse(_amountController.text);
                          if (amount != null && amount > 0) {
                            _logWater(amount);
                          }
                        },
                        child: const Text('Log'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Today's Logs
                  Text(
                    'Today\'s Logs',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (_todayLogs.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          'No logs yet. Start hydrating!',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _todayLogs.length,
                      itemBuilder: (context, index) {
                        final log = _todayLogs[index];
                        final time = DateTime.parse(log['timestamp']);
                        return ListTile(
                          leading: Icon(
                            Icons.local_drink,
                            color: colorScheme.primary,
                          ),
                          title: Text('${log['milliliters']} ml'),
                          subtitle: Text(
                            '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
                          ),
                          trailing: Text(
                            log['source'] ?? 'manual',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildQuickLogButton(String label, double ml) {
    return ElevatedButton(
      onPressed: () => _logWater(ml),
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.local_drink),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
