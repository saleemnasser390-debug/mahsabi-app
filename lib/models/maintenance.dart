enum RepairStatus { checking, waitingPart, repairing, done, delivered }

extension RepairStatusLabel on RepairStatus {
  String get label {
    switch (this) {
      case RepairStatus.checking: return 'قيد الفحص';
      case RepairStatus.waitingPart: return 'بانتظار قطعة';
      case RepairStatus.repairing: return 'قيد الإصلاح';
      case RepairStatus.done: return 'تم الإصلاح';
      case RepairStatus.delivered: return 'تم التسليم';
    }
  }
  String get key => name;
  static RepairStatus fromKey(String key) {
    return RepairStatus.values.firstWhere((e) => e.name == key, orElse: () => RepairStatus.checking);
  }
}
