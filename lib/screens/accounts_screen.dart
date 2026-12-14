import 'package:flutter/material.dart';
import 'app_data.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});
  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  String _filter = 'الكل';

  List<Map<String, dynamic>> get filtered {
    if (_filter == 'الكل') return AppData.accountsList;
    String type = '';
    if (_filter == 'صندوق اليومية') type = 'daily_cash';
    if (_filter == 'صندوق رئيسي') type = 'main_cash';
    if (_filter == 'بنك') type = 'bank';
    if (_filter == 'مورد') type = 'supplier';
    if (_filter == 'عميل') type = 'customer';
    return AppData.accountsList.where((a) => a['type'] == type).toList();
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'daily_cash': return Colors.green;
      case 'main_cash': return Colors.teal;
      case 'bank': return Colors.blue;
      case 'supplier': return Colors.orange;
      case 'customer': return Colors.purple;
      default: return Colors.grey;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'daily_cash': return Icons.point_of_sale;
      case 'main_cash': return Icons.account_balance_wallet;
      case 'bank': return Icons.account_balance;
      case 'supplier': return Icons.local_shipping;
      case 'customer': return Icons.person;
      default: return Icons.account_box;
    }
  }

  void _addAccount() {
    final nameCtrl = TextEditingController();
    final balanceCtrl = TextEditingController();
    String selectedType = 'bank';
    String openingType = 'مدين';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('حساب جديد', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الحساب * مثال: بنك الكريمي', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'نوع الحساب', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'daily_cash', child: Text('صندوق اليومية')),
                  DropdownMenuItem(value: 'main_cash', child: Text('صندوق رئيسي')),
                  DropdownMenuItem(value: 'bank', child: Text('بنك')),
                  DropdownMenuItem(value: 'supplier', child: Text('مورد')),
                  DropdownMenuItem(value: 'customer', child: Text('عميل')),
                ],
                onChanged: (v) => setDialog(() => selectedType = v!),
              ),
              const SizedBox(height: 12),
              TextField(controller: balanceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي', hintText: '0', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: RadioListTile<String>(title: const Text('مدين'), value: 'مدين', groupValue: openingType, onChanged: (v) => setDialog(() => openingType = v!))),
                Expanded(child: RadioListTile<String>(title: const Text('دائن'), value: 'دائن', groupValue: openingType, onChanged: (v) => setDialog(() => openingType = v!))),
              ]),
              Text(openingType == 'مدين' ? 'مدين = هو مديون لك / فلوس لك عنده' : 'دائن = انت مديون له / فلوس عليك له', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty) return;
                int bal = int.tryParse(balanceCtrl.text) ?? 0;
                if (openingType == 'دائن') bal = -bal;
                setState(() => AppData.accountsList.add({'name': nameCtrl.text, 'type': selectedType, 'balance': bal, 'openingType': openingType}));
                await AppData.save();
                Navigator.pop(context);
              },
              child: const Text('حفظ')),
          ],
        ),
      ),
    );
  }

  // ===== ترحيل اليومية للرئيسي =====
  Future<void> _transferDailyToMain() async {
    final dailyIdx = AppData.accountsList.indexWhere((a) => a['type'] == 'daily_cash');
    final mainIdx = AppData.accountsList.indexWhere((a) => a['type'] == 'main_cash');
    if (dailyIdx == -1 || mainIdx == -1) return;
    final int dailyBal = AppData.accountsList[dailyIdx]['balance'] as int;
    if (dailyBal == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('صندوق اليومية فاضي، ما فيه شي يترحل')));
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ترحيل اليومية؟'),
        content: Text('بتنقل $dailyBal ريال من صندوق اليومية للصندوق الرئيسي، وترجع اليومية صفر. متأكد؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('نعم، رحّل')),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() {
      AppData.accountsList[mainIdx]['balance'] = (AppData.accountsList[mainIdx]['balance'] as int) + dailyBal;
      AppData.accountsList[dailyIdx]['balance'] = 0;
    });
    await AppData.save();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ترحيل $dailyBal ريال للرئيسي ✅')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('الحسابات', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      floatingActionButton: FloatingActionButton.extended(onPressed: _addAccount, backgroundColor: Colors.blue.shade800, label: const Text('حساب جديد'), icon: const Icon(Icons.add)),
      body: Column(children: [
        // زر الترحيل
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(onPressed: _transferDailyToMain, icon: const Icon(Icons.swap_horiz), label: const Text('ترحيل اليومية للصندوق الرئيسي', style: TextStyle(fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
        ),
        SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(12), child: Row(children: ['الكل', 'صندوق اليومية', 'صندوق رئيسي', 'بنك', 'مورد', 'عميل'].map((f) {
          final selected = _filter == f;
          return Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(f), selected: selected, onSelected: (_) => setState(() => _filter = f), selectedColor: Colors.blue.shade800, labelStyle: TextStyle(color: selected ? Colors.white : Colors.black)));
        }).toList())),
        Expanded(child: filtered.isEmpty ? const Center(child: Text('لا توجد حسابات في هذا القسم\nاضغط حساب جديد', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16))) : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: filtered.length, itemBuilder: (context, i) {
          final a = filtered[i];
          final realIndex = AppData.accountsList.indexOf(a);
          final int bal = (a['balance'] as int);
          final isDebit = bal >= 0;
          return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: [
            Container(width: 50, height: 50, decoration: BoxDecoration(color: _typeColor(a['type']).withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Icon(_typeIcon(a['type']), color: _typeColor(a['type']))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text(AppData.typeName(a['type']), style: const TextStyle(color: Colors.grey, fontSize: 12))])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${bal.abs()} ريال', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDebit ? Colors.green : Colors.red)), Text(isDebit ? 'مدين' : 'دائن', style: TextStyle(color: isDebit ? Colors.green : Colors.red, fontSize: 12, fontWeight: FontWeight.bold))]),
            IconButton(icon: const Icon(Icons.delete, color: Colors.grey), onPressed: () async { setState(() => AppData.accountsList.removeAt(realIndex)); await AppData.save(); }),
          ]));
        })),
      ]),
    );
  }
}
