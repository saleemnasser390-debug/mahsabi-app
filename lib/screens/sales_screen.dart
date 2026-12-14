import 'package:flutter/material.dart';
import 'app_data.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  Map<String, int> selectedQty = {};
  Map<String, int> selectedPrice = {};
  String search = '';
  String selectedGroupFilter = 'الكل';
  String mode = 'sale'; // sale أو return
  int selectedInvoiceIndex = -1;
  Map<String, int> returnQty = {};

  static List<Map<String, String>> groups = [
    {'code': '01', 'name': 'جوالات'},
    {'code': '02', 'name': 'شواحن'},
    {'code': '03', 'name': 'شاشات'},
    {'code': '04', 'name': 'خوازن طاقة'},
    {'code': '05', 'name': 'سماعات'},
    {'code': '06', 'name': 'كفرات وحماية'},
    {'code': '07', 'name': 'إكسسوارات'},
  ];

  String groupNameOf(String? code) {
    final g = groups.where((x) => x['code'] == code);
    if (g.isEmpty) return code ?? '';
    return g.first['name']!;
  }

  List<Map<String, dynamic>> get filtered {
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

  int priceOf(Map p) => selectedPrice[p['code'].toString()] ?? int.tryParse(p['price'].toString()) ?? 0;
  int buyPriceOf(Map p) => int.tryParse(p['buyPrice'].toString()) ?? 0;

  int get total {
    int sum = 0;
    for (var p in AppData.inventory) {
      final qty = selectedQty[p['code'].toString()] ?? 0;
      if (qty > 0) sum += priceOf(p) * qty;
    }
    return sum;
  }

  int get totalItems => selectedQty.values.fold(0, (a, b) => a + b);

  Map<String, dynamic>? get selectedInvoice {
    if (selectedInvoiceIndex < 0 || selectedInvoiceIndex >= AppData.saleInvoicesDetail.length) return null;
    return AppData.saleInvoicesDetail[selectedInvoiceIndex];
  }

  int get totalRefund {
    final inv = selectedInvoice;
    if (inv == null) return 0;
    int sum = 0;
    for (var it in inv['items']) {
      final q = returnQty[it['code'].toString()] ?? 0;
      sum += q * (it['price'] as int);
    }
    return sum;
  }

  void _editPrice(Map p) {
    final code = p['code'].toString();
    final ctrl = TextEditingController(text: priceOf(p).toString());
    final buy = buyPriceOf(p);
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('تعديل سعر البيع - [${p['code']}] ${p['name']}'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('سعر الشراء: $buy ريال', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        Text('سعر البيع الحالي: ${priceOf(p)} ريال'),
        const SizedBox(height: 12),
        TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر البيع الجديد', border: OutlineInputBorder())),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        ElevatedButton(onPressed: () async {
          final newPrice = int.tryParse(ctrl.text) ?? priceOf(p);
          Navigator.pop(context);
          if (newPrice < buy) {
            final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
              title: const Text('تنبيه - خسارة!', style: TextStyle(color: Colors.red)),
              content: Text('السعر $newPrice أقل من سعر الشراء $buy\nالفرق: ${buy - newPrice} ريال خسارة\n\nهل تريد تكمل البيع؟'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا، تراجع')),
                ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(context, true), child: const Text('أيوه، كمل البيع')),
              ],
            ));
            if (ok != true) return;
          }
          setState(() => selectedPrice[code] = newPrice);
        }, child: const Text('حفظ السعر')),
      ],
    ));
  }
    void _showPaymentDialog() {
    if (total == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر منتج من المخزون أولاً')));
      return;
    }
    String paymentType = 'نقدي';
    int selectedAccountIndex = -1;
    List<Map<String, dynamic>> getAccountsForType() {
      if (paymentType == 'بنكي') return AppData.accountsList.where((a) => a['type'] == 'bank').toList();
      if (paymentType == 'آجل') return AppData.accountsList.where((a) => a['type'] == 'customer').toList();
      if (paymentType == 'إلى حساب') return AppData.accountsList;
      return [];
    }
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setDialog) {
      final accounts = getAccountsForType();
      if (selectedAccountIndex >= accounts.length) selectedAccountIndex = -1;
      return AlertDialog(
        title: const Text('طريقة الدفع', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('الإجمالي: $total ريال', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
          Text('عدد الأصناف: $totalItems', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Wrap(spacing: 8, children: ['نقدي', 'بنكي', 'آجل', 'إلى حساب'].map((t) {
            final sel = paymentType == t;
            return ChoiceChip(label: Text(t), selected: sel, selectedColor: Colors.blue.shade800, labelStyle: TextStyle(color: sel ? Colors.white : Colors.black, fontWeight: FontWeight.bold), onSelected: (_) => setDialog(() { paymentType = t; selectedAccountIndex = -1; }));
          }).toList()),
          const SizedBox(height: 16),
          if (paymentType == 'نقدي') const Text('بيروح لصندوق اليومية', style: TextStyle(color: Colors.grey)),
          if (paymentType != 'نقدي')
            accounts.isEmpty
                ? Text('ما عندك حساب، روح الحسابات وأضف حساب أولاً', style: const TextStyle(color: Colors.red))
                : DropdownButtonFormField<int>(value: selectedAccountIndex == -1 ? null : selectedAccountIndex, decoration: const InputDecoration(labelText: 'اختر الحساب', border: OutlineInputBorder()), items: List.generate(accounts.length, (i) => DropdownMenuItem(value: i, child: Text('${accounts[i]['name']} - رصيده: ${accounts[i]['balance']}'))), onChanged: (v) => setDialog(() => selectedAccountIndex = v ?? -1)),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () async {
            if (paymentType != 'نقدي' && selectedAccountIndex == -1) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر الحساب أولاً')));
              return;
            }
            await _finishSale(paymentType, selectedAccountIndex, getAccountsForType());
            Navigator.pop(context);
          }, child: const Text('إتمام البيع')),
        ],
      );
    }));
  }

  Future<void> _finishSale(String paymentType, int accIndex, List<Map<String, dynamic>> accounts) async {
    final invoiceNo = AppData.invoices.length + 1;
    List<Map<String, dynamic>> items = [];
    String itemsText = '';
    for (var p in AppData.inventory) {
      final qty = selectedQty[p['code'].toString()] ?? 0;
      if (qty > 0) {
        items.add({'code': p['code'].toString(), 'name': p['name'].toString(), 'qty': qty, 'price': priceOf(p), 'buyPrice': buyPriceOf(p)});
        itemsText += '[${p['code']}] ${p['name']} x$qty @ ${priceOf(p)} - ';
      }
    }
    String paymentText = paymentType;
    String accountName = '';
    if (paymentType == 'نقدي') {
      final idx = AppData.accountsList.indexWhere((a) => a['type'] == 'daily_cash');
      if (idx != -1) {
        AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) + total;
        paymentText = 'نقدي - صندوق اليومية';
      }
    } else {
      final chosen = accounts[accIndex];
      accountName = chosen['name'].toString();
      final realIdx = AppData.accountsList.indexOf(chosen);
      if (realIdx != -1) {
        AppData.accountsList[realIdx]['balance'] = (AppData.accountsList[realIdx]['balance'] as int) + total;
        paymentText = '$paymentType - $accountName';
      }
    }
    for (var p in AppData.inventory) {
      final qty = selectedQty[p['code'].toString()] ?? 0;
      if (qty > 0) p['stock'] = (int.tryParse(p['stock'].toString()) ?? 0) - qty;
    }
    setState(() {
      AppData.invoices.insert(0, 'فاتورة #$invoiceNo - $total ريال - $paymentText\n$itemsText');
      AppData.saleInvoicesDetail.insert(0, {'no': invoiceNo, 'total': total, 'paymentType': paymentType, 'accountName': accountName, 'items': items});
      selectedQty.clear();
      selectedPrice.clear();
    });
    await AppData.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم البيع $total ريال - $paymentText')));
  }

  Future<void> _doReturn() async {
    final inv = selectedInvoice;
    if (inv == null || totalRefund == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر فاتورة وكمية المرتجع أولاً')));
      return;
    }
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('تأكيد المرتجع', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Text('بترجع $totalRefund ريال للزبون؟\nبترجع البضاعة للمخزون'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: () => Navigator.pop(context, true), child: const Text('أيوه، إرجاع')),
      ],
    ));
    if (ok != true) return;
    String itemsText = '';
    for (var it in inv['items']) {
      final code = it['code'].toString();
      final q = returnQty[code] ?? 0;
      if (q > 0) {
        final pIdx = AppData.inventory.indexWhere((p) => p['code'].toString() == code);
        if (pIdx != -1) AppData.inventory[pIdx]['stock'] = (int.tryParse(AppData.inventory[pIdx]['stock'].toString()) ?? 0) + q;
        it['qty'] = (it['qty'] as int) - q;
        itemsText += '[${it['code']}] ${it['name']} x$q - ';
      }
    }
    (inv['items'] as List).removeWhere((it) => (it['qty'] as int) <= 0);
    if (inv['paymentType'] == 'نقدي') {
      final idx = AppData.accountsList.indexWhere((a) => a['type'] == 'daily_cash');
      if (idx != -1) AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) - totalRefund;
    } else {
      final idx = AppData.accountsList.indexWhere((a) => a['name'].toString() == inv['accountName'].toString());
      if (idx != -1) AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) - totalRefund;
    }
    int newTotal = 0;
    for (var it in inv['items']) newTotal += (it['qty'] as int) * (it['price'] as int);
    inv['total'] = newTotal;
    setState(() {
      AppData.invoices.insert(0, 'مردود مبيعات - فاتورة #${inv['no']} - رجع $totalRefund ريال\n$itemsText');
      returnQty.clear();
    });
    await AppData.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم المرتجع - رجع $totalRefund ريال - دخل المخزون')));
  }
    void _editInvoice(int index) {
    if (index >= AppData.saleInvoicesDetail.length) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذه الفاتورة قديمة، ما تقدر تعدلها')));
      return;
    }
    final inv = AppData.saleInvoicesDetail[index];
    List<Map<String, dynamic>> items = List<Map<String, dynamic>>.from(inv['items'].map((e) => Map<String, dynamic>.from(e)));
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setDialog) {
      int newTotal = 0;
      for (var it in items) newTotal += (it['qty'] as int) * (it['price'] as int);
      return AlertDialog(
        title: Text('تعديل فاتورة #${inv['no']} - الجديد: $newTotal ريال'),
        content: SizedBox(width: double.maxFinite, child: ListView.builder(shrinkWrap: true, itemCount: items.length, itemBuilder: (context, i) {
          final it = items[i];
          return Card(child: ListTile(
            title: Text('[${it['code']}] ${it['name']}'),
            subtitle: Text('السعر: ${it['price']} - الشراء: ${it['buyPrice']}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.remove), onPressed: () => setDialog(() { if (it['qty'] > 1) it['qty']--; })),
              Text('${it['qty']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(icon: const Icon(Icons.add), onPressed: () => setDialog(() => it['qty']++)),
              IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () async {
                final ctrl = TextEditingController(text: it['price'].toString());
                final newP = await showDialog<int>(context: context, builder: (_) => AlertDialog(title: const Text('تعديل سعر البيع'), content: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder())), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, int.tryParse(ctrl.text) ?? it['price']), child: const Text('حفظ'))]));
                if (newP != null) {
                  if (newP < (it['buyPrice'] as int)) {
                    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('أقل من سعر الشراء!'), content: Text('السعر $newP أقل من الشراء ${it['buyPrice']}، هل تكمل؟'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('تراجع')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('كمل'))]));
                    if (ok != true) return;
                  }
                  setDialog(() => it['price'] = newP);
                }
              }),
            ]),
          ));
        })),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(onPressed: () async {
            final oldTotal = inv['total'] as int;
            for (var it in inv['items']) {
              final pIdx = AppData.inventory.indexWhere((p) => p['code'].toString() == it['code'].toString());
              if (pIdx != -1) AppData.inventory[pIdx]['stock'] = (int.tryParse(AppData.inventory[pIdx]['stock'].toString()) ?? 0) + (it['qty'] as int);
            }
            if (inv['paymentType'] == 'نقدي') {
              final idx = AppData.accountsList.indexWhere((a) => a['type'] == 'daily_cash');
              if (idx != -1) AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) - oldTotal;
            } else {
              final idx = AppData.accountsList.indexWhere((a) => a['name'].toString() == inv['accountName'].toString());
              if (idx != -1) AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) - oldTotal;
            }
            setState(() {
              AppData.saleInvoicesDetail.removeAt(index);
              AppData.invoices.removeWhere((s) => s.contains('فاتورة #${inv['no']}'));
            });
            await AppData.save();
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف الفاتورة وإرجاع المخزون والفلوس')));
          }, child: const Text('حذف الفاتورة', style: TextStyle(color: Colors.red))),
          ElevatedButton(onPressed: () async {
            final oldTotal = inv['total'] as int;
            final oldItems = List.from(inv['items']);
            for (var it in oldItems) {
              final pIdx = AppData.inventory.indexWhere((p) => p['code'].toString() == it['code'].toString());
              if (pIdx != -1) AppData.inventory[pIdx]['stock'] = (int.tryParse(AppData.inventory[pIdx]['stock'].toString()) ?? 0) + (it['qty'] as int);
            }
            final diff = newTotal - oldTotal;
            if (inv['paymentType'] == 'نقدي') {
              final idx = AppData.accountsList.indexWhere((a) => a['type'] == 'daily_cash');
              if (idx != -1) AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) + diff;
            } else {
              final idx = AppData.accountsList.indexWhere((a) => a['name'].toString() == inv['accountName'].toString());
              if (idx != -1) AppData.accountsList[idx]['balance'] = (AppData.accountsList[idx]['balance'] as int) + diff;
            }
            String newItemsText = '';
            for (var it in items) {
              final pIdx = AppData.inventory.indexWhere((p) => p['code'].toString() == it['code'].toString());
              if (pIdx != -1) AppData.inventory[pIdx]['stock'] = (int.tryParse(AppData.inventory[pIdx]['stock'].toString()) ?? 0) - (it['qty'] as int);
              newItemsText += '[${it['code']}] ${it['name']} x${it['qty']} @ ${it['price']} - ';
            }
            setState(() {
              AppData.saleInvoicesDetail[index] = {'no': inv['no'], 'total': newTotal, 'paymentType': inv['paymentType'], 'accountName': inv['accountName'], 'items': items};
              final invIdx = AppData.invoices.indexWhere((s) => s.contains('فاتورة #${inv['no']}'));
              if (invIdx != -1) AppData.invoices[invIdx] = 'فاتورة #${inv['no']} - $newTotal ريال - ${inv['paymentType']} - ${inv['accountName']}\n$newItemsText';
            });
            await AppData.save();
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تعديل الفاتورة - الجديد $newTotal')));
          }, child: const Text('حفظ التعديل')),
        ],
      );
    }));
    }
    @override
  Widget build(BuildContext context) {
    final list = filtered;
    final inv = selectedInvoice;
    final isReturn = mode == 'return';
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('المبيعات', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: Column(children: [
        // زرين: بيع / مردود
        Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              Expanded(child: InkWell(onTap: () => setState(() => mode = 'sale'), child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: !isReturn ? Colors.blue.shade800 : Colors.transparent, borderRadius: BorderRadius.circular(10)), child: Text('فاتورة بيع جديدة', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: !isReturn ? Colors.white : Colors.black))))),
              Expanded(child: InkWell(onTap: () => setState(() => mode = 'return'), child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: isReturn ? Colors.orange.shade800 : Colors.transparent, borderRadius: BorderRadius.circular(10)), child: Text('فاتورة مردود جديدة', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: isReturn ? Colors.white : Colors.black))))),
            ]),
          ),
        ),
        if (!isReturn) ...[
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: TextField(decoration: InputDecoration(hintText: 'ابحث بالاسم أو بالكود... مثال: 02-001', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), fillColor: Colors.white, filled: true), onChanged: (v) => setState(() => search = v))),
          const SizedBox(height: 8),
          SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: ['الكل', ...groups.map((g) => g['code']!)].map((f) {
            final selected = selectedGroupFilter == f;
            final label = f == 'الكل' ? 'الكل' : '${f} - ${groupNameOf(f)}';
            return Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => setState(() => selectedGroupFilter = f), selectedColor: Colors.blue.shade800, labelStyle: TextStyle(color: selected ? Colors.white : Colors.black)));
          }).toList())),
          const SizedBox(height: 8),
          if (AppData.saleInvoicesDetail.isNotEmpty)
            Container(height: 80, padding: const EdgeInsets.symmetric(horizontal: 16), child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: AppData.saleInvoicesDetail.length, itemBuilder: (context, i) {
              final invoice = AppData.saleInvoicesDetail[i];
              return InkWell(onTap: () => _editInvoice(i), child: Container(width: 260, margin: const EdgeInsets.only(left: 10), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('فاتورة #${invoice['no']} - ${invoice['total']} ريال - اضغط للتعديل', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)), Text('${(invoice['items'] as List).map((e) => e['name']).join(', ')}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.grey))])));
            })),
          Expanded(child: AppData.inventory.isEmpty ? const Center(child: Text('المخزون فاضي\nروح المشتريات وأضف بضاعة أولاً', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))) : list.isEmpty ? const Center(child: Text('لا يوجد صنف بهذا البحث', style: TextStyle(color: Colors.grey))) : ListView.builder(padding: const EdgeInsets.all(16), itemCount: list.length, itemBuilder: (context, i) {
            final p = list[i];
            final code = p['code']?.toString() ?? '';
            final stock = int.tryParse(p['stock'].toString()) ?? 0;
            final qty = selectedQty[code] ?? 0;
            final outOfStock = stock == 0;
            final isLoss = qty > 0 && priceOf(p) < buyPriceOf(p);
            return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: isLoss ? Border.all(color: Colors.red, width: 1.5) : outOfStock ? Border.all(color: Colors.red.shade200) : null), child: Column(children: [
              Row(children: [
                Container(width: 65, height: 55, decoration: BoxDecoration(color: outOfStock ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(code, style: TextStyle(fontWeight: FontWeight.bold, color: outOfStock ? Colors.red : Colors.green, fontSize: 13)))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('${groupNameOf(p['groupCode']?.toString())} - شراء: ${buyPriceOf(p)} ريال', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(outOfStock ? 'نفذت الكمية!' : 'متوفر: $stock', style: TextStyle(color: outOfStock ? Colors.red : Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                  if (isLoss) const Text('السعر أقل من الشراء!', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                ])),
                InkWell(onTap: () => setState(() { if (qty > 0) selectedQty[code] = qty - 1; }), child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle), child: const Icon(Icons.remove, size: 18))),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('$qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                InkWell(onTap: () { if (qty >= stock) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ما عندك إلا $stock من ${p['name']}'))); return; } setState(() => selectedQty[code] = qty + 1); }, child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle), child: const Icon(Icons.add, size: 18, color: Colors.white))),
              ]),
              if (qty > 0) Padding(padding: const EdgeInsets.only(top: 10), child: InkWell(onTap: () => _editPrice(p), child: Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: isLoss ? Colors.red.shade50 : Colors.blue.shade50, borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('سعر البيع: ${priceOf(p)} ريال', style: TextStyle(fontWeight: FontWeight.bold, color: isLoss ? Colors.red : Colors.blue.shade800)), const Row(children: [Text('اضغط للتعديل', style: TextStyle(fontSize: 12, color: Colors.grey)), Icon(Icons.edit, size: 16, color: Colors.grey)])])))),
            ]));
          })),
          Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('الإجمالي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('$total ريال', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800))]), const SizedBox(height: 12), SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: _showPaymentDialog, icon: const Icon(Icons.receipt_long), label: const Text('إتمام البيع + اختر الدفع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))))])),
        ],
        if (isReturn) ...[
          Container(padding: const EdgeInsets.all(10), color: Colors.orange.shade50, child: const Text('اختر فاتورة بيع، واختر الكمية اللي رجعها الزبون', textAlign: TextAlign.center, style: TextStyle(color: Colors.brown, fontSize: 13))),
          if (AppData.saleInvoicesDetail.isEmpty)
            const Expanded(child: Center(child: Text('ما عندك فواتير بيع بعد', style: TextStyle(color: Colors.grey))))
          else ...[
            SizedBox(height: 110, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(12), itemCount: AppData.saleInvoicesDetail.length, itemBuilder: (context, i) {
              final invoice = AppData.saleInvoicesDetail[i];
              final sel = selectedInvoiceIndex == i;
              return InkWell(onTap: () => setState(() { selectedInvoiceIndex = i; returnQty.clear(); }), child: Container(width: 220, margin: const EdgeInsets.only(left: 10), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: sel ? Colors.orange.shade800 : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: sel ? Colors.orange.shade800 : Colors.grey.shade300)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('فاتورة #${invoice['no']} - ${invoice['total']} ريال', style: TextStyle(fontWeight: FontWeight.bold, color: sel ? Colors.white : Colors.black)), Text('${invoice['paymentType']} - ${invoice['accountName']}', style: TextStyle(color: sel ? Colors.white70 : Colors.grey, fontSize: 12)), Text('${(invoice['items'] as List).map((e) => e['name']).join(', ')}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: sel ? Colors.white70 : Colors.grey, fontSize: 11))])));
            })),
            if (inv != null)
              Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: (inv['items'] as List).length, itemBuilder: (context, i) {
                final it = inv['items'][i];
                final code = it['code'].toString();
                final maxQty = it['qty'] as int;
                final q = returnQty[code] ?? 0;
                return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: [
                  Container(width: 60, height: 50, decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(code, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 12)))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(it['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('سعر البيع: ${it['price']} ريال - اشترى: $maxQty', style: const TextStyle(color: Colors.grey, fontSize: 12))])),
                  InkWell(onTap: () => setState(() { if (q > 0) returnQty[code] = q - 1; }), child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle), child: const Icon(Icons.remove, size: 18))),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('$q', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  InkWell(onTap: () { if (q >= maxQty) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('الزبون اشترى $maxQty بس'))); return; } setState(() => returnQty[code] = q + 1); }, child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle), child: const Icon(Icons.add, size: 18, color: Colors.white))),
                ]));
              })),
            Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))), child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('إجمالي المرتجع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('$totalRefund ريال', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange.shade800))]),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: _doReturn, icon: const Icon(Icons.undo), label: const Text('إتمام المرتجع + إرجاع للمخزون', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
            ])),
          ],
        ],
      ]),
    );
  }
}
