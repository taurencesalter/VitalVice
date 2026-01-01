/// VitalVice Services Index
/// 
/// This file exports all services used in the VitalVice application.
/// Each service is a placeholder that can be replaced with actual implementations.

// Core Services
export 'supabase_service.dart';
export 'health_service.dart';
export 'ai_service.dart';

// Security Services
export 'biometric_service.dart';
export 'two_fa_service.dart';

// Backup & Sync
export 'backup_sync_service.dart';
export 'wear_os_service.dart';

// Payment & Billing
export 'stripe_service.dart';

// Notifications
export 'firebase_messaging_service.dart';
export 'twilio_service.dart';

// Communication
export 'email_service.dart';

// Error Tracking & Analytics
export 'sentry_service.dart';
export 'posthog_service.dart';

// Issue Management
export 'linear_service.dart';

// Media & Storage
export 'cloudinary_service.dart';
export 'mux_service.dart';

// Customer Support
export 'intercom_service.dart';

// Feature Management
export 'feature_flags_service.dart';

// Compliance & Privacy
export 'compliance_service.dart';

// Machine Learning
export 'ml_service.dart';

// Monitoring & Uptime
export 'monitoring_service.dart';

/// Service initialization helper
class VitalViceServices {
  /// Initialize all critical services
  /// Call this in main.dart after app startup
  static Future<void> initializeAll({
    required String sentryDsn,
    required String posthogApiKey,
    required String stripePublishableKey,
  }) async {
    print('🚀 Initializing VitalVice Services...\n');

    // Initialize error tracking
    print('1️⃣  Initializing Sentry...');
    await SentryErrorService.initialize(sentryDsn, 'production');

    // Initialize analytics
    print('2️⃣  Initializing PostHog...');
    await PostHogAnalyticsService.initialize(posthogApiKey);

    // Initialize payments
    print('3️⃣  Initializing Stripe...');
    await StripeService.initialize();

    // Initialize notifications
    print('4️⃣  Initializing Firebase Cloud Messaging...');
    await FirebaseMessagingService.initialize();

    // Initialize Intercom
    print('5️⃣  Initializing Intercom...');
    await IntercomService.initialize();

    print('\n✅ All services initialized successfully!\n');
  }

  /// Get service status
  static Future<Map<String, dynamic>> getServicesStatus() async {
    print('📊 Checking services status...\n');

    final status = {
      'api_health': await MonitoringService.checkAPIHealth(),
      'system_metrics': await MonitoringService.getSystemMetrics(),
      'service_status': await MonitoringService.getServiceStatus(),
      'timestamp': DateTime.now().toString(),
    };

    return status;
  }

  /// List all available services
  static void listAvailableServices() {
    print('📋 VitalVice Available Services:\n');

    const services = [
      '✅ Core Services',
      '   - Supabase (Backend & Database)',
      '   - Health Connect (Android Health Data)',
      '   - AI Service (Flexible AI Providers)',
      '',
      '💳 Payment & Billing',
      '   - Stripe (Subscriptions & Payments)',
      '',
      '🔔 Notifications',
      '   - Firebase Cloud Messaging (Push)',
      '   - Twilio (SMS Alerts)',
      '',
      '📧 Communication',
      '   - SendGrid (Email)',
      '',
      '🔍 Monitoring & Analytics',
      '   - Sentry (Error Tracking)',
      '   - PostHog (Product Analytics)',
      '   - Linear (Issue Management)',
      '   - Monitoring Service (Uptime & Metrics)',
      '',
      '🖼️ Media & Storage',
      '   - Cloudinary (Image Optimization & CDN)',
      '   - Mux (Video Streaming)',
      '',
      '💬 Customer Support',
      '   - Intercom (In-app Messaging)',
      '',
      '🚩 Feature Management',
      '   - LaunchDarkly (Feature Flags)',
      '',
      '⚖️ Compliance',
      '   - Compliance Service (GDPR & Privacy)',
      '',
      '🤖 Machine Learning',
      '   - ML Service (TensorFlow Lite)',
    ];

    for (final service in services) {
      print(service);
    }

    print('\n');
  }
}
