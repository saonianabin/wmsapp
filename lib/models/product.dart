class Product {
  Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.barcode,
    required this.unit,
    required this.spec,
    required this.supplier,
    required this.location,
    required this.imageUrl,
  });

  final String id;
  final String sku;
  final String name;
  final String category;
  final String barcode;
  final String unit;
  final String spec;
  final String supplier;
  final String location;
  final String? imageUrl;

  Product copyWith({
    String? id,
    String? sku,
    String? name,
    String? category,
    String? barcode,
    String? unit,
    String? spec,
    String? supplier,
    String? location,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      barcode: barcode ?? this.barcode,
      unit: unit ?? this.unit,
      spec: spec ?? this.spec,
      supplier: supplier ?? this.supplier,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
