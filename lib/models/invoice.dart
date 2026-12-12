class InvoiceItem {
  final String productName;
  final double price;
  int qty;
  InvoiceItem({required this.productName, required this.price, this.qty = 1});
  double get total => price * qty;
}
