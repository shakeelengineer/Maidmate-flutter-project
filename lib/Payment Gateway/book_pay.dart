import 'package:flutter/material.dart';
import '../Family_member/Homescreen.dart';
import 'payment_service.dart';

class PaymentGateway extends StatefulWidget {
  const PaymentGateway({super.key});
  
  @override
  State<PaymentGateway> createState() => _PaymentGatewayState();
}

class _PaymentGatewayState extends State<PaymentGateway> {
  bool _isLoading = false;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _validateStripeConfig();
  }

  Future<void> _validateStripeConfig() async {
    setState(() {
      _isValidating = true;
    });

    try {
      bool isValid = await StripeService.instance.validateStripeConfig();
      if (!isValid && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stripe configuration issue. Please check your API keys.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stripe validation failed: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isValidating = false;
        });
      }
    }
  }

  Future<void> _processPayment() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Process payment for $10.00 (1000 cents)
      await StripeService.instance.makePayment(amount: 1000, currency: "usd");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment successful!'),
            backgroundColor: Colors.green,
          ),
        );
        // Navigate back or to success screen
        Navigator.pushReplacement(context,
MaterialPageRoute(builder: (context)=>HomeScreen(),
)
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Payment failed';
        if (e.toString().contains('canceled')) {
          errorMessage = 'Payment was canceled';
        } else if (e.toString().contains('network')) {
          errorMessage = 'Network error. Please check your connection.';
        } else if (e.toString().contains('API key')) {
          errorMessage = 'Payment configuration error. Please contact support.';
        } else {
          errorMessage = 'Payment failed: ${e.toString()}';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF172A6A),
        foregroundColor: Colors.white,
        title: const Text('Book & Pay'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Booking Summary",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading:CircleAvatar(
                  radius: 30,
                  foregroundImage: AssetImage('assets/Images/m2.jpg'),
                ),
                title: const Text(
                  'Amir Khan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text.rich(
                  const TextSpan(
                    children: [
                      WidgetSpan(
                        child: Icon(Icons.star, size: 20, color: Colors.amber),
                      ),
                      TextSpan(text: '8 reviews \n'),
                      TextSpan(text: 'cleaning\t\t\t\t\t'),
                      TextSpan(text: 'Cooking')
                    ],
                  ),
                ),
                trailing: Icon(Icons.verified, color: Colors.yellow.shade600, size: 30),
              ),
              const SizedBox(height: 24),
              
              // Payment Method Section
              const Text(
                "Payment Method",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // Payment Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_isLoading || _isValidating) ? null : _processPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade600,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading || _isValidating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                          ),
                        )
                      : Text(
                          _isValidating ? 'Validating...' : 'Pay Now (\$10.00)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              
              if (_isValidating)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Validating payment configuration...',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}