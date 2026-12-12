class Product {
  final int id;
  final String name;
  final String category; // جوالات، قطع غيار، اكسسوارات...
  final String barcode;
  double buyPrice;
  double sellPrice;
  int stock;
  int minStock; // تنبيه عند الوصول له

  Product({
    required this.id,
    required this.name,
    required this.category,
    this.barcode = '',
    required this.buyPrice,
    required this.sellPrice,
    required this.stock,
    this.minStock = 3,
  });

  bool get isLowStock => stock <= minStock;
  double get profit => sellPrice - buyPrice;
}
