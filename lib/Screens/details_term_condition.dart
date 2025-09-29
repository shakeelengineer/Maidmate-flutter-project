import 'package:flutter/material.dart';
import '../Family_member/Homescreen.dart';
class Term extends StatefulWidget {
  const Term({super.key});

  @override
  State<Term> createState() => _Term();
}

class _Term extends State<Term> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF172A6A),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Terms and Conditions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      '''Welcome to MaidMate!
                      
1. By accessing or using the MaidMate app, you agree to be bound by these Terms and Conditions. Continued use of the app constitutes your acceptance of any future updates or modifications.

2. You must provide accurate and up-to-date personal information when registering or using any services within the app. Providing false information or impersonating others is strictly prohibited.

3. MaidMate serves as a platform to connect users with verified service providers such as caregivers, babysitters, cleaners, and security guards. While we verify service providers, we are not liable for the quality, outcome, or conduct of any services rendered.

4. Users are expected to interact with the platform and its providers in a lawful, respectful, and ethical manner. Any misuse, offensive behavior, or attempt to disrupt the platform may lead to account suspension or termination.

5. Do not impersonate service providers or use another individual’s profile. Misuse of identity or fraudulent activity will result in strict action, including possible legal consequences.

6. Maintain the confidentiality of your account credentials. You are responsible for all activity under your account.

7. All communication and transactions should be made through the app to ensure security, transparency, and a verified record of service.

8. Your personal information is protected and used only for service delivery and platform functionality. We do not sell or share user data without consent. Please refer to our Privacy Policy for full details.

9. Violations of these Terms and Conditions may result in warnings, restricted access, or permanent removal from the platform.

10. MaidMate reserves the right to modify or update these terms at any time. Users will be notified of significant changes, and continued usage implies agreement with the revised terms.

For questions or further details, please contact our support team or visit the full Terms & Privacy Policy on our official website.''',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                // height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade600,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context, MaterialPageRoute(builder: (context)=>HomeScreen(),));
                  },
                  child: Text(
                    'Back',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
