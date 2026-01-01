import 'package:flutter/material.dart';
import '../services/wear_os_service.dart';

class WatchManagementScreen extends StatefulWidget {
  const WatchManagementScreen({super.key});

  @override
  State<WatchManagementScreen> createState() => _WatchManagementScreenState();
}

class _WatchManagementScreenState extends State<WatchManagementScreen> {
  List<Map<String, dynamic>> _pairedWatches = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPairedWatches();
  }

  Future<void> _loadPairedWatches() async {
    final watches = await WearOSService.getPairedWatches('user_id');
    setState(() {
      _pairedWatches = watches;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Watch Management'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                // Pair New Watch
                _buildSectionHeader('Pair New Watch'),
                ListTile(
                  title: const Text('Pair Watch'),
                  subtitle: const Text('Add a new Android Watch'),
                  trailing: const Icon(Icons.add),
                  onTap: _showPairWatchDialog,
                ),
                const Divider(),

                // Paired Watches
                _buildSectionHeader('Paired Watches'),
                if (_pairedWatches.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'No watches paired yet',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  )
                else
                  ..._pairedWatches.map((watch) {
                    return _buildWatchCard(watch);
                  }).toList(),
                const Divider(),

                // Watch Features
                _buildSectionHeader('Watch Features'),
                ListTile(
                  title: const Text('Quick Hydration Log'),
                  subtitle: const Text('Log water intake from your watch'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Feature enabled on watch')),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Vice Tracking'),
                  subtitle: const Text('Track habits from your watch'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Feature enabled on watch')),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Health Metrics'),
                  subtitle: const Text('View health data on your watch'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Feature enabled on watch')),
                    );
                  },
                ),
                const Divider(),

                // Watch App
                _buildSectionHeader('Watch App'),
                ListTile(
                  title: const Text('App Version'),
                  subtitle: const Text('1.0.0'),
                  trailing: const Icon(Icons.info),
                ),
                ListTile(
                  title: const Text('Check for Updates'),
                  subtitle: const Text('Update watch app'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () async {
                    if (_pairedWatches.isNotEmpty) {
                      await WearOSService.updateWatchApp(
                        watchDeviceId: _pairedWatches[0]['device_id'],
                        newVersion: '1.0.1',
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Watch app updated')),
                        );
                      }
                    }
                  },
                ),
                const Divider(),

                // Sync Settings
                _buildSectionHeader('Sync Settings'),
                ListTile(
                  title: const Text('Auto Sync'),
                  subtitle: const Text('Automatically sync data with watch'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    // Show auto sync options
                  },
                ),
                ListTile(
                  title: const Text('Sync Now'),
                  subtitle: const Text('Manually sync data'),
                  trailing: const Icon(Icons.sync),
                  onTap: () async {
                    if (_pairedWatches.isNotEmpty) {
                      final status = await WearOSService.getWatchSyncStatus(
                        _pairedWatches[0]['device_id'],
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Sync status: ${status['sync_status']}'),
                          ),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }

  Widget _buildWatchCard(Map<String, dynamic> watch) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        watch['name'] ?? 'Unknown Watch',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        watch['model'] ?? 'Unknown Model',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  watch['is_connected'] ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                  color: watch['is_connected'] ? Colors.blue : Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Battery',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text('${watch['battery_percent']}%'),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OS Version',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(watch['os_version'] ?? 'Unknown'),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last Sync',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text('5 min ago'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    await WearOSService.sendNotificationToWatch(
                      watchDeviceId: watch['device_id'],
                      title: 'Test',
                      message: 'Test notification',
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Notification sent')),
                      );
                    }
                  },
                  icon: const Icon(Icons.notifications),
                  label: const Text('Test'),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await WearOSService.unpairWatch(
                      userId: 'user_id',
                      watchDeviceId: watch['device_id'],
                    );
                    _loadPairedWatches();
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Unpair'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _showPairWatchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pair Android Watch'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '1. Make sure your watch is nearby\n'
                '2. Open VitalVice on your watch\n'
                '3. Scan the QR code below:',
              ),
              const SizedBox(height: 16),
              Container(
                width: 200,
                height: 200,
                color: Colors.grey[300],
                child: const Center(
                  child: Text('QR Code Placeholder'),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Or enter the pairing code:'),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  hintText: '123456',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await WearOSService.pairWatch(
                phoneDeviceId: 'phone_device_id',
                watchDeviceId: 'watch_device_id',
              );
              if (mounted) {
                Navigator.pop(context);
                _loadPairedWatches();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Watch paired successfully')),
                );
              }
            },
            child: const Text('Pair'),
          ),
        ],
      ),
    );
  }
}
