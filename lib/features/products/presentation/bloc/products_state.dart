import 'package:cifarx_assesment/features/products/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

abstract class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsLoaded extends ProductsState {
  const ProductsLoaded({
    required this.products,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.isOffline = false,
  });
  final List<Product> products;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final bool isOffline;

  ProductsLoaded copyWith({
    List<Product>? products,
    bool? hasReachedMax,
    bool? isLoadingMore,
    bool? isOffline,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [
    products,
    hasReachedMax,
    isLoadingMore,
    isOffline,
  ];
}

class ProductsEmpty extends ProductsState {
  const ProductsEmpty();
}

class ProductsError extends ProductsState {
  const ProductsError({
    required this.message,
    this.isUnauthorized = false,
  });
  final String message;
  final bool isUnauthorized;

  @override
  List<Object?> get props => [message, isUnauthorized];
}
