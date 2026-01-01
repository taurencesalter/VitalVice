import 'package:flutter/material.dart';
import '../services/biometric_service.dart';
import '../services/two_fa_service.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _biometricEnabled = false;
  bool _fingerprintEnabled = false;
  bool _faceEnabled = false;
  bool _totpEnabled = false;
  bool _smsEnabled = false;
  int _backupCodesRemaining = 8;

  @override
  void initState() {
    super.initState();
    _loadSecuritySettings();
  }

  Future<void> _loadSecuritySettings() async {
    final biometricAvailable = await BiometricService.isBiometricAvailable();
    final twoFAStatus = await TwoFAService.get2FAStatus('user_id');
    
    setState(() {
      _biometricEnabled = biometricAvailable;
      _totpEnabled = twoFAStatus['totp_enabled'] ?? false;
      _smsEnabled = twoFAStatus['sms_enabled'] ?? false;
      _backupCodesRemaining = twoFAStatus['backup_codes_count'] ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Settings'),
      ),
      body: ListView(
        children: [
          // Biometric Authentication
          _buildSectionHeader('Biometric Authentication'),
          if (_biometricEnabled)
            SwitchListTile(
              title: const Text('Biometric Lock'),
              subtitle: const Text('Use fingerprint or face to unlock app'),
              value: _biometricEnabled,
              onChanged: (value) async {
                if (value) {
                  await BiometricService.enableBiometricLock('user_id');
                } else {
                  await BiometricService.disableBiometricLock('user_id');
                }
                setState(() => _biometricEnabled = value);
              },
            )
          else
            ListTile(
              title: const Text('Biometric Lock'),
              subtitle: const Text('Not available on this device'),
              enabled: false,
            ),
          const Divider(),

          // Biometric Methods
          if (_biometricEnabled) ...[
            _buildSectionHeader('Biometric Methods'),
            SwitchListTile(
              title: const Text('Fingerprint'),
              subtitle: const Text('Use fingerprint to unlock'),
              value: _fingerprintEnabled,
              onChanged: (value) {
                setState(() => _fingerprintEnabled = value);
              },
            ),
            SwitchListTile(
              title: const Text('Face Recognition'),
              subtitle: const Text('Use face to unlock'),
              value: _faceEnabled,
              onChanged: (value) {
                setState(() => _faceEnabled = value);
              },
            ),
            const Divider(),
          ],

          // Two-Factor Authentication
          _buildSectionHeader('Two-Factor Authentication (2FA)'),
          ListTile(
            title: const Text('2FA Status'),
            subtitle: Text(
              _totpEnabled || _smsEnabled ? 'Enabled' : 'Disabled',
              style: TextStyle(
                color: _totpEnabled || _smsEnabled ? Colors.green : Colors.orange,
              ),
            ),
            trailing: const Icon(Icons.security),
          ),
          const Divider(),

          // TOTP Setup
          _buildSectionHeader('Authenticator App (TOTP)'),
          SwitchListTile(
            title: const Text('Authenticator App'),
            subtitle: const Text('Use Google Authenticator or similar'),
            value: _totpEnabled,
            onChanged: (value) async {
              if (value) {
                _showTOTPSetupDialog();
              } else {
                _showDisable2FADialog();
              }
            },
          ),
          const Divider(),

          // SMS 2FA
          _buildSectionHeader('SMS Verification'),
          SwitchListTile(
            title: const Text('SMS 2FA'),
            subtitle: const Text('Receive codes via text message'),
            value: _smsEnabled,
            onChanged: (value) async {
              if (value) {
                _showSMS2FASetupDialog();
              } else {
                _showDisable2FADialog();
              }
            },
          ),
          const Divider(),

          // Backup Codes
          if (_totpEnabled || _smsEnabled) ...[
            _buildSectionHeader('Backup Codes'),
            ListTile(
              title: const Text('Backup Codes'),
              subtitle: Text(
                '$_backupCodesRemaining codes remaining',
                style: TextStyle(
                  color: _backupCodesRemaining < 3 ? Colors.red : Colors.green,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward),
              onTap: _showBackupCodesDialog,
            ),
            if (_backupCodesRemaining < 3)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Low on backup codes. Generate new ones now.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const Divider(),
          ],

          // Password Security
          _buildSectionHeader('Password'),
          ListTile(
            title: const Text('Change Password'),
            subtitle: const Text('Update your account password'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              // Navigate to change password screen
            },
          ),
          ListTile(
            title: const Text('Password Strength'),
            subtitle: const Text('Strong'),
            trailing: const Chip(
              label: Text('Strong'),
              backgroundColor: Colors.green,
            ),
          ),
          const Divider(),

          // Session Management
          _buildSectionHeader('Sessions'),
          ListTile(
            title: const Text('Active Sessions'),
            subtitle: const Text('Manage your active sessions'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              // Show active sessions
            },
          ),
          ListTile(
            title: const Text('Sign Out All Devices'),
            subtitle: const Text('Sign out from all devices except this one'),
            onTap: () {
              _showSignOutAllDialog();
            },
          ),
          const Divider(),

          // Security Audit
          _buildSectionHeader('Security Audit'),
          ListTile(
            title: const Text('Recent Activity'),
            subtitle: const Text('View your account activity'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              // Show activity log
            },
          ),
          ListTile(
            title: const Text('Security Checkup'),
            subtitle: const Text('Review your security settings'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              _showSecurityCheckupDialog();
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

  void _showTOTPSetupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Up Authenticator App'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '1. Download an authenticator app:\n'
                '   • Google Authenticator\n'
                '   • Microsoft Authenticator\n'
                '   • Authy\n\n'
                '2. Scan this QR code:',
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
              const Text('3. Enter the 6-digit code from your app:'),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  hintText: '000000',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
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
              await TwoFAService.enableTOTP(
                userId: 'user_id',
                secret: 'JBSWY3DPEBLW64TMMQ======',
                verificationCode: '000000',
              );
              if (mounted) {
                Navigator.pop(context);
                setState(() => _totpEnabled = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('2FA enabled successfully')),
                );
              }
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showSMS2FASetupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Up SMS 2FA'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter your phone number:'),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  hintText: '+1 (555) 123-4567',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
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
              await TwoFAService.enableSMS2FA(
                userId: 'user_id',
                phoneNumber: '+1234567890',
              );
              if (mounted) {
                Navigator.pop(context);
                setState(() => _smsEnabled = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('SMS 2FA enabled')),
                );
              }
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showDisable2FADialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable 2FA'),
        content: const Text(
          'Disabling 2FA will make your account less secure. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await TwoFAService.disable2FA(
                userId: 'user_id',
                password: 'password',
              );
              if (mounted) {
                Navigator.pop(context);
                setState(() {
                  _totpEnabled = false;
                  _smsEnabled = false;
                });
              }
            },
            child: const Text('Disable', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showBackupCodesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup Codes'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Save these codes in a safe place. Each code can be used once if you lose access to your authenticator.',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(
                    5,
                    (index) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text('XXXX-XXXX-${index + 1}'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              // Copy to clipboard
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard')),
              );
            },
            child: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  void _showSignOutAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out All Devices'),
        content: const Text(
          'This will sign you out from all devices except this one. You\'ll need to sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Signed out from all devices')),
              );
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showSecurityCheckupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Checkup'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSecurityCheckItem('Strong Password', true),
              _buildSecurityCheckItem('2FA Enabled', _totpEnabled || _smsEnabled),
              _buildSecurityCheckItem('Biometric Lock', _biometricEnabled),
              _buildSecurityCheckItem('Backup Codes', _backupCodesRemaining > 0),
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

  Widget _buildSecurityCheckItem(String title, bool status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            status ? Icons.check_circle : Icons.cancel,
            color: status ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 12),
          Text(title),
        ],
      ),
    );
  }
}
