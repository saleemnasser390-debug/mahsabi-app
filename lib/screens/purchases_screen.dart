import 'package:flutter/material.dart';
import 'app_data.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});
  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  Map<String, int> selectedQty = {}; // key = code مثل 01-001
  Map<String, int> purchasePrice = {};
  String search = '';
  String selectedGroupFilter = 'الكل';

  // ===== المجموعات =====
  static List<Map<String, String>> groups = [
    {'code': '01', 'name': 'جوالات'},
    {'code': '02', 'name': 'شواحن'},
    {'code': '03', 'name': 'شاشات'},
    {'code': '04', 'name': 'خوازن طاقة'},
    {'code': '05', 'name': 'سماعات'},
    {'code': '06', 'name': 'كفرات وحماية'},
    {'code': '07', 'name': 'إكسسوارات'},
  ];

  String groupNameOf(String? groupCode) {
    final g = groups.where((x) => x['code'] == groupCode);
    if (g.isEmpty) return groupCode ?? '';
    return g.first['name']!;
  }

  String _nextCodeForGroup(String groupCode) {
    int maxSeq = 0;
    for (var p in AppData.inventory) {
      final code = p['code'].toString(); // 01-001
      if (code.startsWith('$groupCode-')) {
        final seq = int.tryParse(code.split('-').last) ?? 0;
        if (seq > maxSeq) maxSeq = seq;
      }
    }
    final next = (maxSeq + 1).toString().padLeft(3, '0');
    return '$groupCode-$next';
  }

  List<Map<String, dynamic>> get filteredInventory {
    var list = AppData.inventory;
    if (selectedGroupFilter != 'الكل') {
      list = list.where((p) => p['groupCode'].toString() == selectedGroupFilter).toList();
    }
    if (search.isNotEmpty) {
      final s = search.toLowerCase();
      list = list.where((p) => p['name'].toString().toLowerCase().contains(s) || p['code'].toString().toLowerCase().contains(s)).toList();
    }
    return list;
  }

  int get total {
    int sum = 0;
    for (var p in AppData.inventory) {
      final code = p['code'].toString();
      final qty = selectedQty[code] ?? 0;
      if (qty > 0) sum += (purchasePrice[code] ?? int.tryParse(p['price'].toString()) ?? 0) * qty;
    }
    return sum;
  }

  void _addGroup() {
    final nameCtrl = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('مجموعة جديدة'),
      content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المجموعة * مثال: بطاريات', border: OutlineInputBorder())),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        ElevatedButton(onPressed: () {
          if (nameCtrl.text.isEmpty) return;
          final nextGroupCode = (groups.length + 1).toString().padLeft(2, '0');
          setState(() => groups.add({'code': nextGroupCode, 'name': nameCtrl.text}));
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إضافة مجموعة $nextGroupCode - ${nameCtrl.text} ✅')));
        }, child: const Text('حفظ')),
      ],
    ));
  }

  void _addNewProduct({String? initialName}) {
    String selectedGroupCode = groups.first['code']!;
    final nameCtrl = TextEditingController(text: initialName ?? '');
    final buyPriceCtrl = TextEditingController();
    final sellPriceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setDialog) {
        final autoCode = _nextCodeForGroup(selectedGroupCode);
        return AlertDialog(
          title: const Text('صنف جديد - يدخل قائمة الأصناف', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              value: selectedGroupCode,
              decoration: const InputDecoration(labelText: 'المجموعة *', border: OutlineInputBorder()),
              items: groups.map((g) => DropdownMenuItem(value: g['code'], child: Text('${g['code']} - ${g['name']}'))).toList(),
              onChanged: (v) => setDialog(() => selectedGroupCode = v!),
            ),
            const SizedBox(height: 10),
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)), child: Text('رقم الصنف بيكون: $autoCode', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16), textAlign: TextAlign.center)),
            const SizedBox(height: 10),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف *', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: buyPriceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الشراء', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: sellPriceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر البيع', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية في هذه الفاتورة', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            Text('المجموعة: ${groupNameOf(selectedGroupCode)} - الكود: $autoCode', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(onPressed: () async {
              if (nameCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب اسم الصنف')));
                return;
              }
              final code = _nextCodeForGroup(selectedGroupCode);
              final qty = int.tryParse(qtyCtrl.text) ?? 0;
              setState(() {
                AppData.inventory.add({
                  'code': code,
                  'groupCode': selectedGroupCode,
                  'groupName': groupNameOf(selectedGroupCode),
                  'name': nameCtrl.text,
                  'stock': 0,
                  'price': sellPriceCtrl.text,
                  'buyPrice': int.tryParse(buyPriceCtrl.text) ?? 0,
                });
                selectedQty[code] = qty;
                purchasePrice[code] = int.tryParse(buyPriceCtrl.text) ?? 0;
              });
              await AppData.save();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إضافة: ${nameCtrl.text} - كود $code ✅')));
            }, child: const Text('أضف للفاتورة')),
          ],
        );
      }),
    );
  }

  void _showPaymentDialog() {
    if (total == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر بضاعة أولاً')));
      return;
    }
    String paymentType = 'نقدي';
    int selectedAccountIndex = -1;
    List<Map<String, dynamic>> getAccounts() {
      if (paymentType == 'نقدي') return AppData.accountsList.where((a) => a['type'] == 'daily_cash').toList();
      if (paymentType == 'بنكي') return AppData.accountsList.where((a) => a['type'] == 'bank').toList();
      if (paymentType == 'آجل') return AppData.accountsList.where((a) => a['type'] == 'supplier').toList();
      return AppData.accountsList;
    }
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setDialog) {
        final accounts = getAccounts();
        if (selectedAccountIndex >= accounts.length) selectedAccountIndex = -1;
        return AlertDialog(
          title: const Text('فاتورة شراء - طريقة الدفع', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('الإجمالي: $total ريال', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, children: ['نقدي', 'بنكي', 'آجل', 'إلى حساب'].map((t) {
              final sel = paymentType == t;
              return ChoiceChip(label: Text(t), selected: sel, selectedColor: Colors.blue.shade800, labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold), onSelected: (_) => setDialog(() { paymentType = t; selectedAccountIndex = -1; }));
            }).toList()),
            const SizedBox(height: 14),
            if (paymentType == 'نقدي') const Text('بيتخصم من صندوق اليومية', style: TextStyle(color: Colors.grey)),
            if (paymentType != 'نقدي')
              accounts.isEmpty
                  ? Text(paymentType == 'بنكي' ? 'أضف بنك من الحسابات أولاً' : paymentType == 'آجل' ? 'أضف مورد من الحسابات أولاً' : 'أضف حساب أولاً', style: const TextStyle(color: Colors.red))
                  : DropdownButtonFormField<int>(value: selectedAccountIndex == -1 ? null : selectedAccountIndex, decoration: InputDecoration(labelText: paymentType == 'آجل' ? 'اختر المورد' : 'اختر الحساب', border: const OutlineInputBorder()), items: List.generate(accounts.length, (i) => DropdownMenuItem(value: i, child: Text('${accounts[i]['name']} - رصيده: ${accounts[i]['balance']}'))), onChanged: (v) => setDialog(() => selectedAccountIndex = v ?? -1)),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(onPressed: () async {
              if (paymentType != 'نقدي' && selectedAccountIndex == -1) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر الحساب أولاً')));
                return;
              }
              await _finishPurchase(paymentType, selectedAccountIndex, getAccounts());
              Navigator.pop(context);
            }, child: const Text('إتمام الشراء')),
          ],
        );
      }),
    );
  }

  Future<void> _finishPurchase(String paymentType, int accIndex, List<Map<String, dynamic>> accounts) async {
    String paymentText = paymentType;
    if (paymentType == 'نقدي') {
      final idx = AppData.accountsList.indexWhere((a) => a['type'] == 'daily_cash');
      if (idx != -1) {
        AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) - total;
        paymentText = 'نقدي - صندوق اليومية';
      }
    } else {
      final chosen = accounts[accIndex];
      final realIdx = AppData.accountsList.indexOf(chosen);
      if (realIdx != -1) {
        AppData.accountsList[realIdx]['balance'] = (AppData.accountsList[realIdx]['balance'] as int) - total;
        paymentText = '$paymentType - ${chosen['name']}';
      }
    }
    String itemsText = '';
    for (var p in AppData.inventory) {
      final code = p['code'].toString();
      final qty = selectedQty[code] ?? 0;
      if (qty > 0) {
        p['stock'] = (int.tryParse(p['stock'].toString()) ?? 0) + qty;
        itemsText += '[${p['code']}] ${p['name']} x$qty - ';
      }
    }
    setState(() {
      AppData.invoices.insert(0, 'فاتورة شراء - $total ريال - $paymentText\n$itemsText');
      selectedQty.clear();
    });
    await AppData.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الشراء ✅ $total ريال - $paymentText - دخل المخزون')));
  }

  @override
  Widget build(BuildContext context) {
    final list = filteredInventory;
    final notFound = search.isNotEmpty && list.isEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('المشتريات', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(decoration: InputDecoration(hintText: 'ابحث بالاسم أو بالكود... مثال: 02-001 أو شاحن', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), fillColor: Colors.white, filled: true), onChanged: (v) => setState(() => search = v))),
        SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
          ...['الكل', ...groups.map((g) => g['code']!)].map((f) {
            final selected = selectedGroupFilter == f;
            final label = f == 'الكل' ? 'الكل' : '${f} - ${groupNameOf(f)}';
            return Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => setState(() => selectedGroupFilter = f), selectedColor: Colors.orange.shade800, labelStyle: TextStyle(color: selected ? Colors.white : Colors.black)));
          }),
          TextButton.icon(onPressed: _addGroup, icon: const Icon(Icons.add, size: 16), label: const Text('مجموعة +')),
        ])),
        const SizedBox(height: 8),
        if (notFound)
          Container(margin: const EdgeInsets.symmetric(horizontal: 16), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.shade200)), child: Column(children: [Text('الصنف "$search" مش موجود', style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: () => _addNewProduct(initialName: search), icon: const Icon(Icons.add), label: const Text('أضف صنف جديد بهذا الاسم'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white)))])),
        if (!notFound) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () => _addNewProduct(), icon: const Icon(Icons.add), label: const Text('أضف صنف جديد + كود تلقائي')))),
        const SizedBox(height: 10),
        Expanded(child: list.isEmpty && !notFound ? const Center(child: Text('لا توجد أصناف في هذه المجموعة\nاضغط أضف صنف جديد', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))) : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: list.length, itemBuilder: (context, i) {
          final p = list[i];
          final code = p['code']?.toString() ?? '';
          final qty = selectedQty[code] ?? 0;
          final buyPrice = purchasePrice[code] ?? int.tryParse(p['price'].toString()) ?? 0;
          return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(children: [
            Row(children: [
              Container(width: 65, height: 50, decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(code, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 13)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('${groupNameOf(p['groupCode']?.toString())} - متوفر: ${p['stock']} - بيع: ${p['price']} ريال', style: const TextStyle(color: Colors.grey, fontSize: 12))])),
              InkWell(onTap: () => setState(() { if (qty > 0) selectedQty[code] = qty - 1; }), child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle), child: const Icon(Icons.remove, size: 18))),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('$qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              InkWell(onTap: () => setState(() => selectedQty[code] = qty + 1), child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle), child: const Icon(Icons.add, size: 18, color: Colors.white))),
            ]),
            if (qty > 0) Padding(padding: const EdgeInsets.only(top: 8), child: TextField(keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'سعر الشراء لهذا الصنف', hintText: '$buyPrice', border: const OutlineInputBorder(), isDense: true), onChanged: (v) => purchasePrice[code] = int.tryParse(v) ?? buyPrice)),
          ]));
        })),
        Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))), child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('إجمالي الشراء', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('$total ريال', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange.shade800))]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: _showPaymentDialog, icon: const Icon(Icons.shopping_cart), label: const Text('إتمام الشراء + اختر الدفع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        ])),
      ]),
    );
  }
}
