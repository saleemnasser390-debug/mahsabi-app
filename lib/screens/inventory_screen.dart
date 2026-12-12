
import 'package:flutter/material.dart';
import '../models/product.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<Product> products = [
    Product(id: 1, name: 'شاحن سامسونج', category: 'شواحن', buyPrice: 3000, sellPrice: 5000, stock: 20),
    Product(id: 2, name: 'سماعة بلوتوث', category: 'سماعات', buyPrice: 8000, sellPrice: 12000, stock: 2, minStock: 3),
    Product(id: 3, name: 'شاشة جوال A52', category: 'قطع غيار', buyPrice: 18000, sellPrice: 25000, stock: 8),
    Product(id: 4, name: 'بطارية آيفون 11', category: 'قطع غيار', buyPrice: 12000, sellPrice: 18000, stock: 10),
    Product(id: 5, name: 'كفر جوال', category: 'اكسسوارات', buyPrice: 1500, sellPrice: 3000, stock: 50),
  ];

  String selectedCategory = 'الكل';
  final searchController = TextEditingController();

  List<String> get categories {
    final cats = products.map((p) => p.category).toSet().toList();
    return ['الكل', ...cats];
  }

  List<Product> get filteredProducts {
    var list = products;
    if (selectedCategory != 'الكل') {
      list = list.where((p) => p.category == selectedCategory).toList();
    }
    if (searchController.text.isNotEmpty) {
      list = list.where((p) => p.name.contains(searchController.text)).toList();
    }
    return list;
  }

  int get lowStockCount => products.where((p) => p.isLowStock).length;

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
              Text(editProduct == null ? 'إضافة صنف جديد ➕' : 'تعديل صنف ✏️',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'التصنيف (شواحن، سماعات، قطع غيار...)', border: OutlineInputBorder())),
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
              TextField(controller: barcodeCtrl, decoration: const InputDecoration(labelText: 'الباركود (اختياري)', prefixIcon: Icon(Icons.qr_code), border: OutlineInputBorder())),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.isEmpty) return;
                    setState(() {
                      if (editProduct == null) {
                        products.add(Product(
                          id: products.length + 1,
                          name: nameCtrl.text,
                          category: catCtrl.text.isEmpty ? 'عام' : catCtrl.text,
                          barcode: barcodeCtrl.text,
                          buyPrice: double.tryParse(buyCtrl.text) ?? 0,
                          sellPrice: double.tryParse(sellCtrl.text) ?? 0,
                          stock: int.tryParse(stockCtrl.text) ?? 0,
                          minStock: int.tryParse(minCtrl.text) ?? 3,
                        ));
                      } else {
                        final index = products.indexOf(editProduct);
                        products[index] = Product(
                          id: editProduct.id,
                          name: nameCtrl.text,
                          category: catCtrl.text,
                          barcode: barcodeCtrl.text,
                          buyPrice: double.tryParse(buyCtrl.text) ?? 0,
                          sellPrice: double.tryParse(sellCtrl.text) ?? 0,
                          stock: int.tryParse(stockCtrl.text) ?? 0,
                          minStock: int.tryParse(minCtrl.text) ?? 3,
                        );
                      }
                    });
                    Navigator.pop(context);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('المخزون'),
        centerTitle: true,
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddProductSheet(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة صنف'),
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [
          // تنبيه نقص المخزون
          if (lowStockCount > 0)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
              child: Text('⚠️ تنبيه: $lowStockCount أصناف قاربت على النفاد!',
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),

          // بحث
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ابحث عن صنف...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // تصنيفات
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: categories.map((c) => Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(
                  label: Text(c),
                  selected: selectedCategory == c,
                  onSelected: (_) => setState(() => selectedCategory = c),
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 10),

          // قائمة الأصناف
          Expanded(
            child: ListView.builder(
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final p = filteredProducts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: p.isLowStock ? Colors.red : Colors.orange,
                      child: Text('${p.stock}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${p.category} | شراء: ${p.buyPrice} | بيع: ${p.sellPrice}\nربح: ${p.profit} ريال ${p.isLowStock ? '| ⚠️ قارب ينفد' : ''}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.remove, size: 20), onPressed: () => setState(() { if (p.stock > 0) p.stock--; })),
                        IconButton(icon: const Icon(Icons.add, size: 20), onPressed: () => setState(() => p.stock++)),
                        IconButton(icon: const Icon(Icons.edit, size: 20, color: Colors.blue), onPressed: () => showAddProductSheet(editProduct: p)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
