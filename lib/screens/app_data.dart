import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppData {
  static List<Map<String, dynamic>> inventory = [];
  static List<Map<String, dynamic>> saleProducts = [];
  static List<String> invoices = [];
  static List<Map<String, dynamic>> maintenanceList = [];
  static List<Map<String, dynamic>> debtsList = [];
  // فواتير البيع التفصيلية - عشان نقدر نعدل عليها بعدين
  static List<Map<String, dynamic>> saleInvoicesDetail = [];

  // الحسابات
  // balance: موجب = مدين (لك عنده)، سالب = دائن (عليك له)
  // type: daily_cash, main_cash, bank, supplier, customer
  static List<Map<String, dynamic>> accountsList = [
    {'name': 'صندوق اليومية', 'type': 'daily_cash', 'balance': 0, 'openingType': 'مدين'},
    {'name': 'صندوق رئيسي', 'type': 'main_cash', 'balance': 0, 'openingType': 'مدين'},
  ];

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('inventory', jsonEncode(inventory));
    await prefs.setString('invoices', jsonEncode(invoices));
    await prefs.setString('maintenance', jsonEncode(maintenanceList));
    await prefs.setString('debts', jsonEncode(debtsList));
    await prefs.setString('accounts', jsonEncode(accountsList));
    await prefs.setString('saleProducts', jsonEncode(saleProducts));
    await prefs.setString('saleInvoicesDetail', jsonEncode(saleInvoicesDetail));
  }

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
    if (prefs.containsKey('accounts')) {
      accountsList = List<Map<String, dynamic>>.from(jsonDecode(prefs.getString('accounts')!));
    }
    if (prefs.containsKey('saleProducts')) {
      saleProducts = List<Map<String, dynamic>>.from(jsonDecode(prefs.getString('saleProducts')!));
    }
    if (prefs.containsKey('saleInvoicesDetail')) {
      saleInvoicesDetail = List<Map<String, dynamic>>.from(jsonDecode(prefs.getString('saleInvoicesDetail')!));
    }
  }

  static String typeName(String type) {
    switch (type) {
      case 'daily_cash': return 'صندوق اليومية';
      case 'main_cash': return 'صندوق رئيسي';
      case 'bank': return 'بنك';
      case 'supplier': return 'مورد';
      case 'customer': return 'عميل';
      default: return type;
    }
  }
}
