import 'package:flutter/material.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final items = [
      {'name': 'شاحن سامسونج', 'stock': 24, 'price': '5000'},
      {'name': 'سماعة بلوتوث', 'stock': 8, 'price': '12000'},
      {'name': 'كفر ايفون', 'stock': 2, 'price': '3500'},
      {'name': 'لاصق شاشة', 'stock': 45, 'price': '2000'},
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('المخزون', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          final low = (item['stock'] as int) < 5;
          return InkWell(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item['name']} - المتبقي ${item['stock']}'))),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.purple.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.inventory_2, color: Colors.purple)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${item['price']} ريال', style: const TextStyle(color: Colors.grey)),
                  ])),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: low ? Colors.red.withOpacity(0.12) : Colors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(20)), child: Text(low ? 'قليل! ${item['stock']}' : 'متوفر ${item['stock']}', style: TextStyle(color: low ? Colors.red : Colors.green, fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('إضافة منتج جديد'))),
        backgroundColor: Colors.purple, label: const Text('منتج جديد'), icon: const Icon(Icons.add),
      ),
    );
  }
}
