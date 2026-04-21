import '../../domain/entities/product_entity.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    this.sku,
    required this.stock,
  });

  final String id;
  final String name;
  final String? sku;
  final int stock;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] ?? '').toString(),
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String?,
      stock: json['stock'] as int? ?? 0,
    );
  }

  ProductEntity toEntity() {
    return ProductEntity(id: id, name: name, sku: sku, stock: stock);
  }
}
