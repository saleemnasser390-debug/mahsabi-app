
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
}
