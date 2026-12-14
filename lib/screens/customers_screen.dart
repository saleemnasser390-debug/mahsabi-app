import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Map<String, dynamic>> customers = [];
  String search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('customers')) {
      setState(() {
        customers = List<Map<String, dynamic>>.from(jsonDecode(prefs.getString('customers')!));
      });
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customers', jsonEncode(customers));
  }

  void _addCustomer() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('زبون جديد', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الزبون', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              setState(() {
                customers.insert(0, {'name': nameCtrl.text, 'phone': phoneCtrl.text, 'note': noteCtrl.text});
              });
              await _save();
              Navigator.pop(context);
            },
            child: const Text('حفظ')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = customers.where((c) => c['name'].toString().contains(search)).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: const Text('الزبائن', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      floatingActionButton: FloatingActionButton.extended(onPressed: _addCustomer, backgroundColor: Colors.teal, label: const Text('زبون جديد'), icon: const Icon(Icons.add)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => setState(() => search = v),
            decoration: InputDecoration(hintText: 'ابحث عن زبون...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('لا يوجد زبائن بعد\nاضغط زبون جديد', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final c = filtered[i];
                    final realIndex = customers.indexOf(c);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        CircleAvatar(backgroundColor: Colors.teal.withOpacity(0.12), child: Text(c['name'].toString().isNotEmpty ? c['name'].toString()[0] : '?', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold))),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(c['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(c['phone'].toString(), style: const TextStyle(color: Colors.grey)),
                          if (c['note'].toString().isNotEmpty) Text(c['note'].toString(), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ])),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async { setState(() => customers.removeAt(realIndex)); await _save(); }),
                      ]),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
