import 'package:sentry_flutter/sentry_flutter.dart';

class SentryErrorService {
  /// Initialize Sentry with your DSN
  static Future<void> initialize(String dsn, String environment) async {
    await SentryFlutter.init(
      (options) {
        options.dsn = dsn;
        options.tracesSampleRate = 1.0;
        options.environment = environment;
        options.attachStacktrace = true;
        options.sendDefaultPii = false; // Don't send PII
      },
    );
  }

  /// Capture an exception with context
  static Future<void> captureException(
    dynamic exception,
    StackTrace? stackTrace, {
    Map<String, dynamic>? context,
    String? tag,
  }) async {
    await Sentry.captureException(
      exception,
      stackTrace: stackTrace,
      hint: Hint.withMap({
        if (context != null) 'context': context,
        if (tag != null) 'tag': tag,
      }),
    );
  }

  /// Capture a message
  static Future<void> captureMessage(
    String message, {
    SentryLevel level = SentryLevel.info,
    Map<String, dynamic>? context,
  }) async {
    await Sentry.captureMessage(
      message,
      level: level,
      withScope: (scope) {
        if (context != null) {
          scope.setContext('details', context);
        }
      },
    );
  }

  /// Set user context for error tracking
  static void setUserContext(String userId, String email, {String? username}) {
    Sentry.configureScope((scope) {
      scope.setUser(
        SentryUser(
          id: userId,
          email: email,
          username: username ?? email.split('@')[0],
        ),
      );
    });
  }

  /// Clear user context (on logout)
  static void clearUserContext() {
    Sentry.configureScope((scope) {
      scope.setUser(null);
    });
  }

  /// Add breadcrumb for debugging
  static void addBreadcrumb(
    String message, {
    String category = 'user-action',
    SentryLevel level = SentryLevel.info,
    Map<String, dynamic>? data,
  }) {
    Sentry.addBreadcrumb(
      Breadcrumb(
        message: message,
        category: category,
        level: level,
        data: data,
      ),
    );
  }

  /// Start a transaction for performance monitoring
  static SentryTransaction startTransaction(
    String name, {
    String operation = 'http.client',
  }) {
    return Sentry.startTransaction(
      name,
      operation,
      bindToScope: true,
    );
  }
}
