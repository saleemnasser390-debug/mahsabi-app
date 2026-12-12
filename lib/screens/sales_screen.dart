import 'package:flutter/material.dart';
import '../models/invoice.dart';
import '../models/product.dart';
import '../database/db_helper.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  List<Product> products = [];
  List<InvoiceItem> cart = [];
  String paymentType = 'نقدي';
  double discount = 0;
  final searchController = TextEditingController();
  final discountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final data = await DBHelper.getProducts();
    setState(() {
      products = data.map((e) => Product(
        id: e['id'] as int,
        name: e['name'] as String,
        category: (e['category'] as String?) ?? 'عام',
        barcode: (e['barcode'] as String?) ?? '',
        buyPrice: (e['buyPrice'] as num).toDouble(),
        sellPrice: (e['sellPrice'] as num).toDouble(),
        stock: e['stock'] as int,
        minStock: e['minStock'] as int,
      )).toList();
    });
  }

  List<Product> get filteredProducts {
    if (searchController.text.isEmpty) return products;
    return products.where((p) => p.name.contains(searchController.text)).toList();
  }

  void addToCart(Product product) {
    setState(() {
      final index = cart.indexWhere((e) => e.productName == product.name);
      if (index >= 0) cart[index].qty++;
      else cart.add(InvoiceItem(productName: product.name, price: product.sellPrice));
    });
  }

  double get subTotal => cart.fold(0, (sum, item) => sum + item.total);
  double get grandTotal => subTotal - discount;

  Future<void> checkout() async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('السلة فارغة')));
      return;
    }
    final invoiceId = await DBHelper.insertInvoice({
      'customerName': 'زبون عام',
      'paymentType': paymentType,
      'discount': discount,
      'total': grandTotal,
      'date': DateTime.now().toIso8601String(),
    });
    for (var item in cart) {
      await DBHelper.insertInvoiceItem({'invoiceId': invoiceId, 'productName': item.productName, 'price': item.price, 'qty': item.qty});
      await DBHelper.decreaseStock(item.productName, item.qty);
    }
    await _loadProducts();
    if (!mounted) return;
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('تم حفظ الفاتورة ✅'),
      content: Text('الدفع: $paymentType\nالإجمالي: $grandTotal ريال\nرقم الفاتورة: $invoiceId'),
      actions: [TextButton(onPressed: () { setState(() { cart.clear(); discount = 0; discountController.clear(); }); Navigator.pop(context); }, child: const Text('فاتورة جديدة'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المبيعات'), centerTitle: true, backgroundColor: Colors.blue.shade800, foregroundColor: Colors.white),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(10), child: TextField(controller: searchController, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: 'ابحث عن صنف...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
        Expanded(flex: 2, child: products.isEmpty ? const Center(child: Text('لا توجد أصناف - أضف من المخزون أولاً')) : GridView.builder(padding: const EdgeInsets.symmetric(horizontal: 10), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.4, crossAxisSpacing: 8, mainAxisSpacing: 8), itemCount: filteredProducts.length, itemBuilder: (context, index) {
          final p = filteredProducts[index];
          return InkWell(onTap: () => addToCart(p), child: Card(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text('${p.sellPrice} ريال', style: TextStyle(color: Colors.blue.shade800)), Text('المخزون: ${p.stock}', style: const TextStyle(fontSize: 12, color: Colors.grey))])));
        })),
        const Divider(),
        Expanded(flex: 2, child: cart.isEmpty ? const Center(child: Text('السلة فارغة')) : ListView.builder(itemCount: cart.length, itemBuilder: (context, index) {
          final item = cart[index];
          return ListTile(title: Text(item.productName), subtitle: Text('${item.price} × ${item.qty}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.remove, size: 20), onPressed: () => setState(() { if (item.qty > 1) item.qty--; else cart.removeAt(index); })), Text('${item.total}'), IconButton(icon: const Icon(Icons.add, size: 20), onPressed: () => setState(() => item.qty++)), IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => setState(() => cart.removeAt(index)))]));
        })),
        Container(padding: const EdgeInsets.all(12), color: Colors.grey.shade100, child: Column(children: [
          Row(children: [Expanded(child: TextField(controller: discountController, keyboardType: TextInputType.number, onChanged: (v) => setState(() => discount = double.tryParse(v) ?? 0), decoration: const InputDecoration(labelText: 'الخصم', border: OutlineInputBorder()))), const SizedBox(width: 10), Expanded(child: DropdownButtonFormField<String>(value: paymentType, items: const [DropdownMenuItem(value: 'نقدي', child: Text('نقدي')), DropdownMenuItem(value: 'آجل', child: Text('آجل'))], onChanged: (v) => setState(() => paymentType = v!), decoration: const InputDecoration(border: OutlineInputBorder())))]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('الإجمالي: $subTotal ريال'), Text('بعد الخصم: $grandTotal ريال', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green))]),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(onPressed: checkout, icon: const Icon(Icons.check), label: const Text('إتمام البيع', style: TextStyle(fontSize: 16)), style: ElevatedButton.styleFrom(backgroundColor: Colors.green))),
        ])),
      ]),
    );
  }
}
