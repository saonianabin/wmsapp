class WarehouseItem {
  const WarehouseItem({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.unit,
    required this.quantity,
    required this.minQuantity,
    required this.barcode,
    required this.supplier,
    required this.lastUpdated,
  });

  final String id;
  final String name;
  final String category;
  final String location;
  final String unit;
  final int quantity;
  final int minQuantity;
  final String barcode;
  final String supplier;
  final DateTime lastUpdated;
}
