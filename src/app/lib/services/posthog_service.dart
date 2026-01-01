import 'package:posthog_flutter/posthog_flutter.dart';

class PostHogAnalyticsService {
  /// Initialize PostHog analytics
  static Future<void> initialize(String apiKey, {String? hostUrl}) async {
    await PosthogFlutter.setup(
      apiKey,
      hostUrl: hostUrl ?? 'https://app.posthog.com',
      captureApplicationLifecycleEvents: true,
    );
  }

  /// Track a custom event
  static Future<void> trackEvent(
    String eventName, {
    Map<String, dynamic>? properties,
  }) async {
    await PosthogFlutter.capture(
      eventName: eventName,
      properties: properties,
    );
  }

  /// Track hydration logging
  static Future<void> trackHydrationLogged(double milliliters) async {
    await trackEvent(
      'hydration_logged',
      properties: {
        'amount_ml': milliliters,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Track vice logging
  static Future<void> trackViceLogged(
    String viceType,
    double quantity, {
    String? notes,
  }) async {
    await trackEvent(
      'vice_logged',
      properties: {
        'vice_type': viceType,
        'quantity': quantity,
        'notes': notes,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Track AI coach interaction
  static Future<void> trackAICoachMessage(
    String aiProvider, {
    int? messageLength,
  }) async {
    await trackEvent(
      'ai_coach_message_sent',
      properties: {
        'ai_provider': aiProvider,
        'message_length': messageLength,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Track screen view
  static Future<void> trackScreenView(String screenName) async {
    await PosthogFlutter.screen(
      screenName: screenName,
    );
  }

  /// Set user properties for segmentation
  static Future<void> setUserProperties(
    String userId,
    String email, {
    String? subscriptionTier,
    String? aiProvider,
  }) async {
    await PosthogFlutter.identify(
      userId: userId,
      userProperties: {
        'email': email,
        'subscription_tier': subscriptionTier ?? 'free',
        'ai_provider': aiProvider ?? 'unknown',
        'joined_date': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Check if feature is enabled (feature flags)
  static Future<bool> isFeatureEnabled(
    String featureName, {
    bool defaultValue = false,
  }) async {
    return await PosthogFlutter.isFeatureEnabled(
      featureName,
      defaultValue: defaultValue,
    );
  }

  /// Get feature flag variant
  static Future<String?> getFeatureFlagVariant(String featureName) async {
    return await PosthogFlutter.getFeatureFlagVariant(featureName);
  }

  /// Track app upgrade
  static Future<void> trackUpgrade(String fromTier, String toTier) async {
    await trackEvent(
      'subscription_upgraded',
      properties: {
        'from_tier': fromTier,
        'to_tier': toTier,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Track app downgrade
  static Future<void> trackDowngrade(String fromTier, String toTier) async {
    await trackEvent(
      'subscription_downgraded',
      properties: {
        'from_tier': fromTier,
        'to_tier': toTier,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Track health data sync
  static Future<void> trackHealthDataSync(
    int dataPoints, {
    String? source,
  }) async {
    await trackEvent(
      'health_data_synced',
      properties: {
        'data_points': dataPoints,
        'source': source ?? 'health_connect',
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Track error event
  static Future<void> trackError(
    String errorType, {
    String? errorMessage,
    String? context,
  }) async {
    await trackEvent(
      'app_error',
      properties: {
        'error_type': errorType,
        'error_message': errorMessage,
        'context': context,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Reset user (on logout)
  static Future<void> reset() async {
    await PosthogFlutter.reset();
  }
}
