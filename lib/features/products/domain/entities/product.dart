import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.tags,
    required this.sku,
    required this.thumbnail,
    required this.images,
    this.brand,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final List<String> tags;
  final String? brand;
  final String sku;
  final String thumbnail;
  final List<String> images;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    price,
    discountPercentage,
    rating,
    stock,
    tags,
    brand,
    sku,
    thumbnail,
    images,
  ];
}

class ProductList extends Equatable {
  const ProductList({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });
  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  @override
  List<Object?> get props => [products, total, skip, limit];
}
