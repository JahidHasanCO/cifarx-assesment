import 'package:cifarx_assesment/features/products/domain/entities/product.dart';
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class ProductModel extends HiveObject {
  ProductModel({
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
    required this.cachedAt,
    this.brand,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      title: product.title,
      description: product.description,
      category: product.category,
      price: product.price,
      discountPercentage: product.discountPercentage,
      rating: product.rating,
      stock: product.stock,
      tags: product.tags,
      brand: product.brand,
      sku: product.sku,
      thumbnail: product.thumbnail,
      images: product.images,
      cachedAt: DateTime.now(),
    );
  }
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final double price;

  @HiveField(5)
  final double discountPercentage;

  @HiveField(6)
  final double rating;

  @HiveField(7)
  final int stock;

  @HiveField(8)
  final List<String> tags;

  @HiveField(9)
  final String? brand;

  @HiveField(10)
  final String sku;

  @HiveField(11)
  final String thumbnail;

  @HiveField(12)
  final List<String> images;

  @HiveField(13)
  final DateTime cachedAt;

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  Product toEntity() {
    return Product(
      id: id,
      title: title,
      description: description,
      category: category,
      price: price,
      discountPercentage: discountPercentage,
      rating: rating,
      stock: stock,
      tags: tags,
      brand: brand,
      sku: sku,
      thumbnail: thumbnail,
      images: images,
    );
  }

  bool isCacheValid(Duration cacheDuration) {
    return DateTime.now().difference(cachedAt) < cacheDuration;
  }
}

@JsonSerializable()
class ProductListModel {
  ProductListModel({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductListModel.fromJson(Map<String, dynamic> json) =>
      _$ProductListModelFromJson(json);
  final List<ProductModel> products;
  final int total;
  final int skip;
  final int limit;

  Map<String, dynamic> toJson() => _$ProductListModelToJson(this);

  ProductList toEntity() {
    return ProductList(
      products: products.map((model) => model.toEntity()).toList(),
      total: total,
      skip: skip,
      limit: limit,
    );
  }
}
