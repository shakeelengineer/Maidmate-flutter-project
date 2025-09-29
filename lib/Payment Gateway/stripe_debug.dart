import 'package:dio/dio.dart';
import '../config/api_keys.dart';

class StripeDebug {
  static Future<void> testStripeConfiguration() async {
    print('=== Stripe Configuration Debug ===');
    print('Publishable Key: ${ApiKeys.stripePublishKey.substring(0, 20)}...');
    print('Secret Key: ${ApiKeys.stripeSecretKey.substring(0, 20)}...');
    
    // Check if keys are from the same account
    String publishableAccount = ApiKeys.stripePublishKey.split('_')[1];
    String secretAccount = ApiKeys.stripeSecretKey.split('_')[1];
    
    print('Publishable Account: $publishableAccount');
    print('Secret Account: $secretAccount');
    
    if (publishableAccount != secretAccount) {
      print('❌ ERROR: Publishable and Secret keys are from different accounts!');
      return;
    }
    
    print('✅ Keys are from the same account');
    
    // Test API connection
    try {
      final Dio dio = Dio();
      var response = await dio.get(
        'https://api.stripe.com/v1/account',
        options: Options(
          headers: {
            "Authorization": "Bearer ${ApiKeys.stripeSecretKey}",
            "Stripe-Version": "2023-10-16"
          },
        ),
      );
      
      print('✅ Stripe API connection successful');
      print('Account ID: ${response.data['id']}');
      print('Account Name: ${response.data['business_profile']?['name'] ?? 'Not set'}');
      
    } catch (e) {
      print('❌ Stripe API connection failed: $e');
      if (e is DioException) {
        print('Response status: ${e.response?.statusCode}');
        print('Response data: ${e.response?.data}');
      }
    }
    
    print('=== End Debug ===');
  }
}
