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
  String themeColor = 'أزرق';
  bool printLogo = true;
  bool sendWhatsapp = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // تحميل البيانات المحفوظة
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      shopNameCtrl.text = prefs.getString('shop_name') ?? 'نجم الجملة';
      phoneCtrl.text = prefs.getString('shop_phone') ?? '';
      addressCtrl.text = prefs.getString('shop_address') ?? '';
      whatsappCtrl.text = prefs.getString('shop_whatsapp') ?? '';
      ownerCtrl.text = prefs.getString('shop_owner') ?? '';
      currency = prefs.getString('currency') ?? 'ريال يمني';
      themeColor = prefs.getString('theme_color') ?? 'أزرق';
      printLogo = prefs.getBool('print_logo') ?? true;
      sendWhatsapp = prefs.getBool('send_whatsapp') ?? true;
    });
  }

  // حفظ البيانات
  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shop_name', shopNameCtrl.text);
    await prefs.setString('shop_phone', phoneCtrl.text);
    await prefs.setString('shop_address', addressCtrl.text);
    await prefs.setString('shop_whatsapp', whatsappCtrl.text);
    await prefs.setString('shop_owner', ownerCtrl.text);
    await prefs.setString('currency', currency);
    await prefs.setString('theme_color', themeColor);
    await prefs.setBool('print_logo', printLogo);
    await prefs.setBool('send_whatsapp', sendWhatsapp);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ بيانات المحل بنجاح ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات المحل'),
        centerTitle: true,
        backgroundColor: Colors.grey.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ======== شعار المحل ========
            Center(
              child: Column(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.blue.shade200, width: 2),
                    ),
                    child: Icon(Icons.store, size: 55, color: Colors.blue.shade800),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('اختيار شعار من الاستوديو - بنضيفها في النسخة الجاية')),
                      );
                    },
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('تغيير شعار المحل'),
                  ),
                  const Text('الشعار بيطلع في الفاتورة تلقائياً', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('بيانات المحل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // اسم المحل
            TextField(
              controller: shopNameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم المحل *',
                hintText: 'مثال: نجم الجملة',
                prefixIcon: Icon(Icons.store),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // اسم المالك
            TextField(
              controller: ownerCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم صاحب المحل',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // رقم الجوال
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الجوال *',
                hintText: '777xxxxxx',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // واتساب
            TextField(
              controller: whatsappCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الواتساب',
                hintText: 'لو مختلف عن رقم الجوال',
                prefixIcon: Icon(Icons.chat),
                border: OutlineInputBorder(),
