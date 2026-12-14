import 'package:flutter/material.dart';
import 'app_data.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String search = '';
  String selectedGroupFilter = 'الكل';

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

  void _adjustStock(int realIndex) {
    final p = AppData.inventory[realIndex];
    final ctrl = TextEditingController(text: p['stock'].toString());
    String reason = 'جرد';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setDialog) => AlertDialog(
        title: Text('جرد / تسوية - [${p['code']}] ${p['name']}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('المجموعة: ${groupNameOf(p['groupCode']?.toString())} - الكمية الحالية: ${p['stock']}'),
          const SizedBox(height: 12),
          TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية الصحيحة بعد الجرد', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: reason, decoration: const InputDecoration(labelText: 'السبب', border: OutlineInputBorder()), items: const [DropdownMenuItem(value: 'جرد', child: Text('جرد')), DropdownMenuItem(value: 'تسوية - تلف', child: Text('تسوية - تلف')), DropdownMenuItem(value: 'تسوية - ضياع', child: Text('تسوية - ضياع')), DropdownMenuItem(value: 'تسوية - زيادة', child: Text('تسوية - زيادة'))], onChanged: (v) => setDialog(() => reason = v!)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () async {
            final newStock = int.tryParse(ctrl.text) ?? 0;
            setState(() => AppData.inventory[realIndex]['stock'] = newStock);
            await AppData.save();
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم التسوية: ${p['name']} صار $newStock - $reason')));
          }, child: const Text('حفظ الجرد')),
        ],
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = filtered;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('المخزون', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(decoration: InputDecoration(hintText: 'ابحث بالاسم أو بالكود... مثال: 02-001', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), fillColor: Colors.white, filled: true), onChanged: (v) => setState(() => search = v))),
        SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: ['الكل', ...groups.map((g) => g['code']!)].map((f) {
          final selected = selectedGroupFilter == f;
          final label = f == 'الكل' ? 'الكل' : '${f} - ${groupNameOf(f)}';
          return Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => setState(() => selectedGroupFilter = f), selectedColor: Colors.purple.shade800, labelStyle: TextStyle(color: selected ? Colors.white : Colors.black)));
        }).toList())),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(10), color: Colors.blue.shade50, child: const Text('المخزون ما ينضاف من هنا. الإضافة بس من فواتير المشتريات أو مردود المبيعات. هنا بس جرد / تسوية.', textAlign: TextAlign.center, style: TextStyle(color: Colors.blueGrey, fontSize: 13))),
        Expanded(child: AppData.inventory.isEmpty ? const Center(child: Text('المخزون فاضي\nروح المشتريات وأضف بضاعة بفاتورة', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))) : list.isEmpty ? const Center(child: Text('لا يوجد صنف بهذا البحث', style: TextStyle(color: Colors.grey))) : ListView.builder(padding: const EdgeInsets.all(16), itemCount: list.length, itemBuilder: (context, i) {
          final p = list[i];
          final realIndex = AppData.inventory.indexOf(p);
          final stock = int.tryParse(p['stock'].toString()) ?? 0;
          return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: [
            Container(width: 65, height: 50, decoration: BoxDecoration(color: stock == 0 ? Colors.red.withOpacity(0.1) : Colors.purple.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(p['code']?.toString() ?? '', style: TextStyle(fontWeight: FontWeight.bold, color: stock == 0 ? Colors.red : Colors.purple, fontSize: 13)))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('${groupNameOf(p['groupCode']?.toString())} - بيع: ${p['price']} ريال', style: const TextStyle(color: Colors.grey, fontSize: 12))])),
            Column(children: [Text('$stock', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: stock == 0 ? Colors.red : Colors.black)), const Text('الكمية', style: TextStyle(fontSize: 11, color: Colors.grey))]),
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _adjustStock(realIndex), tooltip: 'جرد / تسوية'),
          ]));
        })),
      ]),
    );
  }
}
