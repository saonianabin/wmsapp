class InventoryRecord {
  InventoryRecord({
    required this.id,
    required this.productId,
    required this.warehouseId,
    required this.location,
    required this.quantity,
    required this.frozenQuantity,
    required this.lastUpdated,
  });

  final String id;
  final String productId;
  final String warehouseId;
  final String location;
  int quantity;
  int frozenQuantity;
  DateTime lastUpdated;

  int get availableQuantity => quantity - frozenQuantity;

  InventoryRecord copyWith({
    String? id,
    String? productId,
    String? warehouseId,
    String? location,
    int? quantity,
    int? frozenQuantity,
    DateTime? lastUpdated,
  }) {
    return InventoryRecord(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      warehouseId: warehouseId ?? this.warehouseId,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      frozenQuantity: frozenQuantity ?? this.frozenQuantity,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
