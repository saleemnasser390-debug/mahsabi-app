
import 'package:flutter/material.dart';
import '../models/maintenance.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  List<RepairOrder> orders = [
    RepairOrder(
      id: 101,
      customerName: 'أحمد محمد',
      customerPhone: '777123456',
      deviceType: 'سامسونج',
      deviceModel: 'A52',
      problem: 'شاشة مكسورة',
      status: RepairStatus.repairing,
      partsCost: 25000,
      laborCost: 5000,
      receiveDate: DateTime.now().subtract(const Duration(days: 1)),
    ),
    RepairOrder(
      id: 102,
      customerName: 'سارة علي',
      customerPhone: '730987654',
      deviceType: 'آيفون',
      deviceModel: '11',
      problem: 'بطارية تنفذ بسرعة',
      status: RepairStatus.checking,
      receiveDate: DateTime.now(),
    ),
  ];

  String filter = 'الكل';
  final searchController = TextEditingController();

  List<RepairOrder> get filteredOrders {
    var list = orders;
    if (filter != 'الكل') {
      list = list.where((o) => o.status.label.contains(filter)).toList();
    }
    if (searchController.text.isNotEmpty) {
      list = list.where((o) =>
        o.customerName.contains(searchController.text) ||
        o.deviceModel.contains(searchController.text) ||
        o.id.toString().contains(searchController.text)
      ).toList();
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16, right: 16, top: 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('استلام جهاز جديد 📱', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الزبون *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: typeCtrl, decoration: const InputDecoration(labelText: 'نوع الجهاز', border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'الموديل', border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              TextField(controller: problemCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'العطل / المشكلة *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات (خدوش، كسر...)', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.isEmpty || problemCtrl.text.isEmpty) return;
                    setState(() {
                      orders.insert(0, RepairOrder(
                        id: 100 + orders.length + 1,
                        customerName: nameCtrl.text,
                        customerPhone: phoneCtrl.text,
                        deviceType: typeCtrl.text.isEmpty ? 'غير محدد' : typeCtrl.text,
                        deviceModel: modelCtrl.text,
                        problem: problemCtrl.text,
                        notes: notesCtrl.text,
                        receiveDate: DateTime.now(),
                      ));
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم استلام جهاز ${nameCtrl.text} - سند رقم ${100 + orders.length}')),
                    );
                  },
                  child: const Text('حفظ وطباعة سند الاستلام'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void showOrderDetails(RepairOrder order) {
    final partsCtrl = TextEditingController(text: order.partsCost == 0 ? '' : order.partsCost.toStringAsFixed(0));
    final laborCtrl = TextEditingController(text: order.laborCost == 0 ? '' : order.laborCost.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('سند #${order.id} - ${order.customerName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('📱 ${order.deviceType} ${order.deviceModel}'),
            Text('📞 ${order.customerPhone}'),
            Text('⚠️ العطل: ${order.problem}'),
            if (order.notes.isNotEmpty) Text('📝 ملاحظات: ${order.notes}'),
            const SizedBox(height: 12),
            const Text('تحديث الحالة:', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: RepairStatus.values.map((s) => ChoiceChip(
                label: Text(s.label),
                selected: order.status == s,
                onSelected: (_) => setState(() => order.status = s),
              )).toList(),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(controller: partsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تكلفة القطعة', border: OutlineInputBorder()))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: laborCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'أجرة اليد', border: OutlineInputBorder()))),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('الإجمالي:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${order.totalCost} ريال', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    order.partsCost = double.tryParse(partsCtrl.text) ?? 0;
                    order.laborCost = double.tryParse(laborCtrl.text) ?? 0;
                  });
                  Navigator.pop(context);
                },
                child: const Text('حفظ التكلفة'),
              )),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton(
                onPressed: () {
                  setState(() => order.status = RepairStatus.delivered);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تسليم الجهاز للزبون ✅')),
                  );
                },
                child: const Text('تسليم الجهاز'),
              )),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () {
                  // هنا بنرسل واتساب للزبون
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('جارٍ إرسال واتساب لـ ${order.customerName}...')),
                  );
                },
                icon: const Icon(Icons.send, color: Colors.green),
                label: const Text('إرسال واتساب للزبون: جهازك جاهز', style: TextStyle(color: Colors.green)),
              ),
            ),
          ],
        ),
      ),
    );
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
      appBar: AppBar(
        title: const Text('الصيانة'),
        centerTitle: true,
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddOrderSheet,
        icon: const Icon(Icons.add),
        label: const Text('استلام جهاز'),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم، الموديل، رقم السند...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: ['الكل', 'قيد الفحص', 'بانتظار', 'قيد الإصلاح', 'تم الإصلاح', 'تم التسليم'].map((f) => Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(
                  label: Text(f),
                  selected: filter == f,
                  onSelected: (_) => setState(() => filter = f),
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredOrders.isEmpty
                ? const Center(child: Text('لا توجد أجهزة بهذه الحالة'))
                : ListView.builder(
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final o = filteredOrders[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: ListTile(
                          onTap: () => showOrderDetails(o),
                          leading: CircleAvatar(
                            backgroundColor: statusColor(o.status),
                            child: Text('#${o.id}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                          title: Text('${o.customerName} - ${o.deviceType} ${o.deviceModel}'),
                          subtitle: Text('${o.problem}\n📞 ${o.customerPhone} | الإجمالي: ${o.totalCost} ريال'),
                          isThreeLine: true,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor(o.status).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(o.status.label, style: TextStyle(color: statusColor(o.status), fontSize: 12, fontWeight: FontWeight.bold)),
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
