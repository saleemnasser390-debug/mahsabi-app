enum RepairStatus {
  checking,      // قيد الفحص
  waitingPart,   // بانتظار قطعة
  repairing,     // قيد الإصلاح
  done,          // تم الإصلاح
  delivered,     // تم التسليم
}

extension RepairStatusLabel on RepairStatus {
  String get label {
    switch (this) {
      case RepairStatus.checking: return 'قيد الفحص 🔍';
      case RepairStatus.waitingPart: return 'بانتظار قطعة ⏳';
      case RepairStatus.repairing: return 'قيد الإصلاح 🔧';
      case RepairStatus.done: return 'تم الإصلاح ✅';
      case RepairStatus.delivered: return 'تم التسليم 📦';
    }
  }
}

class RepairOrder {
  final int id;
  final String customerName;
  final String customerPhone;
  final String deviceType; // سامسونج، آيفون...
  final String deviceModel;
  final String problem;
  final String notes;
  RepairStatus status;
  double partsCost;
  double laborCost;
  final DateTime receiveDate;

  RepairOrder({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.deviceType,
    required this.deviceModel,
    required this.problem,
    this.notes = '',
    this.status = RepairStatus.checking,
    this.partsCost = 0,
    this.laborCost = 0,
    required this.receiveDate,
  });

  double get totalCost => partsCost + laborCost;
}
