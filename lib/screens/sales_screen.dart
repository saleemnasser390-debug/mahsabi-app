import 'package:flutter/material.dart';
import 'app_data.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  List<Map<String, dynamic>> get products => AppData.saleProducts;
  List<String> get invoices => AppData.invoices;

  int get total => products.fold(0, (s, p) => s + (int.tryParse(p['price'].toString()) ?? 0) * (int.tryParse(p['qty'].toString()) ?? 0));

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
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              setState(() => AppData.saleProducts.add({'name': nameCtrl.text, 'price': int.tryParse(priceCtrl.text) ?? 0, 'qty': 1}));
              await AppData.save();
              Navigator.pop(context);
            },
            child: const Text('إضافة')),
        ],
      ),
    );
  }

  // ===== اختيار طريقة الدفع =====
  void _showPaymentDialog() {
    if (total == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر منتج أولاً')));
      return;
    }
    String paymentType = 'نقدي'; // نقدي، بنكي، آجل، إلى حساب
    int selectedAccountIndex = -1;

    // الحسابات المتاحة حسب النوع
    List<Map<String, dynamic>> getAccountsForType() {
      if (paymentType == 'بنكي') return AppData.accountsList.where((a) => a['type'] == 'bank').toList();
      if (paymentType == 'آجل') return AppData.accountsList.where((a) => a['type'] == 'customer').toList();
      if (paymentType == 'إلى حساب') return AppData.accountsList;
      return [];
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialog) {
          final accounts = getAccountsForType();
          if (selectedAccountIndex >= accounts.length) selectedAccountIndex = -1;
          return AlertDialog(
            title: const Text('طريقة الدفع', style: TextStyle(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('الإجمالي: $total ريال', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(height: 16),
                // أزرار الأنواع
                Wrap(spacing: 8, children: ['نقدي', 'بنكي', 'آجل', 'إلى حساب'].map((t) {
                  final sel = paymentType == t;
                  return ChoiceChip(
                    label: Text(t),
                    selected: sel,
                    selectedColor: Colors.blue.shade800,
                    labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                    onSelected: (_) => setDialog(() { paymentType = t; selectedAccountIndex = -1; }),
                  );
                }).toList()),
                const SizedBox(height: 16),
                if (paymentType == 'نقدي')
                  const Text('بيروح لصندوق اليومية', style: TextStyle(color: Colors.grey)),
                if (paymentType == 'بنكي' || paymentType == 'آجل' || paymentType == 'إلى حساب')
                  accounts.isEmpty
                      ? Text(paymentType == 'بنكي' ? 'ما عندك بنك، روح الحسابات وأضف بنك أولاً' : paymentType == 'آجل' ? 'ما عندك عميل، روح الحسابات وأضف عميل أولاً' : 'ما عندك حسابات، روح الحسابات وأضف حساب أولاً', style: const TextStyle(color: Colors.red))
                      : DropdownButtonFormField<int>(
                          value: selectedAccountIndex == -1 ? null : selectedAccountIndex,
                          decoration: InputDecoration(labelText: paymentType == 'بنكي' ? 'اختر البنك' : paymentType == 'آجل' ? 'اختر العميل' : 'اختر الحساب', border: const OutlineInputBorder()),
                          items: List.generate(accounts.length, (i) => DropdownMenuItem(value: i, child: Text('${accounts[i]['name']} - رصيده: ${accounts[i]['balance']}'))),
                          onChanged: (v) => setDialog(() => selectedAccountIndex = v ?? -1),
                        ),
              ]),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  // تحقق
                  if ((paymentType == 'بنكي' || paymentType == 'آجل' || paymentType == 'إلى حساب') && selectedAccountIndex == -1) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر الحساب أولاً')));
                    return;
                  }
                  await _finishSale(paymentType, selectedAccountIndex, getAccountsForType());
                  Navigator.pop(context);
                },
                child: const Text('إتمام البيع')),
            ],
          );
        },
      ),
    );
  }

  Future<void> _finishSale(String paymentType, int accIndex, List<Map<String, dynamic>> accounts) async {
    final invoiceNo = invoices.length + 1;
    final itemsText = products.where((p) => (p['qty'] as int) > 0).map((p) => '${p['name']} x${p['qty']}').join(' - ');

    String paymentText = paymentType;
    Map<String, dynamic>? targetAccount;

    if (paymentType == 'نقدي') {
      // يدخل صندوق اليومية
      final idx = AppData.accountsList.indexWhere((a) => a['type'] == 'daily_cash');
      if (idx != -1) {
        AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) + total;
        targetAccount = AppData.accountsList[idx];
        paymentText = 'نقدي - صندوق اليومية';
      }
    } else {
      // بنكي / آجل / إلى حساب
      final chosen = accounts[accIndex];
      final realIdx = AppData.accountsList.indexOf(chosen);
      if (realIdx != -1) {
        AppData.accountsList[realIdx]['balance'] = (AppData.accountsList[realIdx]['balance'] as int) + total;
        targetAccount = AppData.accountsList[realIdx];
        paymentText = '$paymentType - ${chosen['name']}';
      }
    }

    setState(() {
      AppData.invoices.insert(0, 'فاتورة #$invoiceNo - $total ريال - $paymentText\n$itemsText');
      for (var p in products) { p['qty'] = 0; }
    });
    await AppData.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم البيع ✅ $total ريال - $paymentText')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('المبيعات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0,
        actions: [IconButton(icon: const Icon(Icons.add_circle, color: Colors.blue, size: 28), onPressed: _addProductToSale)],
      ),
      body: Column(children: [
        if (invoices.isNotEmpty)
          Container(
            height: 90,
            padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: invoices.length,
              itemBuilder: (context, i) => Container(width: 260, margin: const EdgeInsets.only(left: 10), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)), child: Text(invoices[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
            ),
          ),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('لا توجد منتجات للبيع\nاضغط + وأضف صنف', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        Container(width: 55, height: 55, decoration: BoxDecoration(color: Colors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.shopping_bag, color: Colors.green)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('${p['price']} ريال', style: const TextStyle(color: Colors.grey))])),
                        InkWell(onTap: () => setState(() { if (p['qty'] > 0) p['qty']--; }), child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle), child: const Icon(Icons.remove, size: 18))),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${p['qty']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                        InkWell(onTap: () => setState(() => p['qty']++), child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle), child: const Icon(Icons.add, size: 18, color: Colors.white))),
                      ]),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('الإجمالي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('$total ريال', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800))]),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: _showPaymentDialog, icon: const Icon(Icons.receipt_long), label: const Text('إتمام البيع + اختر الدفع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
          ]),
        ),
      ]),
    );
  }
}
