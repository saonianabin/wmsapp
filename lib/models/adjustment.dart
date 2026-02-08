class Adjustment {
  const Adjustment({
    required this.id,
    required this.itemName,
    required this.beforeQuantity,
    required this.afterQuantity,
    required this.reason,
    required this.operatorName,
    required this.date,
  });

  final String id;
  final String itemName;
  final int beforeQuantity;
  final int afterQuantity;
  final String reason;
  final String operatorName;
  final DateTime date;
}
