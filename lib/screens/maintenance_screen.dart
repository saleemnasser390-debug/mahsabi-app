import 'package:flutter/material.dart';
import 'app_data.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});
  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  @override
  void initState() {
    super.initState();
    // أول مرة بس، نحط أجهزتك القديمة عشان ما تضيع
    if (AppData.maintenanceList.isEmpty) {
      AppData.maintenanceList = [
        {'name': 'أحمد - سامسونج A12', 'device': 'سامسونج A12', 'problem': 'شاشة مكسورة', 'price': '25000', 'phone': '', 'done': false},
        {'name': 'محمد - ايفون 11', 'device': 'ايفون 11', 'problem': 'بطارية', 'price': '15000', 'phone': '', 'done': true},
        {'name': 'علي - هواوي', 'device': 'هواوي', 'problem': 'سوكت شحن', 'price': '8000', 'phone': '', 'done': true},
      ];
      AppData.save();
    }
  }

  void _addMaintenance() {
    final nameCtrl = TextEditingController();
    final deviceCtrl = TextEditingController();
    final problemCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('استلام جهاز صيانة'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الزبون', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: deviceCtrl, decoration: const InputDecoration(labelText: 'نوع الجهاز', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: problemCtrl, decoration: const InputDecoration(labelText: 'المشكلة', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'التكلفة', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال', border: OutlineInputBorder())),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty || deviceCtrl.text.isEmpty) return;
              setState(() {
                AppData.maintenanceList.insert(0, {
                  'name': '${nameCtrl.text} - ${deviceCtrl.text}',
                  'device': deviceCtrl.text,
                  'problem': problemCtrl.text,
                  'price': priceCtrl.text,
                  'phone': phoneCtrl.text,
                  'done': false,
                });
              });
              await AppData.save();
              Navigator.pop(context);
            },
            child: const Text('حفظ')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = AppData.maintenanceList;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('الصيانة', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: list.isEmpty
          ? const Center(child: Text('لا توجد أجهزة صيانة بعد', style: TextStyle(color: Colors.grey, fontSize: 16)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final j = list[i];
                final bool done = j['done'] == true;
                final status = done ? 'جاهز' : 'قيد الصيانة';
                final color = done ? Colors.green : Colors.orange;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.build, color: Colors.orange)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(j['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(j['problem'].toString(), style: const TextStyle(color: Colors.grey)),
                        Text('${j['price']} ريال', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ])),
                      Column(children: [
                        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)), child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12))),
                        Switch(value: done, activeColor: Colors.green, onChanged: (v) async { setState(() => j['done'] = v); await AppData.save(); }),
                      ]),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMaintenance,
        backgroundColor: Colors.orange, label: const Text('صيانة جديدة'), icon: const Icon(Icons.add),
      ),
    );
  }
}
