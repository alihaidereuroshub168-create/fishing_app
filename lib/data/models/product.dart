/// Product model (TRD section 5). Prices are not part of the design.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.unit,
    required this.category,
    required this.type,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'] as String,
      unit: json['unit'] as String,
      category: json['category'] as String,
      type: json['type'] as String,
    );
  }

  final String id;
  final String name;
  final String unit; // Kg / Doc / Und
  final String category; // frescos / congelados
  final String type; // pescados / mariscos
  final String? imageUrl;
}
