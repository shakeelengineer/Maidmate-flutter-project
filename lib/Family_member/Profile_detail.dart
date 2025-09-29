import 'package:flutter/material.dart';
import '../Payment Gateway/book_pay.dart';
class F_Workers extends StatefulWidget {
  const F_Workers({super.key});

  @override
  State<F_Workers> createState() => _F_WorkersState();
}

class _F_WorkersState extends State<F_Workers> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF172A6A),
        foregroundColor: Colors.white,
        title: const Text('Profile Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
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
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        child: Icon(Icons.star, size: 20, color: Colors.amber),
                      ),
                      const TextSpan(text: '3.8(43 reviews)\n'),
                      const TextSpan(text: '23 km away'),
                    ],
                  ),
                ),
                trailing: Icon(Icons.verified, color: Colors.yellow.shade600, size: 30),
              ),

              // Services Offered
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Services Offered",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    serviceChip('Cleaning'),
                    serviceChip('Cooking'),
                    serviceChip('Childcare'),
                    serviceChip('Management'),
                    serviceChip('Washing'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Availability
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Availability",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const Text('Monday to Saturday • 10:00 AM - 6:00 PM'),
              const SizedBox(height: 16),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Recent Work History",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              workHistoryTile(
                title: 'Khan Family - Gulberg III',
                subtitle: 'House Cleaning, 3 months',
                rating: 4.9,
                status: 'Current',
              ),
              const SizedBox(height: 10),
              workHistoryTile(
                title: 'Malik Family - Raiwind',
                subtitle: 'Full Time, 7 months',
                rating: 3.9,
                status: 'Completed',
              ),
              const SizedBox(height: 16),

              // Salary & Booking
              ListTile(
                title: const Text(
                  'Rs.16,000/month',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                trailing: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>PaymentGateway(),));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade600,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  child: const Text('Book Now'),
                ),
              ),

              // About Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'About',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'I have 7 years of experience working as a housekeeper for families. '
                    'My work is efficient and precise cleaning, effective at daily requirements.',
              ),
              const SizedBox(height: 10),

              // Languages
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Languages',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

              ),
              Row(
                children: [
                  Text('Urdu, Hindi, English'),
                ],
              ) ,
              const SizedBox(height: 16),

              // Skills with Progress Bars
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Skills',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              skillBar('Cleaning', 0.85),
              skillBar('Cooking', 0.6),
              skillBar('Childcare', 1.0),
              skillBar('Home Management', 0.75),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget serviceChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: TextButton(
        onPressed: () {},
        style: TextButton.styleFrom(
          foregroundColor: Colors.black,
          backgroundColor: Colors.white,
          elevation: 2,
        ),
        child: Text(label),
      ),
    );
  }

  Widget workHistoryTile({
    required String title,
    required String subtitle,
    required double rating,
    required String status,
  }) {
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.amber, width: 1.0),
        borderRadius: BorderRadius.circular(5.0),
      ),
      leading: Icon(Icons.person),
          title: Text(title, style: const TextStyle(fontSize: 16)),
      subtitle: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black),
          children: [
            TextSpan(text: '$subtitle\n'),
            const WidgetSpan(
              child: Icon(Icons.star, size: 20, color: Colors.amber),
            ),
            TextSpan(
              text: '$rating rating',
              style: const TextStyle(color: Colors.amber),
            ),
          ],
        ),
      ),
      trailing: Text(status),
    );
  }

  Widget skillBar(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: value,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF172A6A),),
            minHeight: 8,
          ),
        ],
      ),
    );
  }
}
