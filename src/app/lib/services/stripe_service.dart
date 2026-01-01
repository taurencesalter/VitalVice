import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StripeService {
  static const String publishableKey = 'YOUR_STRIPE_PUBLISHABLE_KEY';
  static const String backendUrl = 'YOUR_BACKEND_URL';

  /// Initialize Stripe
  static Future<void> initialize() async {
    Stripe.publishableKey = publishableKey;
    await Stripe.instance.applySettings();
  }

  /// Create a subscription for the user
  static Future<bool> createSubscription({
    required String userId,
    required String priceId, // 'price_premium' or 'price_pro'
    required String email,
  }) async {
    try {
      // Step 1: Create payment method
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: const CreatePaymentMethodParams.card(),
      );

      if (paymentMethod == null) {
        throw Exception('Payment method creation failed');
      }

      // Step 2: Call backend to create subscription
      final response = await http.post(
        Uri.parse('$backendUrl/api/subscriptions/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'email': email,
          'priceId': priceId,
          'paymentMethodId': paymentMethod.id.value,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error creating subscription: $e');
      return false;
    }
  }

  /// Get user's current subscription
  static Future<Map<String, dynamic>?> getSubscription(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$backendUrl/api/subscriptions/$userId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching subscription: $e');
      return null;
    }
  }

  /// Cancel subscription
  static Future<bool> cancelSubscription(String subscriptionId) async {
    try {
      final response = await http.post(
        Uri.parse('$backendUrl/api/subscriptions/$subscriptionId/cancel'),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error canceling subscription: $e');
      return false;
    }
  }

  /// Update subscription to different tier
  static Future<bool> updateSubscription({
    required String subscriptionId,
    required String newPriceId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$backendUrl/api/subscriptions/$subscriptionId/update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'newPriceId': newPriceId}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating subscription: $e');
      return false;
    }
  }

  /// Get billing history
  static Future<List<Map<String, dynamic>>> getBillingHistory(
    String userId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$backendUrl/api/subscriptions/$userId/invoices'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['invoices'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error fetching billing history: $e');
      return [];
    }
  }

  /// Update payment method
  static Future<bool> updatePaymentMethod(String subscriptionId) async {
    try {
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: const CreatePaymentMethodParams.card(),
      );

      if (paymentMethod == null) {
        return false;
      }

      final response = await http.post(
        Uri.parse('$backendUrl/api/subscriptions/$subscriptionId/payment-method'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'paymentMethodId': paymentMethod.id.value,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating payment method: $e');
      return false;
    }
  }

  /// Handle one-time payment (for premium features)
  static Future<bool> makeOneTimePayment({
    required String userId,
    required int amountInCents,
    required String description,
  }) async {
    try {
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: const CreatePaymentMethodParams.card(),
      );

      if (paymentMethod == null) {
        return false;
      }

      final response = await http.post(
        Uri.parse('$backendUrl/api/payments/one-time'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'amountInCents': amountInCents,
          'description': description,
          'paymentMethodId': paymentMethod.id.value,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error making payment: $e');
      return false;
    }
  }
}

// Stripe pricing tiers
class StripePricingTiers {
  static const String premiumMonthlyPriceId = 'price_1ABC123XYZ'; // $7.99/mo
  static const String proMonthlyPriceId = 'price_1DEF456XYZ'; // $14.99/mo
  static const String premiumAnnualPriceId = 'price_1GHI789XYZ'; // $79.99/year
  static const String proAnnualPriceId = 'price_1JKL012XYZ'; // $149.99/year
}
