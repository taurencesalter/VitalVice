import 'package:flutter/material.dart';
import '../services/index.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotificationsEnabled = true;
  bool _analyticsEnabled = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Account Settings
          _buildSectionHeader('Account'),
          ListTile(
            title: const Text('Profile'),
            subtitle: const Text('Manage your profile information'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Billing & Subscription'),
            subtitle: const Text('Manage your subscription plan'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Payment Methods'),
            subtitle: const Text('Add or update payment methods'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {},
          ),
          const Divider(),

          // Notifications
          _buildSectionHeader('Notifications'),
          SwitchListTile(
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive hydration and habit reminders'),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() => _notificationsEnabled = value);
            },
          ),
          SwitchListTile(
            title: const Text('Email Notifications'),
            subtitle: const Text('Weekly summaries and alerts'),
            value: _emailNotificationsEnabled,
            onChanged: (value) {
              setState(() => _emailNotificationsEnabled = value);
            },
          ),
          const Divider(),

          // Health & Privacy
          _buildSectionHeader('Health & Privacy'),
          ListTile(
            title: const Text('Health Connect Permissions'),
            subtitle: const Text('Manage health data access'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            subtitle: const Text('View our privacy policy'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              final policy = await ComplianceService.getPrivacyPolicy();
              if (mounted && policy != null) {
                _showDialog('Privacy Policy', policy);
              }
            },
          ),
          ListTile(
            title: const Text('Terms of Service'),
            subtitle: const Text('View our terms'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              final terms = await ComplianceService.getTermsOfService();
              if (mounted && terms != null) {
                _showDialog('Terms of Service', terms);
              }
            },
          ),
          ListTile(
            title: const Text('Export My Data'),
            subtitle: const Text('Download all your data (GDPR)'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              final requestId = await ComplianceService.requestDataExport('user_id');
              if (mounted && requestId != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Data export requested: $requestId'),
                  ),
                );
              }
            },
          ),
          ListTile(
            title: const Text('Delete Account'),
            subtitle: const Text('Permanently delete your account'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              _showDeleteAccountDialog();
            },
          ),
          const Divider(),

          // AI & Features
          _buildSectionHeader('AI & Features'),
          ListTile(
            title: const Text('AI Coach Settings'),
            subtitle: const Text('Configure AI provider and preferences'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              // Navigate to AI settings screen
            },
          ),
          ListTile(
            title: const Text('Feature Flags'),
            subtitle: const Text('View available features'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              final flags = await FeatureFlagsService.getAllFeatureFlags();
              if (mounted) {
                _showFlagsDialog(flags);
              }
            },
          ),
          const Divider(),

          // Analytics & Monitoring
          _buildSectionHeader('Analytics & Monitoring'),
          SwitchListTile(
            title: const Text('Analytics'),
            subtitle: const Text('Help us improve by sharing usage data'),
            value: _analyticsEnabled,
            onChanged: (value) {
              setState(() => _analyticsEnabled = value);
            },
          ),
          ListTile(
            title: const Text('Support & Help'),
            subtitle: const Text('Contact our support team'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              await IntercomService.showMessenger();
            },
          ),
          ListTile(
            title: const Text('System Status'),
            subtitle: const Text('Check service status'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              final status = await MonitoringService.getServiceStatus();
              if (mounted) {
                _showStatusDialog(status);
              }
            },
          ),
          const Divider(),

          // Appearance
          _buildSectionHeader('Appearance'),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme'),
            value: _darkMode,
            onChanged: (value) {
              setState(() => _darkMode = value);
            },
          ),
          const Divider(),

          // About
          _buildSectionHeader('About'),
          ListTile(
            title: const Text('App Version'),
            subtitle: const Text('VitalVice v1.0.0'),
            trailing: const Icon(Icons.info),
          ),
          ListTile(
            title: const Text('About VitalVice'),
            subtitle: const Text('Learn more about our mission'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Debug Info'),
            subtitle: const Text('View system information'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () async {
              final status = await VitalViceServices.getServicesStatus();
              if (mounted) {
                _showDebugDialog(status);
              }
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

  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(content),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFlagsDialog(Map<String, bool> flags) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Feature Flags'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: flags.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key),
                    Chip(
                      label: Text(e.value ? 'Enabled' : 'Disabled'),
                      backgroundColor: e.value ? Colors.green : Colors.grey,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showStatusDialog(Map<String, dynamic> status) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Service Status'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Overall: ${status['overall_status']}'),
              const SizedBox(height: 16),
              const Text('Services:'),
              ...(status['services'] as Map<String, dynamic>).entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key),
                      Text(e.value, style: const TextStyle(color: Colors.green)),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDebugDialog(Map<String, dynamic> status) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Information'),
        content: SingleChildScrollView(
          child: Text(status.toString()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone. '
          'Your data will be permanently deleted after 30 days.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await ComplianceService.requestAccountDeletion('user_id');
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Account deletion requested. You will be logged out.'),
                  ),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
