// Example: How to use all integrations together in your app

import 'package:flutter/material.dart';
import 'sentry_service.dart';
import 'posthog_service.dart';
import 'linear_service.dart';

/// Example: Initialize all services on app startup
Future<void> initializeIntegrations() async {
  // Initialize Sentry for error tracking
  await SentryErrorService.initialize(
    'YOUR_SENTRY_DSN',
    'production',
  );

  // Initialize PostHog for analytics
  await PostHogAnalyticsService.initialize(
    'YOUR_POSTHOG_API_KEY',
    hostUrl: 'https://app.posthog.com',
  );

  print('✅ All integrations initialized');
}

/// Example: Track user login with all services
Future<void> trackUserLogin(String userId, String email) async {
  // Set user context in Sentry
  SentryErrorService.setUserContext(userId, email);

  // Set user properties in PostHog
  await PostHogAnalyticsService.setUserProperties(
    userId,
    email,
    subscriptionTier: 'free',
    aiProvider: 'openai',
  );

  // Track login event
  await PostHogAnalyticsService.trackEvent(
    'user_logged_in',
    properties: {
      'user_id': userId,
      'email': email,
      'timestamp': DateTime.now().toIso8601String(),
    },
  );

  // Add breadcrumb for debugging
  SentryErrorService.addBreadcrumb(
    'User logged in',
    category: 'auth',
    data: {'user_id': userId},
  );
}

/// Example: Track hydration logging with error handling
Future<void> trackHydrationWithErrorHandling(double milliliters) async {
  try {
    // Track the event in PostHog
    await PostHogAnalyticsService.trackHydrationLogged(milliliters);

    // Add breadcrumb
    SentryErrorService.addBreadcrumb(
      'Hydration logged',
      category: 'hydration',
      data: {'amount_ml': milliliters},
    );

    print('✅ Hydration logged: $milliliters ml');
  } catch (exception, stackTrace) {
    // Capture error in Sentry
    await SentryErrorService.captureException(
      exception,
      stackTrace,
      context: {
        'action': 'log_hydration',
        'amount_ml': milliliters,
      },
      tag: 'hydration',
    );

    // Track error in PostHog
    await PostHogAnalyticsService.trackError(
      'hydration_logging_failed',
      errorMessage: exception.toString(),
      context: 'hydration_screen',
    );

    print('❌ Error logging hydration: $exception');
  }
}

/// Example: Track vice logging with Linear issue creation
Future<void> trackViceWithErrorReporting(
  String viceType,
  double quantity,
) async {
  try {
    // Track in PostHog
    await PostHogAnalyticsService.trackViceLogged(
      viceType,
      quantity,
    );

    // Add breadcrumb
    SentryErrorService.addBreadcrumb(
      'Vice logged',
      category: 'vice',
      data: {
        'vice_type': viceType,
        'quantity': quantity,
      },
    );

    print('✅ Vice logged: $viceType - $quantity');
  } catch (exception, stackTrace) {
    // Capture in Sentry
    await SentryErrorService.captureException(
      exception,
      stackTrace,
      context: {
        'action': 'log_vice',
        'vice_type': viceType,
        'quantity': quantity,
      },
    );

    // Create Linear issue for critical errors
    final linearService = LinearService(
      apiKey: 'YOUR_LINEAR_API_KEY',
      teamId: 'YOUR_LINEAR_TEAM_ID',
    );

    await linearService.createBugFromError(
      title: 'Vice logging failed: $viceType',
      errorMessage: exception.toString(),
      stackTrace: stackTrace.toString(),
      userId: 'current_user_id',
      appVersion: '1.0.0',
    );

    print('❌ Error logging vice, Linear issue created');
  }
}

/// Example: Track AI coach interaction
Future<void> trackAICoachUsage(String message, String aiProvider) async {
  try {
    // Start performance monitoring in Sentry
    final transaction = SentryErrorService.startTransaction(
      'ai_coach_interaction',
      operation: 'ai.chat',
    );

    // Track in PostHog
    await PostHogAnalyticsService.trackAICoachMessage(
      aiProvider,
      messageLength: message.length,
    );

    // Add breadcrumb
    SentryErrorService.addBreadcrumb(
      'AI coach message sent',
      category: 'ai',
      data: {
        'provider': aiProvider,
        'message_length': message.length,
      },
    );

    // Simulate AI processing
    await Future.delayed(const Duration(seconds: 2));

    transaction.finish();
    print('✅ AI coach interaction tracked');
  } catch (exception, stackTrace) {
    await SentryErrorService.captureException(
      exception,
      stackTrace,
      context: {
        'action': 'ai_coach_message',
        'provider': aiProvider,
      },
    );

    await PostHogAnalyticsService.trackError(
      'ai_coach_failed',
      errorMessage: exception.toString(),
    );
  }
}

/// Example: Track subscription upgrade
Future<void> trackSubscriptionUpgrade(
  String fromTier,
  String toTier,
  String userId,
) async {
  try {
    // Track upgrade in PostHog
    await PostHogAnalyticsService.trackUpgrade(fromTier, toTier);

    // Update user properties
    await PostHogAnalyticsService.setUserProperties(
      userId,
      'user@example.com',
      subscriptionTier: toTier,
    );

    // Add breadcrumb
    SentryErrorService.addBreadcrumb(
      'Subscription upgraded',
      category: 'billing',
      data: {
        'from': fromTier,
        'to': toTier,
      },
    );

    print('✅ Subscription upgraded: $fromTier → $toTier');
  } catch (exception, stackTrace) {
    await SentryErrorService.captureException(
      exception,
      stackTrace,
      context: {
        'action': 'subscription_upgrade',
        'from_tier': fromTier,
        'to_tier': toTier,
      },
    );

    // Create Linear issue for billing errors
    final linearService = LinearService(
      apiKey: 'YOUR_LINEAR_API_KEY',
      teamId: 'YOUR_LINEAR_TEAM_ID',
    );

    await linearService.createIssue(
      title: 'Subscription upgrade failed',
      description: 'User $userId failed to upgrade from $fromTier to $toTier\n\nError: $exception',
      priority: 'High',
    );
  }
}

/// Example: Track health data sync
Future<void> trackHealthDataSync(int dataPoints, String source) async {
  try {
    // Start transaction
    final transaction = SentryErrorService.startTransaction(
      'health_data_sync',
      operation: 'health.sync',
    );

    // Track in PostHog
    await PostHogAnalyticsService.trackHealthDataSync(
      dataPoints,
      source: source,
    );

    // Add breadcrumb
    SentryErrorService.addBreadcrumb(
      'Health data synced',
      category: 'health',
      data: {
        'data_points': dataPoints,
        'source': source,
      },
    );

    transaction.finish();
    print('✅ Health data synced: $dataPoints points from $source');
  } catch (exception, stackTrace) {
    await SentryErrorService.captureException(
      exception,
      stackTrace,
      context: {
        'action': 'health_sync',
        'source': source,
      },
    );

    await PostHogAnalyticsService.trackError(
      'health_sync_failed',
      errorMessage: exception.toString(),
      context: source,
    );
  }
}

/// Example: Check feature flag before showing feature
Future<void> checkFeatureFlag(BuildContext context) async {
  final isPremiumEnabled = await PostHogAnalyticsService.isFeatureEnabled(
    'premium_features',
    defaultValue: false,
  );

  if (isPremiumEnabled) {
    // Show premium UI
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Premium features enabled!')),
    );
  } else {
    // Show free tier UI
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Upgrade to Premium to unlock features')),
    );
  }
}

/// Example: Clean up on logout
Future<void> handleLogout() async {
  // Clear user context in Sentry
  SentryErrorService.clearUserContext();

  // Reset PostHog
  await PostHogAnalyticsService.reset();

  // Add breadcrumb
  SentryErrorService.addBreadcrumb(
    'User logged out',
    category: 'auth',
  );

  print('✅ User logged out, integrations reset');
}
