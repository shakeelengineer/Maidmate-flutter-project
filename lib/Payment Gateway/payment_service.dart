import 'package:dio/dio.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter/material.dart';
import '../config/api_keys.dart';
import 'stripe_debug.dart';

class StripeService {
  StripeService._();
  static final StripeService instance = StripeService._();
  
  Future<void> makePayment({int amount = 1000, String currency = "usd"}) async {
    try {
      // For demo purposes, we'll create a simple payment intent
      // In production, this should be done on your backend server
      String? paymentIntentClientSecret = await _createPaymentIntent(amount, currency);
      if (paymentIntentClientSecret == null) {
        throw Exception('Failed to create payment intent');
      }
      
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntentClientSecret,
          merchantDisplayName: "Maidmate",
          appearance: PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: const Color(0xFF172A6A),
            ),
          ),
        ),
      );
      await _processPayment();
    } catch (e) {
      print('Payment error: $e');
      rethrow;
    }
  }
  
  Future<String?> _createPaymentIntent(int amount, String currency) async {
    try {
      final Dio dio = Dio();
      
      // Create payment intent data
      Map<String, dynamic> data = {
        "amount": _calculateAmount(amount),
        "currency": currency,
        "automatic_payment_methods": {
          "enabled": true
        },
        "metadata": {
          "integration_check": "accept_a_payment"
        }
      };
      
      var response = await dio.post(
        'https://api.stripe.com/v1/payment_intents',
        data: data,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            "Authorization": "Bearer ${ApiKeys.stripeSecretKey}",
            "Stripe-Version": "2023-10-16"
          },
        ),
      );
      
      if (response.data != null && response.data["client_secret"] != null) {
        return response.data["client_secret"];
      }
      
      print('Invalid response from Stripe: ${response.data}');
      return null;
    } catch (e) {
      print('Error creating payment intent: $e');
      if (e is DioException) {
        print('Dio error response: ${e.response?.data}');
      }
      return null;
    }
  }
  
  Future<void> _processPayment() async {
    try {
      await Stripe.instance.presentPaymentSheet();
      print('Payment completed successfully');
    } catch (e) {
      print('Error processing payment: $e');
      if (e is StripeException) {
        String errorMessage = e.error.localizedMessage ?? 'Payment failed';
        if (e.error.code == 'canceled') {
          throw Exception('Payment was canceled');
        } else {
          throw Exception('Payment failed: $errorMessage');
        }
      }
      rethrow;
    }
  }
  
  String _calculateAmount(int amount) {
    // Convert to cents (Stripe expects amounts in smallest currency unit)
    final calculatedAmount = amount * 100;
    return calculatedAmount.toString();
  }
  
  // Method to validate Stripe configuration
  Future<bool> validateStripeConfig() async {
    try {
      // Run debug test first
      await StripeDebug.testStripeConfiguration();
      
      // Test if we can create a payment intent
      String? testSecret = await _createPaymentIntent(100, "usd");
      return testSecret != null;
    } catch (e) {
      print('Stripe configuration validation failed: $e');
      return false;
    }
  }
}