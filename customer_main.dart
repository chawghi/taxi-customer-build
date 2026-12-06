import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const CoursakCustomerApp());
}

class CoursakCustomerApp extends StatelessWidget {
  const CoursakCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'كورسيك - طلب تاكسي',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B131E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF14B8A6),
          secondary: Color(0xFFF59E0B),
          surface: Color(0xFF132030),
        ),
        useMaterial3: true,
      ),
      home: const CoursakCustomerHome(),
    );
  }
}

class CoursakMapLogo extends StatelessWidget {
  final double size;

  const CoursakMapLogo({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF1E293B)],
        ),
        border: Border.all(
          color: const Color(0xFF2DD4BF).withValues(alpha: 0.55),
        ),
      ),
      child: CustomPaint(painter: _CoursakMapPinPainter()),
    );
  }
}

class _CoursakMapPinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = w * 0.02;

    for (var i = 1; i <= 3; i++) {
      final pos = w * (i / 4);
      canvas.drawLine(Offset(pos, 0), Offset(pos, h), grid);
      canvas.drawLine(Offset(0, pos), Offset(w, pos), grid);
    }

    final road = Paint()
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.78)
      ..strokeWidth = w * 0.045
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final roadPath = Path()
      ..moveTo(w * 0.14, h * 0.78)
      ..quadraticBezierTo(w * 0.5, h * 0.62, w * 0.86, h * 0.74);
    canvas.drawPath(roadPath, road);

    final pinCenter = Offset(w * 0.5, h * 0.36);
    final pinRadius = w * 0.18;

    final pinPath = Path()
      ..addArc(
        Rect.fromCircle(center: pinCenter, radius: pinRadius),
        math.pi * 0.85,
        math.pi * 1.3,
      )
      ..lineTo(w * 0.5, h * 0.80)
      ..close();

    canvas.drawPath(pinPath, Paint()..color = const Color(0xFF2DD4BF));
    canvas.drawCircle(
      pinCenter,
      pinRadius * 0.4,
      Paint()..color = const Color(0xFF0B131E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CoursakCustomerHome extends StatefulWidget {
  const CoursakCustomerHome({super.key});

  @override
  State<CoursakCustomerHome> createState() => _CoursakCustomerHomeState();
}

class _CoursakCustomerHomeState extends State<CoursakCustomerHome> {
  static const String brandName = 'كورسيك';
  static const String cityName = 'تجكجة';
  static const String companyPhone = '32544449';
  static const String defaultCoords = '18.5467,-11.4307';

  final TextEditingController _fromController = TextEditingController(
    text: 'الوسط - $cityName',
  );
  final TextEditingController _toController = TextEditingController(
    text: 'السوق - $cityName',
  );

  int _orderSeq = 103;

  final List> orders = [

    {
      'id': '#101',
      'client': 'زبون - طلب فوري',
      'area': '$cityName - الوسط',
      'coords': defaultCoords,
      'type': 'طلب تاكسي عبر كورسيك',
      'status': 'مرسل للشركة',
    },
    {
      'id': '#102',
      'client': 'زبون - موقع خريطة',
      'area': '$cityName - الأحياء',
      'coords': '18.5520,-11.4250',
      'type': 'موقع الزبون عبر Google Maps',
      'status': 'قيد المتابعة',
    },
  ];

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _callCompanyDirect() async {
    final uri = Uri.parse('tel:+222$companyPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openGoogleMaps(String target) async {
    final query = target.trim().isEmpty ? 'Tidjikja, Mauritania' : target.trim();
    final encoded = Uri.encodeComponent(query);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encoded',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _createCustomerOrder() {
    final fromText = _fromController.text.trim().isEmpty
        ? 'الوسط - $cityName'
        : _fromController.text.trim();
    final toText = _toController.text.trim().isEmpty
        ? 'السوق - $cityName'
        : _toController.text.trim();

    setState(() {
      orders.insert(0, {
        'id': '#$_orderSeq',
        'client': 'زبون - من $fromText إلى $toText',
        'area': '$cityName - $fromText',
        'coords': defaultCoords,
        'type': 'طلب موجه للشركة ($companyPhone)',
        'status': 'بانتظار رد الشركة',
      });
      _orderSeq++;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إرسال طلب كورسيك إلى الشركة ($companyPhone)'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F1C2E),
          titleSpacing: 8,
          title: Row(
            children: [
              const CoursakMapLogo(size: 38),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$brandName • $cityName',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Text(
                    'رقم الشركة: $companyPhone',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF2DD4BF)),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'خريطة $cityName',
              icon: const Icon(Icons.map),
              onPressed: () => _openGoogleMaps(defaultCoords),
            ),
            IconButton(
              tooltip: 'اتصال مباشر على $companyPhone',
              icon: const Icon(Icons.call),
              onPressed: _callCompanyDirect,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _callCompanyDirect,
          icon: const Icon(Icons.phone_in_talk),
          label: const Text('اتصال $companyPhone'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
          children: [
            Container(
              height: 145,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF15324B), Color(0xFF0E1D2B)],
                ),
                border: Border.all(color: Colors.white12),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _CoursakMapPinPainter()),
                  ),
                  Positioned(
                    top: 10,
                    right: 12,
                    child: Chip(
                      backgroundColor: Colors.black54,
                      label: Text('$brandName • $cityName'),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 12,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openGoogleMaps(defaultCoords),
                      icon: const Icon(Icons.location_on),
                      label: const Text('فتح Google Maps'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: const Color(0xFF2DD4BF).withValues(alpha: 0.45),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'طلب تاكسي جديد',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _fromController,
                      decoration: const InputDecoration(
                        labelText: 'نقطة الانطلاق',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _toController,
                      decoration: const InputDecoration(
                        labelText: 'الوجهة',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _createCustomerOrder,
                            icon: const Icon(Icons.local_taxi),
                            label: const Text('إرسال الطلب للشركة'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: _callCompanyDirect,
                          icon: const Icon(Icons.call),
                          label: const Text(companyPhone),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'طلباتي الحالية',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            ...List.generate(orders.length, (index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${order['id']} - ${order['client']}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Chip(label: Text(order['status']!)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('الموقع: ${order['area']}'),
                      Text('النوع: ${order['type']}'),
                      const SizedBox(height: 8),
                      IconButton.filledTonal(
                        tooltip: 'فتح الموقع على الخريطة',
                        onPressed: () => _openGoogleMaps(order['coords']!),
                        icon: const Icon(Icons.map),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
