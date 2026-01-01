import 'package:http/http.dart' as http;
import 'dart:convert';

class EmailService {
  static const String sendGridApiUrl = 'https://api.sendgrid.com/v3/mail/send';
  static const String fromEmail = 'noreply@vitalvice.app';
  static const String fromName = 'VitalVice';

  /// Send password reset email
  static Future<bool> sendPasswordResetEmail({
    required String email,
    required String resetLink,
  }) async {
    final body = {
      'personalizations': [
        {
          'to': [{'email': email}],
          'subject': 'Reset Your VitalVice Password',
        }
      ],
      'from': {'email': fromEmail, 'name': fromName},
      'content': [
        {
          'type': 'text/html',
          'value': '''
            <h1>Password Reset</h1>
            <p>Click the link below to reset your password:</p>
            <a href="$resetLink">Reset Password</a>
            <p>This link expires in 24 hours.</p>
            <p>If you didn't request this, ignore this email.</p>
          '''
        }
      ]
    };

    return await _sendEmail(body);
  }

  /// Send welcome email
  static Future<bool> sendWelcomeEmail({
    required String email,
    required String userName,
  }) async {
    final body = {
      'personalizations': [
        {
          'to': [{'email': email}],
          'subject': 'Welcome to VitalVice!',
        }
      ],
      'from': {'email': fromEmail, 'name': fromName},
      'content': [
        {
          'type': 'text/html',
          'value': '''
            <h1>Welcome to VitalVice, $userName!</h1>
            <p>We're excited to help you track your wellness journey.</p>
            <h2>Getting Started:</h2>
            <ul>
              <li>Log your daily habits (alcohol, nicotine, etc.)</li>
              <li>Track hydration and health metrics</li>
              <li>Get insights from our AI wellness coach</li>
            </ul>
            <p><a href="https://app.vitalvice.app">Open VitalVice</a></p>
          '''
        }
      ]
    };

    return await _sendEmail(body);
  }

  /// Send subscription confirmation email
  static Future<bool> sendSubscriptionConfirmation({
    required String email,
    required String tier,
    required double amount,
    required DateTime nextBillingDate,
  }) async {
    final body = {
      'personalizations': [
        {
          'to': [{'email': email}],
          'subject': 'Subscription Confirmed - VitalVice $tier',
        }
      ],
      'from': {'email': fromEmail, 'name': fromName},
      'content': [
        {
          'type': 'text/html',
          'value': '''
            <h1>Subscription Confirmed</h1>
            <p>Thank you for upgrading to VitalVice $tier!</p>
            <h2>Subscription Details:</h2>
            <ul>
              <li><strong>Tier:</strong> $tier</li>
              <li><strong>Amount:</strong> \$${amount.toStringAsFixed(2)}/month</li>
              <li><strong>Next Billing Date:</strong> ${nextBillingDate.toString().split(' ')[0]}</li>
            </ul>
            <p>You now have access to all $tier features.</p>
            <p><a href="https://app.vitalvice.app/settings/billing">Manage Subscription</a></p>
          '''
        }
      ]
    };

    return await _sendEmail(body);
  }

  /// Send weekly summary email
  static Future<bool> sendWeeklySummary({
    required String email,
    required String userName,
    required Map<String, dynamic> summaryData,
  }) async {
    final body = {
      'personalizations': [
        {
          'to': [{'email': email}],
          'subject': 'Your Weekly Wellness Summary',
        }
      ],
      'from': {'email': fromEmail, 'name': fromName},
      'content': [
        {
          'type': 'text/html',
          'value': '''
            <h1>Your Weekly Summary, $userName</h1>
            <h2>Hydration</h2>
            <p>Total water intake: ${summaryData['totalHydration']}L</p>
            <p>Average daily: ${summaryData['avgDaily']}L</p>
            
            <h2>Habits</h2>
            <p>Vice-free days: ${summaryData['viceFreeeDays']}</p>
            
            <h2>Health Metrics</h2>
            <p>Average heart rate: ${summaryData['avgHeartRate']} bpm</p>
            <p>Average sleep: ${summaryData['avgSleep']} hours</p>
            
            <p><a href="https://app.vitalvice.app/dashboard">View Full Dashboard</a></p>
          '''
        }
      ]
    };

    return await _sendEmail(body);
  }

  /// Send health alert email
  static Future<bool> sendHealthAlert({
    required String email,
    required String alertType,
    required String message,
  }) async {
    final body = {
      'personalizations': [
        {
          'to': [{'email': email}],
          'subject': 'Health Alert from VitalVice',
        }
      ],
      'from': {'email': fromEmail, 'name': fromName},
      'content': [
        {
          'type': 'text/html',
          'value': '''
            <h1>Health Alert</h1>
            <p><strong>Alert Type:</strong> $alertType</p>
            <p><strong>Message:</strong> $message</p>
            <p>Please review your recent health data in the app.</p>
            <p><a href="https://app.vitalvice.app/dashboard">Open VitalVice</a></p>
          '''
        }
      ]
    };

    return await _sendEmail(body);
  }

  /// Send invoice email
  static Future<bool> sendInvoice({
    required String email,
    required String invoiceNumber,
    required double amount,
    required DateTime invoiceDate,
    required String invoicePdfUrl,
  }) async {
    final body = {
      'personalizations': [
        {
          'to': [{'email': email}],
          'subject': 'Invoice #$invoiceNumber - VitalVice',
        }
      ],
      'from': {'email': fromEmail, 'name': fromName},
      'content': [
        {
          'type': 'text/html',
          'value': '''
            <h1>Invoice #$invoiceNumber</h1>
            <p><strong>Date:</strong> ${invoiceDate.toString().split(' ')[0]}</p>
            <p><strong>Amount:</strong> \$${amount.toStringAsFixed(2)}</p>
            <p><a href="$invoicePdfUrl">Download Invoice</a></p>
            <p><a href="https://app.vitalvice.app/settings/billing">View Billing</a></p>
          '''
        }
      ]
    };

    return await _sendEmail(body);
  }

  /// Send subscription cancellation email
  static Future<bool> sendCancellationEmail({
    required String email,
    required String tier,
  }) async {
    final body = {
      'personalizations': [
        {
          'to': [{'email': email}],
          'subject': 'Subscription Cancelled - VitalVice',
        }
      ],
      'from': {'email': fromEmail, 'name': fromName},
      'content': [
        {
          'type': 'text/html',
          'value': '''
            <h1>Subscription Cancelled</h1>
            <p>Your VitalVice $tier subscription has been cancelled.</p>
            <p>You'll have access to free tier features until the end of your billing period.</p>
            <p>We'd love to have you back! <a href="https://app.vitalvice.app">Reactivate</a></p>
          '''
        }
      ]
    };

    return await _sendEmail(body);
  }

  /// Generic email sending function
  static Future<bool> _sendEmail(Map<String, dynamic> emailBody) async {
    try {
      final response = await http.post(
        Uri.parse(sendGridApiUrl),
        headers: {
          'Authorization': 'Bearer YOUR_SENDGRID_API_KEY',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(emailBody),
      );

      if (response.statusCode == 202) {
        print('Email sent successfully');
        return true;
      } else {
        print('Failed to send email: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error sending email: $e');
      return false;
    }
  }
}
