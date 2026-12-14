import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppData {
  static List<Map<String, dynamic>> inventory = [
    {'name': 'شاحن سامسونج', 'stock': 24, 'price': '5000'},
    {'name': 'سماعة بلوتوث', 'stock': 8, 'price': '12000'},
    {'name': 'كفر ايفون', 'stock': 2, 'price': '3500'},
  ];

  static List<Map<String, dynamic>> saleProducts = [
    {'name': 'شاحن سامسونج', 'price': 5000, 'qty': 0},
    {'name': 'سماعة بلوتوث', 'price': 12000, 'qty': 0},
    {'name': 'كفر ايفون', 'price': 3500, 'qty': 0},
  ];

  static List<String> invoices = [];
  static List<Map<String, dynamic>> maintenanceList = [];
  static List<Map<String, dynamic>> debtsList = [];

  // حفظ كل شي في الجوال
  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('inventory', jsonEncode(inventory));
    await prefs.setString('invoices', jsonEncode(invoices));
    await prefs.setString('maintenance', jsonEncode(maintenanceList));
    await prefs.setString('debts', jsonEncode(debtsList));
  }

  // تحميل عند فتح التطبيق
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('inventory')) {
      inventory = List<Map<String, dynamic>>.from(jsonDecode(prefs.getString('inventory')!));
    }
    if (prefs.containsKey('invoices')) {
      invoices = List<String>.from(jsonDecode(prefs.getString('invoices')!));
    }
    if (prefs.containsKey('maintenance')) {
      maintenanceList = List<Map<String, dynamic>>.from(jsonDecode(prefs.getString('maintenance')!));
    }
    if (prefs.containsKey('debts')) {
      debtsList = List<Map<String, dynamic>>.from(jsonDecode(prefs.getString('debts')!));
    }
  }
}
