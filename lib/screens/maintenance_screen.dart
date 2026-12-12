import 'package:flutter/material.dart';
import '../models/maintenance.dart';
import '../database/db_helper.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});
  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  List<Map<String, dynamic>> orders = [];
  String filter = 'الكل';
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRepairs();
  }

  Future<void> _loadRepairs() async {
    final data = await DBHelper.getRepairs();
    setState(() => orders = data);
  }

  List<Map<String, dynamic>> get filteredOrders {
    var list = orders;
    if (filter != 'الكل') {
      list = list.where((o) {
        final s = RepairStatusLabel.fromKey(o['status'] as String);
        return s.label == filter || s.label.contains(filter);
      }).toList();
    }
    if (searchController.text.isNotEmpty) {
      list = list.where((o) => (o['customerName'] as String).contains(searchController.text) || (o['deviceModel'] as String).contains(searchController.text) || o['id'].toString().contains(searchController.text)).toList();
    }
    return list;
  }

  void showAddOrderSheet() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final typeCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final problemCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('استلام جهاز جديد', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الزبون *', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: TextField(controller: typeCtrl, decoration: const InputDecoration(labelText: 'نوع الجهاز', border: OutlineInputBorder()))), const SizedBox(width: 10), Expanded(child: TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'الموديل', border: OutlineInputBorder())))]),
        const SizedBox(height: 10),
        TextField(controller: problemCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'العطل *', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: () async {
          if (nameCtrl.text.isEmpty || problemCtrl.text.isEmpty) return;
          await DBHelper.insertRepair({
            'customerName': nameCtrl.text,
            'customerPhone': phoneCtrl.text,
            'deviceType': typeCtrl.text.isEmpty ? 'غير محدد' : typeCtrl.text,
            'deviceModel': modelCtrl.text,
            'problem': problemCtrl.text,
            'notes': notesCtrl.text,
            'status': RepairStatus.checking.name,
            'partsCost': 0,
            'laborCost': 0,
            'date': DateTime.now().toIso8601String(),
          });
          await _loadRepairs();
          if (mounted) Navigator.pop(context);
        }, child: const Text('حفظ وطباعة سند الاستلام'))),
        const SizedBox(height: 20),
      ])),
    ));
  }

  void showOrderDetails(Map<String, dynamic> order) {
    final partsCtrl = TextEditingController(text: (order['partsCost'] as num).toStringAsFixed(0));
    final laborCtrl = TextEditingController(text: (order['laborCost'] as num).toStringAsFixed(0));
    RepairStatus currentStatus = RepairStatusLabel.fromKey(order['status'] as String);

    showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => StatefulBuilder(builder: (context, setSheetState) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('سند #${order['id']} - ${order['customerName']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('${order['deviceType']} ${order['deviceModel']}'),
        Text('📞 ${order['customerPhone']}'),
        Text('العطل: ${order['problem']}'),
        const SizedBox(height: 12),
        const Text('الحالة:', style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(spacing: 8, children: RepairStatus.values.map((s) => ChoiceChip(label: Text(s.label), selected: currentStatus == s, onSelected: (_) => setSheetState(() => currentStatus = s))).toList()),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: TextField(controller: partsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تكلفة القطعة', border: OutlineInputBorder()))), const SizedBox(width: 10), Expanded(child: TextField(controller: laborCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'أجرة اليد', border: OutlineInputBorder())))]),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () async {
          await DBHelper.updateRepair(order['id'] as int, {
            'customerName': order['customerName'],
            'customerPhone': order['customerPhone'],
            'deviceType': order['deviceType'],
            'deviceModel': order['deviceModel'],
            'problem': order['problem'],
            'notes': order['notes'],
            'status': currentStatus.name,
            'partsCost': double.tryParse(partsCtrl.text) ?? 0,
            'laborCost': double.tryParse(laborCtrl.text) ?? 0,
            'date': order['date'],
          });
          await _loadRepairs();
          if (mounted) Navigator.pop(context);
        }, child: const Text('حفظ'))),
      ]),
    )));
  }

  Color statusColor(RepairStatus s) {
    switch (s) {
      case RepairStatus.checking: return Colors.orange;
      case RepairStatus.waitingPart: return Colors.purple;
      case RepairStatus.repairing: return Colors.blue;
      case RepairStatus.done: return Colors.green;
      case RepairStatus.delivered: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الصيانة'), centerTitle: true, backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton.extended(onPressed: showAddOrderSheet, icon: const Icon(Icons.add), label: const Text('استلام جهاز'), backgroundColor: Colors.teal),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(10), child: TextField(controller: searchController, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: 'ابحث بالاسم، الموديل، رقم السند...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
        SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), child: Row(children: ['الكل', 'قيد الفحص', 'بانتظار', 'قيد الإصلاح', 'تم الإصلاح', 'تم التسليم'].map((f) => Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(label: Text(f), selected: filter == f, onSelected: (_) => setState(() => filter = f)))).toList())),
        const SizedBox(height: 8),
        Expanded(child: filteredOrders.isEmpty ? const Center(child: Text('لا توجد أجهزة')) : ListView.builder(itemCount: filteredOrders.length, itemBuilder: (context, index) {
          final o = filteredOrders[index];
          final s = RepairStatusLabel.fromKey(o['status'] as String);
          final total = (o['partsCost'] as num) + (o['laborCost'] as num);
          return Card(margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), child: ListTile(
            onTap: () => showOrderDetails(o),
            leading: CircleAvatar(backgroundColor: statusColor(s), child: Text('#${o['id']}', style: const TextStyle(color: Colors.white, fontSize: 11))),
            title: Text('${o['customerName']} - ${o['deviceType']} ${o['deviceModel']}'),
            subtitle: Text('${o['problem']}\n📞 ${o['customerPhone']} | الإجمالي: $total ريال'),
            isThreeLine: true,
            trailing: Text(s.label, style: TextStyle(color: statusColor(s), fontWeight: FontWeight.bold, fontSize: 12)),
          ));
        })),
      ]),
    );
  }
}
