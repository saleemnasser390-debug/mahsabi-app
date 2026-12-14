import 'package:flutter/material.dart';
import 'app_data.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});
  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  int get totalDebts => AppData.debtsList.fold(0, (s, d) => s + (int.tryParse(d['amount'].toString()) ?? 0));

  void _addDebt() {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة دين جديد'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الزبون', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () async {
            if (nameCtrl.text.isEmpty) return;
            setState(() => AppData.debtsList.insert(0, {'name': nameCtrl.text, 'amount': amountCtrl.text, 'note': noteCtrl.text}));
            await AppData.save();
            Navigator.pop(context);
          }, child: const Text('حفظ')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('الديون', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      floatingActionButton: FloatingActionButton.extended(onPressed: _addDebt, backgroundColor: Colors.red, label: const Text('دين جديد'), icon: const Icon(Icons.add)),
      body: Column(children: [
        Container(width: double.infinity, margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.red.shade700, borderRadius: BorderRadius.circular(18)), child: Column(children: [const Text('إجمالي الديون عليك', style: TextStyle(color: Colors.white70)), Text('$totalDebts ريال', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold))])),
        Expanded(child: AppData.debtsList.isEmpty ? const Center(child: Text('ما عليك ديون، الحمدلله 😌', style: TextStyle(color: Colors.grey, fontSize: 16))) : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: AppData.debtsList.length, itemBuilder: (context, i) {
          final d = AppData.debtsList[i];
          return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)), child: Row(children: [
            const CircleAvatar(backgroundColor: Color(0xFFFFEBEE), child: Icon(Icons.person, color: Colors.red)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d['name'], style: const TextStyle(fontWeight: FontWeight.bold)), Text(d['note'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12))])),
            Text('${d['amount']} ريال', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            IconButton(icon: const Icon(Icons.delete, color: Colors.grey), onPressed: () async { setState(() => AppData.debtsList.removeAt(i)); await AppData.save(); }),
          ]));
        })),
      ]),
    );
  }
}
