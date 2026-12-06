import 'package:flutter/material.dart';

void main() {
  runApp(const TidjikjaTaxiCustomerApp());
}

class TidjikjaTaxiCustomerApp extends StatelessWidget {
  const TidjikjaTaxiCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tidjikja Taxi Customer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: const CustomerHomeScreen(),
    );
  }
}

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تطبيق العميل - طلب سيارة أجرة'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_taxi, size: 72, color: Colors.amber),
              const SizedBox(height: 16),
              const Text(
                'تم بناء التطبيق بنجاح عبر GitHub Actions',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('جاهز لربط خدمة طلب الرحلات')),
                  );
                },
                icon: const Icon(Icons.my_location),
                label: const Text('طلب رحلة الآن'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
