import 'package:flutter/material.dart';

class Policy extends StatefulWidget {
  const Policy({super.key});

  @override
  State<Policy> createState() => _Policy();
}

class _Policy extends State<Policy> {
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
                      'Privacy Policy',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      '''Welcome to MaidMate! Your privacy is important to us. This Privacy Policy explains how we collect, use, protect, and share your personal information when you use the MaidMate app.

Information We Collect
We collect the following types of information to provide and improve our services:
1. Personal details (e.g., name, email, phone number)
2. Location data (for matching with nearby service providers)
3. Usage data (e.g., device info, interaction logs)
4. Service-related communication and transaction history

**How We Use Your Information**
Your data is used to:
1. Provide personalized service matches (e.g., nearby caregivers or security guards)
2. Verify identity and ensure user safety
3. Process transactions and send confirmations
4. Improve app functionality and customer support
5. Send updates or promotional messages (optional opt-in)

Information Sharing
We do not sell your personal data. Your information is only shared:
1. With verified service providers (when you book a service)
2. With third-party tools for secure payment processing
3. If required by law or to protect MaidMate’s rights

Data Security
We apply industry-standard encryption and security practices to protect your data from unauthorized access, alteration, or misuse.

**Account Responsibility**
You are responsible for keeping your login credentials secure. Any activity under your account is your responsibility.

Cookies and Tracking
MaidMate may use cookies or similar technologies to enhance user experience and collect usage statistics. These do not contain personally identifiable information.

User Control and Access
You may:
1. Update your profile information anytime
2. Request access or deletion of your personal data by contacting support
3. Opt out of non-essential notifications

Changes to This Policy
We may update this Privacy Policy from time to time. Significant changes will be notified in-app or via email. Continued use of the app implies acceptance of the revised policy.

Contact Us
For questions, concerns, or data-related requests, please reach out to our support team via the app or email us at:
support@MaidMate.app.
''',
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
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Back',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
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
