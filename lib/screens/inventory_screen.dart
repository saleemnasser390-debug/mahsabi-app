import 'package:flutter/material.dart';
import '../models/product.dart';
import '../database/db_helper.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<Product> products = [];
  String selectedCategory = 'الكل';
  final searchController = TextEditingController();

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

  List<String> get categories {
    final cats = products.map((p) => p.category).toSet().toList();
    return ['الكل', ...cats];
  }

  List<Product> get filteredProducts {
    var list = products;
    if (selectedCategory != 'الكل') list = list.where((p) => p.category == selectedCategory).toList();
    if (searchController.text.isNotEmpty) list = list.where((p) => p.name.contains(searchController.text)).toList();
    return list;
  }

  void showAddProductSheet({Product? editProduct}) {
    final nameCtrl = TextEditingController(text: editProduct?.name ?? '');
    final catCtrl = TextEditingController(text: editProduct?.category ?? '');
    final buyCtrl = TextEditingController(text: editProduct == null ? '' : editProduct.buyPrice.toStringAsFixed(0));
    final sellCtrl = TextEditingController(text: editProduct == null ? '' : editProduct.sellPrice.toStringAsFixed(0));
    final stockCtrl = TextEditingController(text: editProduct == null ? '' : editProduct.stock.toString());
    final minCtrl = TextEditingController(text: editProduct == null ? '3' : editProduct.minStock.toString());
    final barcodeCtrl = TextEditingController(text: editProduct?.barcode ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(editProduct == null ? 'إضافة صنف جديد' : 'تعديل صنف', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'التصنيف', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: buyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الشراء', border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: sellCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر البيع', border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية', border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تنبيه عند', border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              TextField(controller: barcodeCtrl, decoration: const InputDecoration(labelText: 'الباركود', prefixIcon: Icon(Icons.qr_code), border: OutlineInputBorder())),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.isEmpty) return;
                    final data = {
                      'name': nameCtrl.text,
                      'category': catCtrl.text.isEmpty ? 'عام' : catCtrl.text,
                      'barcode': barcodeCtrl.text,
                      'buyPrice': double.tryParse(buyCtrl.text) ?? 0,
                      'sellPrice': double.tryParse(sellCtrl.text) ?? 0,
                      'stock': int.tryParse(stockCtrl.text) ?? 0,
                      'minStock': int.tryParse(minCtrl.text) ?? 3,
                    };
                    if (editProduct == null) {
                      await DBHelper.insertProduct(data);
                    } else {
                      await DBHelper.updateProduct(editProduct.id, data);
                    }
                    await _loadProducts();
                    if (mounted) Navigator.pop(context);
                  },
                  child: Text(editProduct == null ? 'حفظ الصنف' : 'حفظ التعديل'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lowCount = products.where((p) => p.isLowStock).length;
    return Scaffold(
      appBar: AppBar(title: const Text('المخزون'), centerTitle: true, backgroundColor: Colors.orange.shade700, foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => showAddProductSheet(), icon: const Icon(Icons.add), label: const Text('إضافة صنف'), backgroundColor: Colors.orange),
      body: Column(
        children: [
          if (lowCount > 0)
            Container(width: double.infinity, margin: const EdgeInsets.all(10), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)), child: Text('⚠️ تنبيه: $lowCount أصناف قاربت على النفاد!', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: TextField(controller: searchController, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: 'ابحث عن صنف...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
          const SizedBox(height: 10),
          SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), child: Row(children: categories.map((c) => Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(label: Text(c), selected: selectedCategory == c, onSelected: (_) => setState(() => selectedCategory = c)))).toList())),
          const SizedBox(height: 10),
          Expanded(child: filteredProducts.isEmpty ? const Center(child: Text('لا توجد أصناف - أضف صنف جديد')) : ListView.builder(itemCount: filteredProducts.length, itemBuilder: (context, index) {
            final p = filteredProducts[index];
            return Card(margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), child: ListTile(
              leading: CircleAvatar(backgroundColor: p.isLowStock ? Colors.red : Colors.orange, child: Text('${p.stock}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${p.category} | شراء: ${p.buyPrice} | بيع: ${p.sellPrice}\nربح: ${p.profit} ريال'),
              isThreeLine: true,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.edit, size: 20, color: Colors.blue), onPressed: () => showAddProductSheet(editProduct: p)),
                IconButton(icon: const Icon(Icons.delete, size: 20, color: Colors.red), onPressed: () async { await DBHelper.deleteProduct(p.id); await _loadProducts(); }),
              ]),
            ));
          })),
        ],
      ),
    );
  }
}
