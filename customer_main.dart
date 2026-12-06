import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const CoursakCompanyApp());
}

class CoursakCompanyApp extends StatelessWidget {
  const CoursakCompanyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'كورساك - استقبال الكورسات',
      theme: ThemeData.dark(useMaterial3: true),
      home: const CoursakCompanyDashboard(),
    );
  }
}

class CoursakCompanyDashboard extends StatefulWidget {
  const CoursakCompanyDashboard({super.key});

  @override
  State<CoursakCompanyDashboard> createState() =>
      _CoursakCompanyDashboardState();
}

class _CoursakCompanyDashboardState extends State<CoursakCompanyDashboard> {
  static const String companyName = 'كورساك';
  static const String companyCity = 'تجكجة';
  static const String hubMapsQuery = 'Tidjikja, Mauritania';
  static const String dispatchPhone = '32544449';

  int _nextOrderNumber = 103;
  int _nextFareToggle = 50;

  final List> orders = [
    {
      'id': '#101',
      'client': 'زبون - مشي فوكال',
      'area': '$companyCity - الوسط',
      'coords': '18.5467,-11.4307',
      'fare': '50',
      'type': 'طلب فوكال + موقع الزبون',
      'status': 'بانتظار القبول أو الرفض',
    },
    {
      'id': '#102',
      'client': 'زبون - طلب خريطة',
      'area': '$companyCity - الأحياء',
      'coords': '18.5520,-11.4250',
      'fare': '100',
      'type': 'موقع الزبون عبر Google Maps',
      'status': 'بانتظار القبول أو الرفض',
    },
  ];

  Future<void> _openGoogleMaps(String target) async {
    final query = target.trim().isEmpty ? hubMapsQuery : target.trim();
    final encoded = Uri.encodeComponent(query);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encoded',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callDispatch() async {
    final uri = Uri.parse('tel:+222$dispatchPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _showIncomingOrderAlert(Map<String, String> order, int index) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.notifications_active, color: Colors.amber),
            const SizedBox(width: 8),
            Expanded(child: Text('إشعار كورس جديد ${order['id']}')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('المرسل: ${order['client']}'),
            const SizedBox(height: 4),
            Text('السعر: ${order['fare']}'),
            const SizedBox(height: 4),
            Text('موقع الزبون: ${order['area']} (${order['coords']})'),
            const SizedBox(height: 4),
            Text('النوع: ${order['type']}'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openGoogleMaps(order['coords']!),
                icon: const Icon(Icons.map),
                label: const Text('معاينة موقع الزبون على Google Maps'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                orders[index]['status'] = 'مرفوض من السائق';
              });
              Navigator.pop(ctx);
            },
            child: const Text(
              'رفض الكورس',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                orders[index]['status'] = 'مقبول - متوجه لموقع الزبون';
              });
              Navigator.pop(ctx);
              _openGoogleMaps(order['coords']!);
            },
            child: const Text('قبول الكورس'),
          ),
        ],
      ),
    );
  }

  void _simulateIncomingRequest() {
    final fare = _nextFareToggle;
    _nextFareToggle = _nextFareToggle == 50 ? 100 : 50;

    final newOrder = {
      'id': '#$_nextOrderNumber',
      'client': 'زبون جديد - اتصال فوكال',
      'area': '$companyCity - السوق',
      'coords': '18.5490,-11.4285',
      'fare': '$fare',
      'type': 'إشعار فوري بموقع الزبون',
      'status': 'بانتظار القبول أو الرفض',
    };
    _nextOrderNumber++;
    setState(() {
      orders.insert(0, newOrder);
    });
    _showIncomingOrderAlert(newOrder, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('$companyName • $companyCity'),
          actions: [
            IconButton(
              tooltip: 'خريطة $companyCity',
              icon: const Icon(Icons.location_city),
              onPressed: () => _openGoogleMaps(hubMapsQuery),
            ),
            IconButton(
              tooltip: 'اتصال $dispatchPhone',
              icon: const Icon(Icons.call),
              onPressed: _callDispatch,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _simulateIncomingRequest,
          icon: const Icon(Icons.notifications_active),
          label: const Text('اختبار إشعار كورس'),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF16222B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('الشركة: $companyName ($companyCity)'),
                  Text('الأسعار: 50 / 100 • خط: $dispatchPhone'),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 84),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${order['id']} - ${order['client']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Chip(label: Text(order['status']!)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('السعر: ${order['fare']}'),
                          Text('موقع الزبون: ${order['area']}'),
                          Text('الإحداثيات: ${order['coords']}'),
                          Text('النوع: ${order['type']}'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () {
                                  setState(() {
                                    orders[index]['status'] =
                                        'مقبول - متوجه لموقع الزبون';
                                  });
                                },
                                icon: const Icon(Icons.check),
                                label: const Text('قبول الكورس'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    orders[index]['status'] =
                                        'مرفوض من السائق';
                                  });
                                },
                                icon: const Icon(Icons.close),
                                label: const Text('رفض الكورس'),
                              ),
                              IconButton.filledTonal(
                                tooltip: 'فتح موقع الزبون على Google Maps',
                                onPressed: () =>
                                    _openGoogleMaps(order['coords']!),
                                icon: const Icon(Icons.map),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
