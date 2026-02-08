enum MovementType { inbound, outbound }

class Movement {
  const Movement({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.type,
    required this.quantity,
    required this.warehouse,
    required this.operatorName,
    required this.date,
    required this.note,
  });

  final String id;
  final String itemId;
  final String itemName;
  final MovementType type;
  final int quantity;
  final String warehouse;
  final String operatorName;
  final DateTime date;
  final String note;
}
