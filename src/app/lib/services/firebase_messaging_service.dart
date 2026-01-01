import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseMessagingService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Initialize Firebase Cloud Messaging
  static Future<void> initialize() async {
    // Request permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    print('User granted permission: ${settings.authorizationStatus}');

    // Initialize local notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('app_icon');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(initializationSettings);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

    // Handle message when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Get FCM token
    String? token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');
  }

  /// Handle foreground messages
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Got a message whilst in the foreground!');
    print('Message data: ${message.data}');

    if (message.notification != null) {
      print('Message also contained a notification: ${message.notification}');

      // Show local notification
      await _showLocalNotification(
        title: message.notification!.title ?? 'Notification',
        body: message.notification!.body ?? '',
        payload: jsonEncode(message.data),
      );
    }
  }

  /// Handle background messages
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    print('Handling a background message: ${message.messageId}');
  }

  /// Handle message when app is opened from notification
  static void _handleMessageOpenedApp(RemoteMessage message) {
    print('Message clicked!');
    print('Message data: ${message.data}');

    // Navigate based on action
    final action = message.data['action'];
    switch (action) {
      case 'open_hydration_screen':
        // Navigate to hydration screen
        break;
      case 'open_vice_log':
        // Navigate to vice logging screen
        break;
      case 'open_ai_coach':
        // Navigate to AI coach
        break;
    }
  }

  /// Show local notification
  static Future<void> _showLocalNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'vitalvice_channel',
      'VitalVice Notifications',
      channelDescription: 'Notifications for VitalVice app',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotifications.show(
      0,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  /// Send hydration reminder
  static Future<void> scheduleHydrationReminder({
    required String userId,
    required DateTime reminderTime,
  }) async {
    // This would be called from your backend
    // Backend sends FCM message to user
    print('Hydration reminder scheduled for $userId at $reminderTime');
  }

  /// Send vice logging reminder
  static Future<void> scheduleViceReminder({
    required String userId,
    required String viceType,
    required DateTime reminderTime,
  }) async {
    print('Vice reminder scheduled for $userId at $reminderTime');
  }

  /// Send health alert
  static Future<void> sendHealthAlert({
    required String userId,
    required String alertType,
    required String message,
  }) async {
    print('Health alert sent to $userId: $alertType - $message');
  }

  /// Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }

  /// Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('Unsubscribed from topic: $topic');
  }

  /// Get FCM token
  static Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }

  /// Delete FCM token (on logout)
  static Future<void> deleteFCMToken() async {
    await _firebaseMessaging.deleteToken();
  }
}

// Notification topics for Firebase Cloud Messaging
class NotificationTopics {
  static const String hydrationReminders = 'hydration_reminders';
  static const String viceReminders = 'vice_reminders';
  static const String healthAlerts = 'health_alerts';
  static const String aiCoachMessages = 'ai_coach_messages';
  static const String subscriptionUpdates = 'subscription_updates';
  static const String appUpdates = 'app_updates';
}

// Example backend code (Node.js/TypeScript)
/*
import * as admin from 'firebase-admin';

// Send notification to specific user
async function sendHydrationReminder(userId: string, hydrationAmount: number) {
  const message = {
    notification: {
      title: 'Time to hydrate!',
      body: `You've logged ${hydrationAmount}ml today. Keep it up!`,
    },
    data: {
      action: 'open_hydration_screen',
      userId: userId,
    },
    android: {
      priority: 'high',
      notification: {
        sound: 'default',
        clickAction: 'FLUTTER_NOTIFICATION_CLICK',
      },
    },
    apns: {
      payload: {
        aps: {
          alert: {
            title: 'Time to hydrate!',
            body: `You've logged ${hydrationAmount}ml today. Keep it up!`,
          },
          sound: 'default',
          badge: 1,
        },
      },
    },
  };

  const fcmToken = await getUserFCMToken(userId);
  if (fcmToken) {
    await admin.messaging().send({
      ...message,
      token: fcmToken,
    });
  }
}

// Send to topic
async function sendHealthAlert(alertType: string, message: string) {
  await admin.messaging().send({
    notification: {
      title: 'Health Alert',
      body: message,
    },
    data: {
      alertType: alertType,
    },
    topic: 'health_alerts',
  });
}
*/
