import 'package:flutter/material.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final List<Map<String, dynamic>> products = [
    {'name': 'شاحن سامسونج', 'price': 5000, 'qty': 0},
    {'name': 'سماعة بلوتوث', 'price': 12000, 'qty': 0},
    {'name': 'كفر ايفون', 'price': 3500, 'qty': 0},
  ];

  final List<String> invoices = [];

  int get total => products.fold(0, (s, p) => s + (p['price'] as int) * (p['qty'] as int));

  void _addProductToSale() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('أضف صنف للبيع'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعر', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isEmpty) return;
              setState(() => products.add({'name': nameCtrl.text, 'price': int.tryParse(priceCtrl.text) ?? 0, 'qty': 1}));
              Navigator.pop(context);
            },
            child: const Text('إضافة')),
        ],
      ),
    );
  }

  void _finishSale() {
    if (total == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر منتج أولاً')));
      return;
    }
    final invoiceNo = invoices.length + 1;
    final itemsText = products.where((p) => p['qty'] > 0).map((p) => '${p['name']} x${p['qty']}').join(' - ');
    setState(() {
      invoices.insert(0, 'فاتورة #$invoiceNo - $total ريال\n$itemsText');
      for (var p in products) { p['qty'] = 0; }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حفظ فاتورة #$invoiceNo ✅ - $total ريال')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('المبيعات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.add_circle, color: Colors.blue, size: 28), onPressed: _addProductToSale),
        ],
      ),
      body: Column(
        children: [
          if (invoices.isNotEmpty)
            Container(
              height: 90,
              padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: invoices.length,
                itemBuilder: (context, i) => Container(
                  width: 220, margin: const EdgeInsets.only(left: 10), padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)),
                  child: Text(invoices[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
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
                      Container(width: 55, height: 55, decoration: BoxDecoration(color: Colors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.shopping_bag, color: Colors.green)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('${p['price']} ريال', style: const TextStyle(color: Colors.grey)),
                      ])),
                      InkWell(onTap: () => setState(() { if (p['qty'] > 0) p['qty']--; }), child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle), child: const Icon(Icons.remove, size: 18))),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${p['qty']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                      InkWell(onTap: () => setState(() => p['qty']++), child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle), child: const Icon(Icons.add, size: 18, color: Colors.white))),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('الإجمالي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text('$total ريال', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity, height: 55,
                child: ElevatedButton.icon(
                  onPressed: _finishSale,
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('إتمام البيع + فاتورة جديدة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
