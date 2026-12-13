import 'package:flutter/material.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final jobs = [
      {'name': 'أحمد - سامسونج A12', 'problem': 'شاشة مكسورة', 'price': '25000', 'status': 'قيد الصيانة', 'color': Colors.orange},
      {'name': 'محمد - ايفون 11', 'problem': 'بطارية', 'price': '15000', 'status': 'جاهز', 'color': Colors.green},
      {'name': 'علي - هواوي', 'problem': 'سوكت شحن', 'price': '8000', 'status': 'تم التسليم', 'color': Colors.grey},
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('الصيانة', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: jobs.length,
        itemBuilder: (context, i) {
          final j = jobs[i];
          return InkWell(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${j['name']} - ${j['status']}'))),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.build, color: Colors.orange)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(j['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(j['problem'] as String, style: const TextStyle(color: Colors.grey)),
                    Text('${j['price']} ريال', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ])),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: (j['color'] as Color).withOpacity(0.12), borderRadius: BorderRadius.circular(20)), child: Text(j['status'] as String, style: TextStyle(color: j['color'] as Color, fontWeight: FontWeight.bold, fontSize: 12))),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('إضافة صيانة جديدة - بنسويها بعدين'))),
        backgroundColor: Colors.orange, label: const Text('صيانة جديدة'), icon: const Icon(Icons.add),
      ),
    );
  }
}
