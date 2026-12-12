class InvoiceItem {
  final String productName;
  final double price;
  int qty;

  InvoiceItem({
    required this.productName,
    required this.price,
    this.qty = 1,
  });

  double get total => price * qty;
}

class Invoice {
  final String customerName;
  final String paymentType; // نقدي أو آجل
  final double discount;
  final List<InvoiceItem> items;
  final DateTime date;

  Invoice({
    required this.customerName,
    required this.paymentType,
    required this.discount,
    required this.items,
    required this.date,
  });

  double get subTotal => items.fold(0, (sum, item) => sum + item.total);
  double get grandTotal => subTotal - discount;
}
