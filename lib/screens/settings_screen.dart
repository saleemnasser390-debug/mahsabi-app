import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final shopNameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final whatsappCtrl = TextEditingController();
  final ownerCtrl = TextEditingController();
  String currency = 'ريال يمني';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      shopNameCtrl.text = prefs.getString('shop_name') ?? 'نجم الجملة';
      phoneCtrl.text = prefs.getString('shop_phone') ?? '';
      addressCtrl.text = prefs.getString('shop_address') ?? '';
      whatsappCtrl.text = prefs.getString('shop_whatsapp') ?? '';
      ownerCtrl.text = prefs.getString('shop_owner') ?? '';
      currency = prefs.getString('currency') ?? 'ريال يمني';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shop_name', shopNameCtrl.text);
    await prefs.setString('shop_phone', phoneCtrl.text);
    await prefs.setString('shop_address', addressCtrl.text);
    await prefs.setString('shop_whatsapp', whatsappCtrl.text);
    await prefs.setString('shop_owner', ownerCtrl.text);
    await prefs.setString('currency', currency);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ بيانات المحل ✅')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات المحل'), centerTitle: true, backgroundColor: Colors.grey.shade800, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Column(children: [Container(width: 110, height: 110, decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle, border: Border.all(color: Colors.blue.shade200, width: 2)), child: Icon(Icons.store, size: 55, color: Colors.blue.shade800)), const SizedBox(height: 8), const Text('شعار المحل بيطلع في الفاتورة', style: TextStyle(fontSize: 12, color: Colors.grey))])),
          const SizedBox(height: 20),
          const Text('بيانات المحل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: shopNameCtrl, decoration: const InputDecoration(labelText: 'اسم المحل *', prefixIcon: Icon(Icons.store), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: ownerCtrl, decoration: const InputDecoration(labelText: 'اسم صاحب المحل', prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال *', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: whatsappCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الواتساب', prefixIcon: Icon(Icons.chat), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: addressCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'عنوان المحل', prefixIcon: Icon(Icons.location_on), border: OutlineInputBorder())),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(value: currency, items: const [DropdownMenuItem(value: 'ريال يمني', child: Text('ريال يمني')), DropdownMenuItem(value: 'ريال سعودي', child: Text('ريال سعودي')), DropdownMenuItem(value: 'دولار', child: Text('دولار'))], onChanged: (v) => setState(() => currency = v!), decoration: const InputDecoration(labelText: 'العملة', prefixIcon: Icon(Icons.money), border: OutlineInputBorder())),
          const SizedBox(height: 20),
          Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)), child: Column(children: [const Text('معاينة الفاتورة', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(shopNameCtrl.text.isEmpty ? 'اسم المحل' : shopNameCtrl.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text('📞 ${phoneCtrl.text}'), Text('📍 ${addressCtrl.text}')])),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: _saveSettings, icon: const Icon(Icons.save), label: const Text('حفظ بيانات المحل', style: TextStyle(fontSize: 17)), style: ElevatedButton.styleFrom(backgroundColor: Colors.green))),
        ]),
      ),
    );
  }
}
