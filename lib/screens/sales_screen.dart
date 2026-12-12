import 'package:flutter/material.dart';
import '../models/invoice.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  // أصناف تجريبية - بعدين بتيجي من المخزون
  final List<Map<String, dynamic>> products = [
    {'name': 'شاحن سامسونج', 'price': 5000.0, 'stock': 20},
    {'name': 'سماعة بلوتوث', 'price': 12000.0, 'stock': 15},
    {'name': 'شاشة جوال', 'price': 25000.0, 'stock': 8},
    {'name': 'بطارية آيفون', 'price': 18000.0, 'stock': 10},
    {'name': 'كفر جوال', 'price': 3000.0, 'stock': 50},
    {'name': 'لاصق حماية', 'price': 2000.0, 'stock': 40},
  ];

  List<InvoiceItem> cart = [];
  String paymentType = 'نقدي';
  String customerName = 'زبون عام';
  double discount = 0;
  final searchController = TextEditingController();
  final discountController = TextEditingController();

  List<Map<String, dynamic>> get filteredProducts {
    if (searchController.text.isEmpty) return products;
    return products.where((p) =>
      p['name'].toString().contains(searchController.text)
    ).toList();
  }

  void addToCart(Map<String, dynamic> product) {
    setState(() {
      final index = cart.indexWhere((e) => e.productName == product['name']);
      if (index >= 0) {
        cart[index].qty++;
      } else {
        cart.add(InvoiceItem(
          productName: product['name'],
          price: product['price'],
        ));
      }
    });
  }

  double get subTotal => cart.fold(0, (sum, item) => sum + item.total);
  double get grandTotal => subTotal - discount;

  void checkout() {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('السلة فارغة، أضف صنف أولاً')),
      );
      return;
    }

    // هنا بنحفظ الفاتورة في قاعدة البيانات
    // وبنخصم من المخزون تلقائياً

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تم حفظ الفاتورة ✅'),
        content: Text(
          'الزبون: $customerName\n'
          'الدفع: $paymentType\n'
          'الإجمالي: ${grandTotal.toStringAsFixed(0)} ريال',
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                cart.clear();
                discount = 0;
                discountController.clear();
              });
              Navigator.pop(context);
            },
            child: const Text('فاتورة جديدة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المبيعات'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // البحث
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ابحث عن صنف...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // قائمة الأصناف
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final p = filteredProducts[index];
                return InkWell(
                  onTap: () => addToCart(p),
                  child: Card(
                    elevation: 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('${p['price']} ريال', style: TextStyle(color: Colors.blue.shade800)),
                        Text('المخزون: ${p['stock']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(),

          // السلة
          Expanded(
            flex: 2,
            child: cart.isEmpty
                ? const Center(child: Text('السلة فارغة'))
                : ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return ListTile(
                        title: Text(item.productName),
                        subtitle: Text('${item.price} × ${item.qty}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 20),
                              onPressed: () => setState(() {
                                if (item.qty > 1) item.qty--;
                                else cart.removeAt(index);
                              }),
                            ),
                            Text('${item.total}'),
                            IconButton(
                              icon: const Icon(Icons.add, size: 20),
                              onPressed: () => setState(() => item.qty++),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => setState(() => cart.removeAt(index)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // الإجمالي والدفع
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey.shade100,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: discountController,
                        keyboardType: TextInputType.number,
                        onChanged: (v) => setState(() => discount = double.tryParse(v) ?? 0),
                        decoration: const InputDecoration(
                          labelText: 'الخصم',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: paymentType,
                        items: const [
                          DropdownMenuItem(value: 'نقدي', child: Text('نقدي 💵')),
                          DropdownMenuItem(value: 'آجل', child: Text('آجل � دفتر')),
                        ],
                        onChanged: (v) => setState(() => paymentType = v!),
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('الإجمالي: $subTotal ريال'),
                    Text('بعد الخصم: $grandTotal ريال',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: checkout,
                    icon: const Icon(Icons.check),
                    label: const Text('إتمام البيع وطباعة الفاتورة', style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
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
