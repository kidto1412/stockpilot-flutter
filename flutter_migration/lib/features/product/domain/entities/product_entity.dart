import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  const ProductEntity({
    required this.id,
    required this.name,
    this.sku,
    required this.stock,
  });

  final String id;
  final String name;
  final String? sku;
  final int stock;

  @override
  List<Object?> get props => [id, name, sku, stock];
}
