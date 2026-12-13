import 'package:flutter/material.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final List<Map<String, dynamic>> products = [
    {'name': 'شاحن سامسونج', 'price': 5000, 'qty': 0, 'icon': Icons.charging_station},
    {'name': 'سماعة بلوتوث', 'price': 12000, 'qty': 0, 'icon': Icons.headphones},
    {'name': 'كفر ايفون', 'price': 3500, 'qty': 0, 'icon': Icons.phone_iphone},
    {'name': 'لاصق شاشة', 'price': 2000, 'qty': 0, 'icon': Icons.phone_android},
  ];

  int get total => products.fold(0, (s, p) => s + (p['price'] as int) * (p['qty'] as int));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('المبيعات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, i) {
                final p = products[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Container(
                        width: 55, height: 55,
                        decoration: BoxDecoration(color: Colors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                        child: Icon(p['icon'], color: Colors.green, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${p['price']} ريال', style: const TextStyle(color: Colors.grey)),
                        ],
                      )),
                      InkWell(
                        onTap: () => setState(() { if (p['qty'] > 0) p['qty']--; }),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle), child: const Icon(Icons.remove, size: 18)),
                      ),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${p['qty']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                      InkWell(
                        onTap: () => setState(() => p['qty']++),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle), child: const Icon(Icons.add, size: 18, color: Colors.white)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('الإجمالي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Text('$total ريال', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
                ]),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity, height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (total == 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر منتج أولاً')));
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم البيع بنجاح ✅ الإجمالي: $total ريال')));
                      setState(() { for (var p in products) { p['qty'] = 0; } });
                    },
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('إتمام البيع + فاتورة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
