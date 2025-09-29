import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/rule_controller.dart';
import 'details_term_condition.dart';
import 'privacy_policy.dart';
import 'selection.dart';

class Rule extends StatelessWidget {
  final RuleController controller = Get.put(RuleController());

   Rule({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF172A6A),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: Container(
                margin: EdgeInsets.only(top: 20),
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Image.asset(
                    'assets/Images/icon.png',
                    width: 70,
                    height: 70,
                  ),
                ),
              ),
            ),
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Please tap the buttons below to read our Terms & Conditions and Privacy Policy.\n\nNote: You must accept both to continue using the app.',
                      style: TextStyle(fontSize: 14, color: Colors.black),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow.shade600,
                        foregroundColor: Colors.black,
                        minimumSize: Size(double.infinity, 45),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => Term()));
                      },
                      child: Text('Terms & Conditions'),
                    ),
                    SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow.shade600,
                        foregroundColor: Colors.black,
                        minimumSize: Size(double.infinity, 45),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => Policy()));
                      },
                      child: Text('Privacy Policy'),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Obx(() => Checkbox(
                          value: controller.isChecked.value,
                          onChanged: (value) {
                            controller.isChecked.value = value!;
                          },
                        )),
                        Expanded(
                          child: Text(
                            'I have read and agree to the above.',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 35),
            Obx(() {
              if (controller.isChecked.value) {
                return ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Selections()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade600,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'I Agree & Continue',
                    style: TextStyle(fontSize: 16),
                  ),
                );
              } else {
                return SizedBox(); // Hide the button
              }
            }),
          ],
        ),
      ),
    );
  }
}
