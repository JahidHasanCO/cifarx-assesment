import 'package:equatable/equatable.dart';

abstract class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductsEvent extends ProductsEvent {
  const LoadProductsEvent();
}

class LoadMoreProductsEvent extends ProductsEvent {
  const LoadMoreProductsEvent();
}

class RefreshProductsEvent extends ProductsEvent {
  const RefreshProductsEvent();
}