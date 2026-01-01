import 'package:flutter/material.dart';
import '../services/backup_sync_service.dart';

class BackupSyncSettingsScreen extends StatefulWidget {
  const BackupSyncSettingsScreen({super.key});

  @override
  State<BackupSyncSettingsScreen> createState() => _BackupSyncSettingsScreenState();
}

class _BackupSyncSettingsScreenState extends State<BackupSyncSettingsScreen> {
  bool _autoBackupEnabled = true;
  String _backupFrequency = 'daily';
  bool _googleDriveConnected = false;
  bool _oneDriveConnected = false;
  double _storageUsedPercent = 27.2;
  List<Map<String, dynamic>> _backupHistory = [];

  @override
  void initState() {
    super.initState();
    _loadBackupSettings();
  }

  Future<void> _loadBackupSettings() async {
    final history = await BackupSyncService.getBackupHistory('user_id');
    final storage = await BackupSyncService.getStorageUsage('user_id');
    
    setState(() {
      _backupHistory = history;
      _storageUsedPercent = storage['storage_used_percent'] ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Sync'),
      ),
      body: ListView(
        children: [
          // Automatic Backup
          _buildSectionHeader('Automatic Backup'),
          SwitchListTile(
            title: const Text('Automatic Backups'),
            subtitle: const Text('Automatically backup your data'),
            value: _autoBackupEnabled,
            onChanged: (value) async {
              if (value) {
                await BackupSyncService.enableAutoBackup(
                  userId: 'user_id',
                  frequency: _backupFrequency,
                );
              } else {
                await BackupSyncService.disableAutoBackup('user_id');
              }
              setState(() => _autoBackupEnabled = value);
            },
          ),
          if (_autoBackupEnabled) ...[
            ListTile(
              title: const Text('Backup Frequency'),
              subtitle: Text(_backupFrequency.toUpperCase()),
              trailing: DropdownButton<String>(
                value: _backupFrequency,
                items: ['daily', 'weekly', 'monthly'].map((freq) {
                  return DropdownMenuItem(
                    value: freq,
                    child: Text(freq.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _backupFrequency = value);
                  }
                },
              ),
            ),
          ],
          const Divider(),

          // Cloud Storage Providers
          _buildSectionHeader('Cloud Storage'),
          ListTile(
            title: const Text('Google Drive'),
            subtitle: Text(_googleDriveConnected ? 'Connected' : 'Not connected'),
            trailing: Icon(
              _googleDriveConnected ? Icons.check_circle : Icons.circle_outlined,
              color: _googleDriveConnected ? Colors.green : Colors.grey,
            ),
            onTap: () async {
              if (!_googleDriveConnected) {
                await BackupSyncService.connectGoogleDrive('user_id');
                setState(() => _googleDriveConnected = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Connected to Google Drive')),
                );
              } else {
                await BackupSyncService.disconnectProvider(
                  userId: 'user_id',
                  provider: BackupSyncService.googleDriveProvider,
                );
                setState(() => _googleDriveConnected = false);
              }
            },
          ),
          ListTile(
            title: const Text('OneDrive'),
            subtitle: Text(_oneDriveConnected ? 'Connected' : 'Not connected'),
            trailing: Icon(
              _oneDriveConnected ? Icons.check_circle : Icons.circle_outlined,
              color: _oneDriveConnected ? Colors.green : Colors.grey,
            ),
            onTap: () async {
              if (!_oneDriveConnected) {
                await BackupSyncService.connectOneDrive('user_id');
                setState(() => _oneDriveConnected = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Connected to OneDrive')),
                );
              } else {
                await BackupSyncService.disconnectProvider(
                  userId: 'user_id',
                  provider: BackupSyncService.oneDriveProvider,
                );
                setState(() => _oneDriveConnected = false);
              }
            },
          ),
          const Divider(),

          // Storage Usage
          _buildSectionHeader('Storage Usage'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Storage Used'),
                    Text('${_storageUsedPercent.toStringAsFixed(1)}%'),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _storageUsedPercent / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _storageUsedPercent > 80 ? Colors.red : Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '2.7 GB of 10 GB used',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Divider(),

          // Backup History
          _buildSectionHeader('Backup History'),
          if (_backupHistory.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'No backups yet',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else
            ..._backupHistory.map((backup) {
              return ListTile(
                title: Text(backup['id']),
                subtitle: Text(
                  'Size: ${(backup['size_bytes'] / 1024 / 1024).toStringAsFixed(1)} MB',
                ),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text('Restore'),
                      onTap: () async {
                        await BackupSyncService.restoreFromBackup(
                          userId: 'user_id',
                          backupId: backup['id'],
                        );
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Backup restored')),
                          );
                        }
                      },
                    ),
                    PopupMenuItem(
                      child: const Text('Delete'),
                      onTap: () async {
                        await BackupSyncService.deleteBackup(
                          userId: 'user_id',
                          backupId: backup['id'],
                        );
                        _loadBackupSettings();
                      },
                    ),
                  ],
                ),
              );
            }).toList(),
          const Divider(),

          // Manual Backup
          _buildSectionHeader('Manual Backup'),
          ListTile(
            title: const Text('Backup Now'),
            subtitle: const Text('Create an immediate backup'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              final backupId = await BackupSyncService.createCloudBackup(
                userId: 'user_id',
                backupData: {
                  'vices': [],
                  'hydration': [],
                  'health_metrics': [],
                },
              );
              if (mounted && backupId != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Backup created: $backupId')),
                );
                _loadBackupSettings();
              }
            },
          ),
          const Divider(),

          // Data Export/Import
          _buildSectionHeader('Data Export & Import'),
          ListTile(
            title: const Text('Export Data'),
            subtitle: const Text('Export all data as JSON'),
            trailing: const Icon(Icons.download),
            onTap: () async {
              final jsonData = await BackupSyncService.exportDataAsJSON(
                userId: 'user_id',
                data: {
                  'vices': [],
                  'hydration': [],
                  'health_metrics': [],
                },
              );
              if (mounted && jsonData != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data exported')),
                );
              }
            },
          ),
          ListTile(
            title: const Text('Import Data'),
            subtitle: const Text('Import data from JSON file'),
            trailing: const Icon(Icons.upload),
            onTap: () {
              // Show file picker
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Select a JSON file to import')),
              );
            },
          ),
          const Divider(),

          // Sync Status
          _buildSectionHeader('Sync Status'),
          FutureBuilder<Map<String, dynamic>>(
            future: BackupSyncService.getSyncStatus('user_id'),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                );
              }
              
              final status = snapshot.data!;
              return Column(
                children: [
                  ListTile(
                    title: const Text('Sync Status'),
                    subtitle: Text(status['sync_status'] ?? 'Unknown'),
                    trailing: Icon(
                      status['sync_status'] == 'synced'
                          ? Icons.check_circle
                          : Icons.sync,
                      color: status['sync_status'] == 'synced'
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                  ListTile(
                    title: const Text('Last Sync'),
                    subtitle: Text(status['last_sync'] ?? 'Never'),
                  ),
                  ListTile(
                    title: const Text('Devices Synced'),
                    subtitle: Text('${status['devices_synced']} devices'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
        ],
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
}
